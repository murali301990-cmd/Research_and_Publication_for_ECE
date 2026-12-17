#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""llm-sandbox-builder: an MCP server that recommends and builds interactive LLM sandboxes.

It knows 20 LLM and AI-systems modules in five stages (I core mechanics, II retrieval,
III adaptation and compression, IV agentic systems, V production and safety). Each module
has an intuition, plain-text equations, an ECE / signal-processing analogy and a live
simulation with range sliders that re-plots its curve on every move.

Tools
  list_modules()                                   catalogue of all 20 modules
  recommend_modules(idea, task, max_modules, vram_gb)  ranked modules for a project idea
  build_sandboxes(project_slug, idea, task, rev, max_modules, vram_gb)
                                                   writes self-contained HTML sandboxes

Output goes to the folder above this file (08_Interactive_Sandboxes/) unless the
environment variable LLM_SANDBOX_OUTPUT_DIR points somewhere else:
  08_Interactive_Sandboxes/index.html                 index of every build
  08_Interactive_Sandboxes/<slug>_<rev>/index.html    one project's sandboxes
  08_Interactive_Sandboxes/<slug>_<rev>/Mxx_*.html    one page per module

The pages are plain HTML5 + CSS + JS + inline SVG with no external requests, so they
open offline by double-clicking.

Runs on mcp 1.x (FastMCP) and mcp 2.x (MCPServer). Never print to stdout here: in
stdio mode stdout carries the protocol. Debug output goes to stderr.

Command-line helpers (no MCP client needed):
  python server.py --list
  python server.py --recommend "4GB VRAM local RAG" "hybrid search and INT4 quantization" 3 4.0
  python server.py --build demo "4GB VRAM local RAG" "hybrid search and INT4 quantization"
"""
from __future__ import annotations

import datetime as _dt
import html
import json
import os
import re
import sys
from pathlib import Path

SERVER_NAME = "llm-sandbox-builder"
VERSION = "1.0.0"

STAGES = {
    1: "Stage I: Core LLM mechanics",
    2: "Stage II: Retrieval and vector math",
    3: "Stage III: Adaptation and compression",
    4: "Stage IV: Agentic systems",
    5: "Stage V: Production and safety",
}
ROMAN = {1: "I", 2: "II", 3: "III", 4: "IV", 5: "V"}

# ---------------------------------------------------------------------------
# Module catalogue. Slider: id, label, min, max, step, value, map.
# map "p2" shows 2**value, "p10" shows 10**value (log sliders); "" is linear.
# js is the body of compute(p): p holds the slider values after mapping.
# It returns {curves:[{name, pts:[[x,y],...], dash?, dot?, width?}], readouts:[[label, text, cls?]],
#             xr?, yr?, xlog?, ylog?, yticks?}.
# ---------------------------------------------------------------------------
MODULES = [{'id': 1,
  'stage': 1,
  'slug': 'self_attention',
  'title': 'Transformer self-attention',
  'summary': 'Every token scores its match against every other token and pulls in a weighted mix of their '
             'values.',
  'intuition': 'Each token builds a query, scores it against every key, and takes a softmax-weighted mix of '
               "the values. The 1/sqrt(d_k) factor keeps those scores in the softmax's linear region, "
               'exactly like gain staging keeps an ADC out of clipping.',
  'equations': ['Attn(Q,K,V) = softmax( Q·Kᵀ / √d_k + M ) · V',
                'top weight w₁ = 1 / (1 + (n_keys − 1)·e^(−z)),  z = g·ρ·d_k / √d_k   (n_keys = 8 in the '
                'toy)',
                'B_KV = 2 · L · h_kv · d_h · b · n   [bytes per sequence]',
                'B_S = n² · b   [bytes per head per layer, unfused score matrix]'],
  'analogy': 'Think of a content-addressable memory with a soft match line. The query is the search word, '
             'keys are the tags, and softmax is a soft winner-take-all. The 1/√d_k factor is gain staging '
             'before an ADC, so the comparator never saturates.',
  'where': 'GPU memory planning for long-context serving, explaining why a 128k-token prompt is slow, and '
           'checking whether an instruction is being attended to in an attention map.',
  'when': 'Before you pick context length, batch size or GPU. The KV cache grows linearly with n, while an '
          'unfused score matrix grows with n².',
  'pitfall': 'At long context the KV cache, not the weights, usually caps the batch. 32k tokens at 128 KiB '
             'per token is 4 GiB for each sequence.',
  'keywords': {'attention': 3,
               'transformer': 3,
               'self attention': 3,
               'kv cache': 2,
               'context length': 2,
               'long context': 2,
               'vram': 1,
               'gpu memory': 1,
               'memory': 0.5,
               'softmax': 1},
  'vram': 1,
  'sliders': [('g', 'Query gain g', 0.25, 8, 0.25, 1, ''),
              ('m', 'Match strength ρ of best key', 0.05, 1, 0.05, 0.5, ''),
              ('dk', 'Key dim d_k', 1, 8, 1, 6, 'p2'),
              ('n', 'Context n, tokens', 9, 17, 1, 13, 'p2'),
              ('L', 'Layers L', 1, 80, 1, 32, ''),
              ('hkv', 'KV heads h_kv', 1, 32, 1, 8, ''),
              ('dh', 'Head dim d_h', 6, 8, 1, 7, 'p2'),
              ('b', 'Bytes per element b', 0.5, 4, 0.5, 2, '')],
  'plot': ('Query gain g (dimensionless)', 'Top attention weight w₁'),
  'js': '\n'
        'const K=8, top=z=>1/(1+(K-1)*Math.exp(-z));\n'
        'const H=t=>{const r=(1-t)/(K-1);return -(t>0?t*Math.log2(t):0)-(r>0?(K-1)*r*Math.log2(r):0)};\n'
        'const xs=lin(0.1,8,160);\n'
        'const zs=p.g*p.m*Math.sqrt(p.dk), zu=p.g*p.m*p.dk;\n'
        'const kv=2*p.L*p.hkv*p.dh*p.b*p.n, sm=p.n*p.n*p.b;\n'
        'return {yr:[0,1],\n'
        " curves:[{name:'Scaled by 1/√d_k',pts:xs.map(g=>[g,top(g*p.m*Math.sqrt(p.dk))])},\n"
        "         {name:'Unscaled (saturates)',pts:xs.map(g=>[g,top(g*p.m*p.dk)]),dash:1},\n"
        "         {name:'Operating point',pts:[[p.g,top(zs)]],dot:1}],\n"
        " readouts:[['Top weight, scaled',fmt(top(zs),4)],['Top weight, unscaled',fmt(top(zu),4)],\n"
        "   ['Weight entropy, scaled',fmt(H(top(zs)),3)+' bits (max 3)'],['Weight entropy, "
        "unscaled',fmt(H(top(zu)),3)+' bits'],\n"
        "   ['KV cache per sequence',fB(kv)],['Score matrix per head per layer (unfused)',fB(sm)]]};\n"},
 {'id': 2,
  'stage': 1,
  'slug': 'tokenization_bpe',
  'title': 'Tokenization and BPE entropy',
  'summary': 'Byte-pair encoding turns raw text into subword IDs by repeatedly merging the most frequent '
             'adjacent pair.',
  'intuition': 'Byte-pair encoding merges the most frequent symbol pairs into single tokens, so common text '
               'costs few tokens and rare text is spelled out from pieces. Tokens are the unit you pay for, '
               'wait for and fit into the context window.',
  'equations': ['tokens N = characters / c    (c = characters per token, about 4 for English)',
                'bits per token = log₂ V;  bits per character = log₂ V / c',
                'daily cost = N · requests/day · price / 10⁶   [$]',
                'embedding table = V · d · 2 bytes (FP16)'],
  'analogy': 'BPE is entropy coding, like Huffman or LZW in a comms link: frequent patterns get one short '
             'code word, rare ones are spelled out from smaller pieces. Fewer tokens per character means '
             'less bandwidth through the model.',
  'where': 'API budgets, prompt trimming, and debugging odd behaviour on numbers, part codes and code '
           'formatting, which split into many small tokens.',
  'when': 'When a prompt or document is large or repeated many times a day. Rough rule for English: about 4 '
          'characters per token, so check real counts for code, numbers and other languages.',
  'pitfall': 'Part numbers like FF600R12ME4 and long digit strings cost several tokens each and are why '
             'models fumble arithmetic on them.',
  'keywords': {'token': 2,
               'tokenization': 3,
               'tokenizer': 3,
               'bpe': 3,
               'cost': 1,
               'pricing': 1,
               'price': 1,
               'vocabulary': 2,
               'multilingual': 2,
               'budget': 1},
  'vram': 0,
  'sliders': [('ch', 'Document size, characters', 3, 7, 0.05, 5, 'p10'),
              ('c', 'Characters per token c', 1, 8, 0.1, 4, ''),
              ('V', 'Vocabulary V', 13, 18, 1, 17, 'p2'),
              ('d', 'Model dim d', 9, 13, 1, 12, 'p2'),
              ('pr', 'Price, $ per million tokens', 0.05, 15, 0.05, 3, ''),
              ('rq', 'Requests per day', 0, 4, 0.05, 2, 'p10')],
  'plot': ('Characters per token c', 'Tokens per document'),
  'js': '\n'
        'const xs=lin(1,8,120), N=p.ch/p.c, bpt=Math.log2(p.V);\n'
        'return {ylog:1,\n'
        " curves:[{name:'Tokens = chars / c',pts:xs.map(c=>[c,p.ch/c])},{name:'This "
        "document',pts:[[p.c,N]],dot:1}],\n"
        " readouts:[['Tokens per document',fi(N)],['Bits per token, log₂V',fmt(bpt,2)],['Bits per "
        "character',fmt(bpt/p.c,2)],\n"
        "   ['Daily input cost',usd(N*p.rq*p.pr/1e6)],['Monthly input cost (30 "
        "days)',usd(30*N*p.rq*p.pr/1e6)],\n"
        "   ['Embedding table, FP16',fB(p.V*p.d*2)]]};\n"},
 {'id': 3,
  'stage': 1,
  'slug': 'context_decay',
  'title': 'Context engineering and window decay',
  'summary': 'Facts buried in the middle of a long prompt are recalled less reliably than facts at the start '
             'or end.',
  'intuition': 'Recall of a fact inside a long prompt is highest near the start and the end, and sags in the '
               'middle. The sag deepens as the context grows, so where you place evidence matters as much as '
               'whether you include it.',
  'equations': ['r(x) = r_mid + (1 − r_mid) · [ a_p·e^(−x/λ) + a_r·e^(−(1−x)/λ) ],  clipped to [0, 1]',
                'r_mid = clamp( 0.9 − α · log₂(n / 1024), 0.05, 0.95 )',
                'x ∈ [0, 1] relative position, λ edge width, α attenuation per context doubling'],
  'analogy': 'Like a long transmission line with attenuation: the signal is strongest near the two '
             'terminations (primacy and recency) and sags in the middle. A longer line, or a lossier one, '
             'sags more.',
  'where': 'RAG prompts that stuff 20 or more chunks, long system prompts with rules, and agent transcripts '
           'that grow over many turns.',
  'when': 'Whenever a prompt passes a few thousand tokens. Put instructions and the best-ranked evidence '
          'first or last, and keep the middle for low-priority material.',
  'pitfall': 'This curve is an illustrative model, not a benchmark. Measure your own model with a '
             'needle-in-a-haystack test before you rely on the numbers.',
  'keywords': {'context': 2,
               'context window': 3,
               'long context': 3,
               'prompt': 1,
               'lost in the middle': 3,
               'rag': 0.5,
               'document': 0.5,
               'window': 1},
  'vram': 0,
  'sliders': [('n', 'Context n, tokens', 10, 18, 1, 15, 'p2'),
              ('ap', 'Primacy strength a_p', 0, 1, 0.05, 0.5, ''),
              ('ar', 'Recency strength a_r', 0, 1, 0.05, 0.6, ''),
              ('lam', 'Edge width λ', 0.02, 0.5, 0.01, 0.12, ''),
              ('al', 'Attenuation α per doubling', 0, 0.15, 0.005, 0.05, '')],
  'plot': ('Position of the fact in the prompt, % of length', 'Recall probability r'),
  'js': '\n'
        'const mid=n=>clamp(0.9-p.al*Math.log2(n/1024),0.05,0.95);\n'
        'const r=(x,n)=>clamp(mid(n)+(1-mid(n))*(p.ap*Math.exp(-x/p.lam)+p.ar*Math.exp(-(1-x)/p.lam)),0,1);\n'
        'const xs=lin(0,1,201);\n'
        'return {yr:[0,1],xr:[0,100],\n'
        " curves:[{name:'Context '+fi(p.n)+' tokens',pts:xs.map(x=>[100*x,r(x,p.n)])},\n"
        "         {name:'Reference 4,096 tokens',pts:xs.map(x=>[100*x,r(x,4096)]),dash:1}],\n"
        " readouts:[['Recall at start',fmt(r(0,p.n),3)],['Recall at middle',fmt(r(0.5,p.n),3)],['Recall at "
        "end',fmt(r(1,p.n),3)],\n"
        "   ['Middle floor r_mid',fmt(mid(p.n),3)],['Tokens in the sagging 50% middle',fi(p.n/2)]]};\n"},
 {'id': 4,
  'stage': 1,
  'slug': 'prompt_caching',
  'title': 'Prompt caching and KV-cache reuse',
  'summary': 'A static prompt prefix computed once can be reused, so repeat requests skip most of the '
             'prefill work.',
  'intuition': 'A prompt cache stores the KV state of a repeated prefix so later requests skip recomputing '
               'it. It pays off only if the prefix is byte-identical and the next request arrives before the '
               'cache entry expires.',
  'equations': ['λ = requests per hour / 60   [per minute];  P_hit = 1 − e^(−λ·TTL)',
                'cost/request, no cache = (N_pre + N_dyn) · price / 10⁶',
                'cost/request, cached = N_pre·price/10⁶ · [P_hit·m_read + (1 − P_hit)·m_write] + '
                'N_dyn·price/10⁶'],
  'analogy': 'Like a hot instruction cache in front of slow memory. The first request pays the miss and the '
             'write, later ones that arrive within the TTL hit. Any change in the first bytes is a different '
             'address, so it misses.',
  'where': 'Chatbots with a long system prompt, agents with large tool schemas, and RAG over a fixed '
           'reference manual that every request includes.',
  'when': 'When the shared prefix is at least a few thousand tokens and requests arrive more often than the '
          'cache TTL. Order the prompt static to dynamic: system, tools, documents, then the user turn.',
  'pitfall': 'Multipliers and minimum cacheable lengths differ by provider. The defaults here (1.25× write, '
             '0.1× read) are typical examples, not a quote.',
  'keywords': {'cache': 3,
               'caching': 3,
               'prompt caching': 3,
               'kv cache': 2,
               'latency': 1,
               'cost': 1,
               'prefix': 2,
               'system prompt': 1,
               'ttft': 1},
  'vram': 1,
  'sliders': [('pre', 'Shared prefix, tokens', 2, 5, 0.05, 4, 'p10'),
              ('dyn', 'Dynamic tail, tokens', 50, 5000, 50, 500, ''),
              ('rate', 'Requests per hour', -1, 3, 0.05, 1.5, 'p10'),
              ('ttl', 'Cache TTL, minutes', 1, 60, 1, 5, ''),
              ('pr', 'Input price, $ per million tokens', 0.1, 15, 0.1, 3, ''),
              ('mw', 'Cache write multiplier', 1, 2, 0.05, 1.25, ''),
              ('mr', 'Cache read multiplier', 0.05, 1, 0.05, 0.1, '')],
  'plot': ('Requests per hour', 'Input cost per hour, $'),
  'js': '\n'
        'const u=p.pr/1e6;\n'
        'const hit=r=>1-Math.exp(-(r/60)*p.ttl);\n'
        'const nc=r=>r*(p.pre+p.dyn)*u, c=r=>r*(p.pre*u*(hit(r)*p.mr+(1-hit(r))*p.mw)+p.dyn*u);\n'
        'const xs=logspace(0.1,1000,160);\n'
        'const save=1-c(p.rate)/nc(p.rate);\n'
        'return {xlog:1,ylog:1,\n'
        " curves:[{name:'No cache',pts:xs.map(r=>[r,nc(r)]),dash:1},{name:'With prompt "
        "cache',pts:xs.map(r=>[r,c(r)])},\n"
        "         {name:'Operating point',pts:[[p.rate,c(p.rate)]],dot:1}],\n"
        " readouts:[['Cache hit probability',pct(hit(p.rate))],['Cost per hour, no cache',usd(nc(p.rate))],\n"
        "   ['Cost per hour, cached',usd(c(p.rate))],['Saving',(save>=0?'':'loss ')+pct(Math.abs(save))],\n"
        "   ['Mean gap between requests',fmt(60/p.rate,2)+' min vs TTL '+p.ttl+' min']]};\n"},
 {'id': 5,
  'stage': 1,
  'slug': 'structured_outputs',
  'title': 'Structured outputs and grammar masking',
  'summary': 'Constrained decoding masks every token that would break the schema, so the output always '
             'parses.',
  'intuition': 'If every structural token has a small chance of being wrong, the chance that a whole JSON '
               'object parses falls geometrically with its size. Grammar-constrained decoding masks illegal '
               'tokens before sampling, so syntax errors become impossible rather than rare.',
  'equations': ['N = fields · structural tokens per field',
                'P_valid(1 try) = (1 − ε)^N',
                'P_valid(k retries) = 1 − (1 − (1 − ε)^N)^(k+1)',
                'P_valid(grammar-masked) = 1   (syntax only; values can still be wrong)'],
  'analogy': 'A protocol state machine in a UART or CAN controller: in each state only certain frames are '
             'legal, and anything else is rejected before it reaches the bus. The model proposes, the FSM '
             'gates.',
  'where': 'Tool-call arguments, extraction pipelines that write to a database, config generation, and any '
           'output that code parses with JSON.parse or a schema validator.',
  'when': "Whenever downstream code must parse the response. Use the provider's structured-output or "
          'JSON-schema mode instead of asking politely in the prompt.',
  'pitfall': 'A mask guarantees syntax, not truth. A valid {"temp": -4} can still be the wrong value, so '
             'validate ranges and units too.',
  'keywords': {'json': 3,
               'structured output': 3,
               'structured outputs': 3,
               'schema': 2,
               'parsing': 2,
               'extraction': 2,
               'function calling': 1,
               'grammar': 2,
               'api': 0.5},
  'vram': 0,
  'sliders': [('eps', 'Per-token format error ε', -5, -1, 0.05, -3, 'p10'),
              ('f', 'Fields in the object', 1, 200, 1, 20, ''),
              ('t', 'Structural tokens per field', 2, 20, 1, 6, ''),
              ('k', 'Retries k', 0, 5, 1, 1, '')],
  'plot': ('Fields in the object', 'Probability the output parses'),
  'js': '\n'
        'const P1=f=>Math.pow(1-p.eps,f*p.t), Pk=f=>1-Math.pow(1-P1(f),p.k+1);\n'
        'const xs=lin(1,200,200);\n'
        'return {yr:[0,1.02],\n'
        " curves:[{name:'One attempt',pts:xs.map(f=>[f,P1(f)])},{name:p.k+' "
        "retries',pts:xs.map(f=>[f,Pk(f)]),dash:1},\n"
        "         {name:'Grammar-masked decoding',pts:[[1,1],[200,1]]},{name:'This "
        "schema',pts:[[p.f,P1(p.f)]],dot:1}],\n"
        " readouts:[['Structural tokens N',fi(p.f*p.t)],['P(valid), one attempt',pct(P1(p.f))],['P(valid), "
        "with retries',pct(Pk(p.f))],\n"
        "   ['Expected attempts',fmt(1/Math.max(P1(p.f),1e-12),2)],['Failures per 10,000 "
        "calls',fi(1e4*(1-Pk(p.f)))]]};\n"},
 {'id': 6,
  'stage': 1,
  'slug': 'sampling',
  'title': 'Sampling: temperature, top-k and top-p',
  'summary': 'Temperature reshapes the next-token distribution, then top-k and top-p cut its tail before a '
             'token is drawn.',
  'intuition': 'The model outputs logits; temperature divides them before softmax, and top-k and top-p cut '
               'off the tail before one token is drawn. Low temperature gives repeatable answers, high '
               'temperature and a wide nucleus give variety and more mistakes.',
  'equations': ['p_i = e^(z_i/T) / Σ_j e^(z_j/T)',
                'top-k: keep the k largest p_i;  top-p: keep the smallest set with Σ p_i ≥ p',
                'H = −Σ p_i log₂ p_i   [bits]',
                'toy logits z_i = −2s·ln(i), i = 1…20  (Zipf-like)'],
  'analogy': 'Temperature acts like the noise level at a comparator input: low T gives a hard, repeatable '
             'decision, high T flattens the odds and lets noise pick. Top-k and top-p work like a noise gate '
             'that cuts the low-level tail.',
  'where': 'Every generation call: extraction, code and math pipelines, chat assistants, brainstorming and '
           'synthetic-data generation.',
  'when': 'T = 0 (or very low) for code, math, extraction and tool arguments, where repeatability matters. T '
          '≈ 0.7 to 1.0 with top-p ≈ 0.9 to 0.95 for writing and ideas.',
  'pitfall': 'T = 0 is not a correctness guarantee, it only removes randomness. Batching and floating-point '
             'order can still change outputs slightly between runs.',
  'keywords': {'sampling': 3,
               'temperature': 3,
               'top-p': 3,
               'top-k': 3,
               'creative': 1,
               'deterministic': 2,
               'generation': 1,
               'decoding': 2,
               'hallucination': 1},
  'vram': 0,
  'sliders': [('T', 'Temperature T', 0.05, 2, 0.05, 1, ''),
              ('k', 'Top-k', 1, 20, 1, 20, ''),
              ('tp', 'Top-p', 0.05, 1, 0.01, 0.9, ''),
              ('s', 'Logit slope s', 0.3, 2, 0.05, 1.1, '')],
  'plot': ('Token rank i', 'Probability p_i'),
  'js': '\n'
        'const R=20, z=Array.from({length:R},(_,i)=>-2*p.s*Math.log(i+1));\n'
        'const base=softmax(z), t=softmax(z.map(v=>v/p.T));\n'
        'let keep=t.map((v,i)=>i<p.k), cum=0, cut=false;\n'
        'for(let i=0;i<R;i++){ if(cut) keep[i]=false; else if(keep[i]){cum+=t[i]; if(cum>=p.tp) cut=true;} '
        '}\n'
        'const kept=t.reduce((s,v,i)=>s+(keep[i]?v:0),0), fin=t.map((v,i)=>keep[i]?v/kept:0);\n'
        'const H=a=>-a.reduce((s,v)=>s+(v>0?v*Math.log2(v):0),0);\n'
        'const xs=a=>a.map((v,i)=>[i+1,v]);\n'
        'return {yr:[0,1],xr:[1,20],\n'
        " curves:[{name:'T = 1, no filter',pts:xs(base),dash:1},{name:'After temperature',pts:xs(t)},\n"
        "         {name:'Final distribution sampled',pts:xs(fin),dot:1}],\n"
        " readouts:[['Tokens kept',String(keep.filter(Boolean).length)],['Mass kept before "
        "renormalising',pct(kept)],\n"
        "   ['Entropy after T',fmt(H(t),3)+' bits'],['Entropy sampled',fmt(H(fin),3)+' bits'],['P(top "
        "token)',pct(fin[0])]]};\n"},
 {'id': 7,
  'stage': 2,
  'slug': 'embeddings_cosine',
  'title': 'Embeddings and cosine geometry',
  'summary': 'Text becomes a vector, and the angle between two vectors measures how close their meanings '
             'are.',
  'intuition': 'An embedding maps text to a vector so that similar meanings point in similar directions. '
               'Cosine similarity compares directions only, so vector length (document size, emphasis) drops '
               'out.',
  'equations': ['cos θ = a·b / (‖a‖ ‖b‖)',
                '‖â − b̂‖₂ = √(2 − 2 cos θ)   for unit vectors',
                'random-pair noise floor: σ(cos) ≈ 1/√d'],
  'analogy': 'Exactly the correlation coefficient of two signals, or the power factor cos φ between voltage '
             'and current phasors: direction matters, amplitude does not.',
  'where': 'Semantic search, clustering support tickets, de-duplicating a document store, and routing a '
           'query to the right knowledge base.',
  'when': 'Any time meaning matters more than exact words. Normalise vectors once at index time, then a dot '
          'product equals cosine and is cheaper.',
  'pitfall': 'Mixing embeddings from two different models in one index silently breaks similarity: their '
             'vector spaces do not line up.',
  'keywords': {'embedding': 3,
               'embeddings': 3,
               'vector': 2,
               'cosine': 3,
               'similarity': 2,
               'semantic search': 2,
               'rag': 1.5,
               'retrieval': 1,
               'vector database': 2},
  'vram': 0,
  'sliders': [('th', 'Angle between vectors θ, degrees', 0, 180, 1, 40, ''),
              ('a', 'Length ‖a‖', 0.1, 3, 0.1, 1, ''),
              ('b', 'Length ‖b‖', 0.1, 3, 0.1, 2, ''),
              ('d', 'Embedding dim d', 1, 12, 1, 10, 'p2')],
  'plot': ('Angle θ, degrees', 'Value'),
  'js': '\n'
        'const xs=lin(0,180,181), c=th=>Math.cos(th*Math.PI/180), nf=1/Math.sqrt(p.d), C=c(p.th);\n'
        'return {yr:[-1,2],\n'
        " curves:[{name:'cos θ',pts:xs.map(t=>[t,c(t)])},{name:'Unit-vector L2 "
        "distance',pts:xs.map(t=>[t,Math.sqrt(Math.max(0,2-2*c(t)))]),dash:1},\n"
        "         {name:'Noise floor +1/√d',pts:[[0,nf],[180,nf]],dash:1},{name:'Noise floor "
        "−1/√d',pts:[[0,-nf],[180,-nf]],dash:1},\n"
        "         {name:'Operating point',pts:[[p.th,C]],dot:1}],\n"
        " readouts:[['Cosine similarity',fmt(C,4)],['Raw dot product a·b',fmt(p.a*p.b*C,4)],\n"
        "   ['Raw L2 distance',fmt(Math.sqrt(Math.max(0,p.a*p.a+p.b*p.b-2*p.a*p.b*C)),4)],['Unit L2 "
        "distance',fmt(Math.sqrt(Math.max(0,2-2*C)),4)],\n"
        "   ['Random-pair σ(cos) at d = '+fi(p.d),fmt(nf,4)]]};\n"},
 {'id': 8,
  'stage': 2,
  'slug': 'chunking_overlap',
  'title': 'Chunking and overlap dynamics',
  'summary': 'Long documents are cut into chunks for embedding, and overlap keeps sentences that straddle a '
             'boundary intact.',
  'intuition': 'Chunking cuts documents into windows that are embedded and retrieved separately. A fact that '
               'straddles a chunk boundary is split in two, and overlap is the cheap insurance against that.',
  'equations': ['stride S = C · (1 − o)',
                'P(fact of span s fully inside one chunk) = clamp( (C − s + 1) / S, 0, 1 ),  0 if s > C',
                'chunks = ⌈ max(L − C, 0) / S ⌉ + 1;  index size = chunks · d · 4 bytes'],
  'analogy': 'Like windowed FFT frames with overlap: a window that is too short loses context, too long '
             'smears detail, and 10 to 50% overlap stops an event at the frame edge from being cut in half.',
  'where': 'Indexing datasheets, app notes, manuals and specs for RAG, and splitting long transcripts for '
           'summarisation.',
  'when': 'Start around 256 to 1,024 tokens with 10 to 20% overlap, then tune against an eval set (module '
          '17). Split on headings and paragraphs first, and fall back to fixed size only inside long '
          'sections.',
  'pitfall': 'Small chunks retrieve precisely but lose the surrounding conditions, such as "at 25 °C" or '
             '"for the 1200 V variant", that make a number true.',
  'keywords': {'chunking': 3,
               'chunk': 3,
               'rag': 1.5,
               'document': 1,
               'pdf': 1,
               'overlap': 2,
               'retrieval': 1,
               'index': 0.5,
               'ingestion': 2},
  'vram': 0,
  'sliders': [('C', 'Chunk size C, tokens', 5, 12, 0.1, 9, 'p2'),
              ('o', 'Overlap fraction o', 0, 0.5, 0.01, 0.15, ''),
              ('s', 'Fact span s, tokens', 10, 400, 5, 120, ''),
              ('L', 'Corpus, tokens', 3, 8, 0.05, 5, 'p10'),
              ('d', 'Embedding dim d', 128, 3072, 64, 1024, '')],
  'plot': ('Chunk size C, tokens', 'P(fact intact in one chunk)'),
  'js': '\n'
        'const P=(C,o)=>p.s>C?0:clamp((C-p.s+1)/(C*(1-o)),0,1);\n'
        'const xs=logspace(32,4096,200), S=p.C*(1-p.o), n=Math.ceil(Math.max(p.L-p.C,0)/S)+1;\n'
        'return {xlog:1,yr:[0,1.02],\n'
        " curves:[{name:'No overlap',pts:xs.map(C=>[C,P(C,0)]),dash:1},{name:'Overlap "
        "'+pct(p.o),pts:xs.map(C=>[C,P(C,p.o)])},\n"
        "         {name:'Operating point',pts:[[p.C,P(p.C,p.o)]],dot:1}],\n"
        " readouts:[['Stride S',fi(S)+' tokens'],['P(fact intact)',pct(P(p.C,p.o))],['Chunks',fi(n)],\n"
        "   ['Index size, float32',fB(n*p.d*4)],['Token overhead from overlap',fmt(1/(1-p.o),3)+'×']]};\n"},
 {'id': 9,
  'stage': 2,
  'slug': 'hybrid_search_rrf',
  'title': 'Hybrid search: BM25 plus dense with RRF',
  'summary': 'Reciprocal rank fusion merges an exact-keyword ranking and a semantic ranking using only their '
             'rank positions.',
  'intuition': 'BM25 catches exact identifiers and rare words, dense vectors catch paraphrases, and each '
               'fails where the other is strong. Reciprocal rank fusion merges them using only ranks, so '
               'neither score scale has to be calibrated.',
  'equations': ['RRF(d) = Σ_r w_r / (k + rank_r(d)),   k ≈ 60 by default',
                'here: RRF = 2·[(1 − w)/(k + r_bm25) + w/(k + r_dense)]',
                'BM25 term: idf · f·(k₁+1) / (f + k₁·(1 − b + b·|D|/avgdl))'],
  'analogy': "Sensor fusion by voting rather than by raw values: you trust each sensor's ordering, not its "
             'units, so a keyword score and a cosine score never need calibrating against each other.',
  'where': 'Engineering search, where queries mix natural language with exact part numbers, error codes, pin '
           'names and acronyms that embeddings blur.',
  'when': 'Use hybrid by default when the corpus holds identifiers. Pure dense search is fine for '
          'conversational FAQs with few codes.',
  'pitfall': 'Fusing scores directly (0.7·cosine + 0.3·BM25) fails because the scales differ per query; fuse '
             'ranks, or normalise each list first.',
  'keywords': {'hybrid': 2,
               'hybrid search': 3,
               'bm25': 3,
               'keyword': 2,
               'search': 1,
               'rrf': 3,
               'fusion': 2,
               'rag': 1,
               'retrieval': 1.5,
               'identifiers': 1},
  'vram': 0,
  'sliders': [('k', 'RRF constant k', 1, 100, 1, 60, ''),
              ('w', 'Dense weight w', 0, 1, 0.05, 0.5, ''),
              ('a1', 'Doc A BM25 rank', 1, 50, 1, 1, ''),
              ('a2', 'Doc A dense rank', 1, 50, 1, 30, ''),
              ('b1', 'Doc B BM25 rank', 1, 50, 1, 8, ''),
              ('b2', 'Doc B dense rank', 1, 50, 1, 6, '')],
  'plot': ('Rank r in one retriever', 'Contribution 1/(k + r)'),
  'js': '\n'
        'const xs=lin(1,100,100), f=(r1,r2)=>2*((1-p.w)/(p.k+r1)+p.w/(p.k+r2));\n'
        'const A=f(p.a1,p.a2), B=f(p.b1,p.b2);\n'
        'return {xlog:1,ylog:1,\n'
        " curves:[{name:'k = '+p.k,pts:xs.map(r=>[r,1/(p.k+r)])},{name:'k = 1 "
        "(top-heavy)',pts:xs.map(r=>[r,1/(1+r)]),dash:1},\n"
        "         {name:'k = 100 (flat)',pts:xs.map(r=>[r,1/(100+r)]),dash:1}],\n"
        " readouts:[['Fused score, doc A',fmt(A,5)],['Fused score, doc B',fmt(B,5)],['Ranked first',A>B?'Doc "
        "A (keyword hit)':A<B?'Doc B (balanced)':'Tie'],\n"
        "   ['Ratio rank-1 to rank-10 weight',fmt((p.k+10)/(p.k+1),3)+'×']]};\n"},
 {'id': 10,
  'stage': 2,
  'slug': 'cross_encoder_rerank',
  'title': 'Cross-encoder re-ranking',
  'summary': 'A fast bi-encoder retrieves a wide candidate set, then a slower cross-encoder reads query and '
             'passage together to pick the best few.',
  'intuition': 'A fast bi-encoder retrieves a wide candidate set for recall, then a slow cross-encoder reads '
               'each query-document pair together and re-orders them for precision. You trade latency on N '
               'pairs for a much better top 3.',
  'equations': ['recall@N = 1 − e^(−N/τ)   (first-stage model)',
                'hit@3, first stage only = 1 − e^(−3/τ)',
                'hit@3, re-ranked = recall@N · q',
                'latency = ⌈N / batch⌉ · t_pair   [ms]'],
  'analogy': 'A two-stage receiver: a cheap wideband detector flags candidates, then a slow matched filter '
             'examines only those. Wide first stage for recall, sharp second stage for precision.',
  'where': 'RAG over manuals and tickets, enterprise search, and any pipeline where the LLM context only has '
           'room for 3 to 5 passages.',
  'when': 'When the right answer is often in the top 50 but not the top 3. Retrieve 20 to 50 fast, re-rank '
          'to 3 to 5. Skip it when first-stage precision is already high or latency is tight.',
  'pitfall': 'Re-ranking cannot recover a passage the first stage never retrieved: N bounds the achievable '
             'recall.',
  'keywords': {'rerank': 3,
               'reranking': 3,
               're-ranking': 3,
               're-rank': 3,
               'cross encoder': 3,
               'cross-encoder': 3,
               'precision': 1,
               'rag': 1,
               'search': 0.5,
               'latency': 0.5},
  'vram': 0,
  'sliders': [('N', 'Candidates N', 5, 200, 1, 50, ''),
              ('tau', 'First-stage recall constant τ', 1, 100, 1, 15, ''),
              ('q', 'Re-ranker accuracy q', 0.5, 1, 0.01, 0.9, ''),
              ('t', 'Cross-encoder time per pair, ms', 1, 50, 1, 8, ''),
              ('bt', 'Pairs per batch', 1, 64, 1, 16, '')],
  'plot': ('Candidates N', 'Probability'),
  'js': '\n'
        'const xs=lin(3,200,198), rec=N=>1-Math.exp(-N/p.tau), h3=1-Math.exp(-3/p.tau);\n'
        'return {yr:[0,1.02],\n'
        " curves:[{name:'Recall@N',pts:xs.map(N=>[N,rec(N)]),dash:1},{name:'Hit@3 after "
        "re-rank',pts:xs.map(N=>[N,rec(N)*p.q])},\n"
        "         {name:'Hit@3 first stage only',pts:[[3,h3],[200,h3]],dash:1},{name:'Operating "
        "point',pts:[[p.N,rec(p.N)*p.q]],dot:1}],\n"
        " readouts:[['Hit@3, first stage',pct(h3)],['Hit@3, re-ranked',pct(rec(p.N)*p.q)],['Re-rank "
        "latency',ms(Math.ceil(p.N/p.bt)*p.t)],\n"
        "   ['Gain in hit@3',(rec(p.N)*p.q-h3>=0?'+':'')+fmt(100*(rec(p.N)*p.q-h3),1)+' points']]};\n"},
 {'id': 11,
  'stage': 2,
  'slug': 'hnsw_ann',
  'title': 'ANN indexes: HNSW graph traversal',
  'summary': 'A layered proximity graph finds near neighbours of a query in roughly logarithmic time instead '
             'of scanning every vector.',
  'intuition': 'HNSW builds a layered proximity graph: sparse long-range links on top, dense local links at '
               'the bottom, and a greedy search walks down the layers. efSearch sets how many candidates the '
               'walk keeps, trading recall against latency.',
  'equations': ['recall(ef) ≈ 1 − exp( −ef·M / (20·log₂ N) )   (illustrative fit, not a benchmark)',
                'distance evaluations ≈ ef·M/2 + M·log₂ N   vs N for brute force',
                'memory ≈ N · (d·b + 2.2·M·4)   [bytes]'],
  'analogy': 'A road network with motorways, main roads and streets: the search drives the sparse top layer '
             'to the right region, then switches to denser layers for the last mile. M is how many roads '
             'leave each junction, ef is how many routes you keep open.',
  'where': 'Vector databases such as Qdrant, Milvus, Weaviate, pgvector and FAISS, serving millions of '
           'embeddings in a few milliseconds.',
  'when': 'Above roughly 50k to 100k vectors, or when brute-force latency exceeds your budget. Typical '
          'start: M = 16, efConstruction = 200, efSearch = 64 to 128, then tune for recall ≥ 0.95.',
  'pitfall': 'High M and ef buy recall with memory and latency. Heavy filtering on metadata can also break '
             'graph connectivity and silently cut recall.',
  'keywords': {'hnsw': 3,
               'ann': 3,
               'vector database': 2,
               'vector index': 2,
               'index': 1,
               'nearest neighbor': 2,
               'faiss': 2,
               'search': 1,
               'latency': 0.5,
               'scale': 1,
               'rag': 0.5},
  'vram': 0,
  'sliders': [('N', 'Vectors N', 3, 9, 0.05, 6, 'p10'),
              ('M', 'Links per node M', 4, 64, 2, 16, ''),
              ('ef', 'efSearch', 10, 500, 1, 64, ''),
              ('d', 'Dim d', 128, 3072, 64, 768, ''),
              ('b', 'Bytes per element', 1, 4, 1, 4, '')],
  'plot': ('efSearch', 'Recall@10 (illustrative)'),
  'js': '\n'
        'const R=(ef,M)=>1-Math.exp(-ef*M/(20*Math.log2(p.N)));\n'
        'const xs=logspace(10,1000,160), vis=p.ef*p.M/2+p.M*Math.log2(p.N);\n'
        'return {xlog:1,yr:[0,1.02],\n'
        " curves:[{name:'M = '+p.M,pts:xs.map(e=>[e,R(e,p.M)])},{name:'M = "
        "'+(2*p.M),pts:xs.map(e=>[e,R(e,2*p.M)]),dash:1},\n"
        "         {name:'Operating point',pts:[[p.ef,R(p.ef,p.M)]],dot:1}],\n"
        " readouts:[['Recall (illustrative)',pct(R(p.ef,p.M))],['Distance evaluations per query',fi(vis)],\n"
        "   ['Speed-up vs brute force',fmt(p.N/vis,1)+'×'],['Index "
        "memory',fB(p.N*(p.d*p.b+2.2*p.M*4))]]};\n"},
 {'id': 12,
  'stage': 3,
  'slug': 'lora_low_rank',
  'title': 'LoRA: low-rank matrix decomposition',
  'summary': 'Freeze the base weights and train two thin matrices whose product is a low-rank update, '
             'cutting trainable parameters by 100× or more.',
  'intuition': 'LoRA freezes the base weight W and learns a low-rank update ΔW = B·A of rank r, so a d×d '
               'change costs only 2·r·d parameters. It works because useful fine-tuning updates have most of '
               'their energy in a few singular directions.',
  'equations': ["W' = W + (α/r) · B·A,   B ∈ ℝ^(d×r), A ∈ ℝ^(r×d)",
                'trainable fraction = 2·r·d / d² = 2r/d',
                'energy captured E(r) = Σ_{i≤r} σ_i² / Σ_{i≤d} σ_i²,   σ_i ∝ i^(−β)'],
  'analogy': 'Like adding a small trim network beside a fixed main circuit: the main board stays as built, '
             'and a low-order correction (rank r instead of full order) shifts the response where you need '
             'it.',
  'where': 'Teaching a model your house style, report format or domain vocabulary (power electronics terms, '
           'internal part codes) on one or two GPUs, and shipping several small adapters on one shared base '
           'model.',
  'when': 'When prompting and RAG are not enough and the change is about format, style or narrow skills. '
          'Start with r = 8 to 16 on attention projections, α = 2r, and add the MLP matrices if quality '
          'stalls.',
  'pitfall': 'LoRA teaches behaviour well but is a poor way to inject large volumes of new facts; use '
             'retrieval for facts that change.',
  'keywords': {'lora': 3,
               'fine-tune': 3,
               'fine tune': 3,
               'fine-tuning': 3,
               'finetune': 3,
               'adapter': 2,
               'peft': 3,
               'qlora': 3,
               'training': 1,
               'low rank': 2},
  'vram': 1,
  'sliders': [('d', 'Hidden dim d', 9, 14, 1, 12, 'p2'),
              ('r', 'Rank r', 0, 9, 1, 4, 'p2'),
              ('be', 'Spectrum decay β', 0.2, 2, 0.05, 0.8, ''),
              ('L', 'Layers', 1, 128, 1, 32, ''),
              ('mpl', 'Adapted matrices per layer', 1, 7, 1, 4, ''),
              ('by', 'Bytes per parameter', 1, 4, 1, 2, '')],
  'plot': ('Rank r', 'Percent'),
  'js': '\n'
        'const D=Math.round(p.d), cs=new Float64Array(D+1);\n'
        'for(let i=1;i<=D;i++) cs[i]=cs[i-1]+Math.pow(i,-2*p.be);\n'
        'const E=r=>cs[Math.min(D,Math.max(1,Math.round(r)))]/cs[D];\n'
        'const xs=logspace(1,D,120), tp=2*p.r*p.d*p.mpl*p.L;\n'
        'return {xlog:1,yr:[0,100],\n'
        " curves:[{name:'Update energy captured',pts:xs.map(r=>[r,100*E(r)])},{name:'Trainable params vs "
        "full',pts:xs.map(r=>[r,100*2*r/p.d]),dash:1},\n"
        "         {name:'Operating point',pts:[[p.r,100*E(p.r)]],dot:1}],\n"
        " readouts:[['Energy captured',pct(E(p.r))],['Trainable fraction per "
        "matrix',pct(2*p.r/p.d)],['Trainable parameters',fP(tp)],\n"
        "   ['Adapter file size',fB(tp*p.by)],['Full fine-tune of the same "
        "matrices',fP(p.d*p.d*p.mpl*p.L)]]};\n"},
 {'id': 13,
  'stage': 3,
  'slug': 'quantization_int4',
  'title': 'Quantization: FP16 to INT4 error grid',
  'summary': 'Store each weight in 8 or 4 bits with a shared scale per group, trading a little accuracy for '
             'a 2× to 4× smaller model.',
  'intuition': 'Quantization stores weights with fewer bits, and each group of g weights shares one scale '
               'set by its largest magnitude. Every extra bit buys about 6 dB of '
               'signal-to-quantization-noise, and one outlier in a group raises the step size for all its '
               'neighbours.',
  'equations': ['SQNR ≈ 6.02·b + 4.77 − 20·log₁₀(CF)   [dB],   CF = peak / rms',
                'CF of a Gaussian group of g weights ≈ √(2 ln g);  with an outlier, CF = max(√(2 ln g), '
                'x_out/σ)',
                'step Δ = 2·CF·σ / (2^b − 1)',
                'bits per weight = b + 16/g (FP16 scale per group);  weights = P · (b + 16/g) / 8   [bytes]'],
  'analogy': 'This is ADC quantization. Each group is a channel with its own full-scale range. Outlier '
             'weights raise the crest factor, so the step size grows and every small weight in that group '
             'loses resolution, which is why small groups help.',
  'where': 'Running 7B to 70B models on a single GPU, laptop or edge box (GGUF for llama.cpp, AWQ and GPTQ '
           'for GPU serving), and cutting memory bandwidth to speed up decoding.',
  'when': 'When the model does not fit in VRAM, or decode is memory-bound (module 20). INT8 is nearly '
          'lossless, 4-bit with group size 64 to 128 is the usual sweet spot, below 4 bits quality drops '
          'noticeably.',
  'pitfall': 'Always re-run your evals after quantizing. Average perplexity can look fine while maths, code '
             'or rare-language tasks degrade.',
  'keywords': {'quantization': 3,
               'quantize': 3,
               'quantized': 3,
               'int4': 3,
               'int8': 3,
               '4-bit': 3,
               '4 bit': 3,
               'gguf': 3,
               'awq': 3,
               'gptq': 3,
               'vram': 2,
               'local': 1,
               'laptop': 1,
               'edge': 1,
               'memory': 0.5,
               'llama.cpp': 2,
               'ollama': 2},
  'vram': 2,
  'sliders': [('b', 'Bits b', 2, 8, 1, 4, ''),
              ('g', 'Group size g', 5, 10, 1, 7, 'p2'),
              ('out', 'Outlier, multiples of σ (0 = none)', 0, 20, 0.5, 0, ''),
              ('P', 'Parameters, billions', 0.5, 70, 0.5, 7, ''),
              ('vram', 'VRAM, GB', 1, 48, 0.5, 4, ''),
              ('kv', 'KV cache and activations, GB', 0, 8, 0.1, 0.6, '')],
  'plot': ('Bits b', 'SQNR, dB'),
  'js': '\n'
        'const cfg=Math.sqrt(2*Math.log(p.g)), cf=Math.max(cfg,p.out), '
        'S=(b,c)=>6.02*b+4.77-20*Math.log10(c);\n'
        "const ref=p.out>0?cf:Math.max(cfg,12), refName=p.out>0?'With this '+fmt(p.out,1)+'σ outlier':'For "
        "comparison: one 12σ outlier';\n"
        'const xs=lin(2,8,61), bpw=p.b+16/p.g, wGB=p.P*bpw/8, need=wGB+p.kv, '
        'maxP=Math.max(0,(p.vram-p.kv)*8/bpw);\n'
        'return {xr:[2,8],\n'
        " curves:[{name:'No outlier, g = "
        "'+fi(p.g),pts:xs.map(b=>[b,S(b,cfg)])},{name:refName,pts:xs.map(b=>[b,S(b,ref)]),dash:1},\n"
        "         {name:'Operating point',pts:[[p.b,S(p.b,cf)]],dot:1}],\n"
        " readouts:[['SQNR',fmt(S(p.b,cf),1)+' dB (≈ '+fmt((S(p.b,cf)-1.76)/6.02,1)+' ENOB)'],['Crest "
        "factor',fmt(cf,2)],\n"
        "   ['Step Δ',fmt(2*cf/(Math.pow(2,p.b)-1),4)+' σ'],['Bits per weight incl. scales',fmt(bpw,3)],\n"
        "   ['Weights in memory',fmt(wGB,2)+' GB'],['Fits in '+fmt(p.vram,1)+' GB VRAM?',need<=p.vram?'Yes, "
        "'+fmt(p.vram-need,2)+' GB spare':'No, short by '+fmt(need-p.vram,2)+' GB','warn'],\n"
        "   ['Largest model that fits',fmt(maxP,1)+' B parameters']]};\n"},
 {'id': 14,
  'stage': 4,
  'slug': 'react_agent_loop',
  'title': 'Agent loops: ReAct state transitions',
  'summary': 'The model alternates Thought, Action and Observation until it can answer, with a hard cap on '
             'iterations.',
  'intuition': 'A ReAct agent loops think, act (call a tool), observe, until it reaches the goal or the step '
               'limit. Each step succeeds only with some probability and adds to the context, so success '
               'rate and token cost both depend on the iteration cap.',
  'equations': ['P(done within K) = P( Binomial(K, p) ≥ s ) = Σ_{j=s}^{K} C(K,j) p^j (1−p)^(K−j)',
                'expected iterations to finish = s / p',
                'tokens after i iterations = i·T₀ + Δ·i(i−1)/2   (context grows by Δ per step)'],
  'analogy': 'A firmware state machine with a watchdog timer. Each loop polls a peripheral (the tool) and '
             'decides the next state from the reading, and the watchdog forces a safe exit if the loop never '
             'converges.',
  'where': 'Multi-step tasks where the next step depends on what a tool returns: datasheet lookup followed '
           'by calculation, debugging from logs, and research across several sources.',
  'when': 'When the path is not known in advance. If the steps are fixed, a plain scripted pipeline is '
          'cheaper, faster and easier to test than an agent loop.',
  'pitfall': 'Without a cap and a repeated-action check, an agent can loop on the same failing tool call and '
             'burn tokens until the context is full.',
  'keywords': {'agent': 3,
               'agents': 3,
               'agentic': 2,
               'react': 3,
               'loop': 2,
               'autonomous': 2,
               'planning': 1,
               'workflow': 1,
               'multi-step': 2,
               'iterations': 1},
  'vram': 0,
  'sliders': [('p', 'Per-step success p', 0.3, 1, 0.01, 0.8, ''),
              ('s', 'Steps needed s', 1, 10, 1, 4, ''),
              ('K', 'Iteration cap K', 1, 30, 1, 10, ''),
              ('T0', 'Base tokens per turn', 200, 8000, 100, 2000, ''),
              ('dl', 'Observation tokens per step Δ', 50, 3000, 50, 500, '')],
  'plot': ('Iteration cap K', 'P(task done within K)'),
  'js': '\n'
        'const C=(n,k)=>{let r=1;for(let i=1;i<=k;i++)r=r*(n-k+i)/i;return r};\n'
        'const P=K=>{let s=0;for(let j=p.s;j<=K;j++)s+=C(K,j)*Math.pow(p.p,j)*Math.pow(1-p.p,K-j);return '
        'Math.min(1,s)};\n'
        'const tok=i=>i*p.T0+p.dl*i*(i-1)/2, ei=p.s/p.p, xs=lin(1,30,30);\n'
        'return {yr:[0,1.02],xr:[1,30],\n'
        " curves:[{name:'p = '+fmt(p.p,2),pts:xs.map(K=>[K,P(K)])},{name:'Operating "
        "point',pts:[[p.K,P(p.K)]],dot:1}],\n"
        " readouts:[['P(done within K)',pct(P(p.K))],['Expected iterations',fmt(ei,2)],['Tokens at expected "
        "finish',fi(tok(Math.ceil(ei)))],\n"
        "   ['Tokens if the cap is hit',fi(tok(p.K))],['Runs that hit the watchdog',pct(1-P(p.K))]]};\n"},
 {'id': 15,
  'stage': 4,
  'slug': 'tool_calling_mcp',
  'title': 'Tool calling and MCP schema routing',
  'summary': "The model reads each tool's name, description and parameter schema, picks one, and fills its "
             'arguments as structured JSON.',
  'intuition': "The model picks a tool by matching the request against every tool's name and description, so "
               'overlapping descriptions behave like overlapping address ranges on a bus. Each extra similar '
               'tool raises the chance of a wrong call and costs schema tokens on every request.',
  'equations': ['P(correct tool) = 1 / (1 + (T − 1) · e^(−β(1 − ρ)))',
                "ρ = similarity of a wrong tool's description to the request, β = decision sharpness",
                'schema tokens per request = T · tokens per tool'],
  'analogy': 'Like address decoding on a bus: each tool description is a chip-select line. Vague '
             'descriptions overlap, two chips respond to the same address, and you get contention, which '
             'here means the wrong tool or a coin-flip choice.',
  'where': 'Function calling in any LLM API, MCP servers that expose your lab tools, databases or ticketing '
           'systems, and agents that choose between 5 and 50 tools.',
  'when': 'Every time you add or rename a tool. Write descriptions that say what the tool does, when to use '
          'it and what each parameter means with units, and keep tool count per agent small.',
  'pitfall': 'If a required argument is missing, the model should ask, not guess. A guessed duty cycle sent '
             'to real hardware is a safety bug, so validate arguments server-side too.',
  'keywords': {'tool': 2,
               'tools': 2,
               'tool calling': 3,
               'tool use': 3,
               'function calling': 3,
               'mcp': 3,
               'server': 1,
               'routing': 2,
               'schema': 1,
               'api': 1},
  'vram': 0,
  'sliders': [('T', 'Tools exposed T', 1, 100, 1, 20, ''),
              ('rho', 'Description overlap ρ', 0, 0.95, 0.01, 0.5, ''),
              ('be', 'Decision sharpness β', 1, 30, 0.5, 10, ''),
              ('tpt', 'Schema tokens per tool', 50, 1000, 10, 250, '')],
  'plot': ('Tools exposed T', 'P(correct tool)'),
  'js': '\n'
        'const P=(T,r)=>1/(1+(T-1)*Math.exp(-p.be*(1-r)));\n'
        'const xs=lin(1,100,100);\n'
        'return {yr:[0,1.02],\n'
        " curves:[{name:'Overlap ρ = '+fmt(p.rho,2),pts:xs.map(T=>[T,P(T,p.rho)])},{name:'Well separated ρ = "
        "0.2',pts:xs.map(T=>[T,P(T,0.2)]),dash:1},\n"
        "         {name:'Operating point',pts:[[p.T,P(p.T,p.rho)]],dot:1}],\n"
        " readouts:[['P(correct tool)',pct(P(p.T,p.rho))],['Wrong calls per "
        "1,000',fi(1000*(1-P(p.T,p.rho)))],\n"
        "   ['Schema tokens per request',fi(p.T*p.tpt)]]};\n"},
 {'id': 16,
  'stage': 4,
  'slug': 'agent_memory_decay',
  'title': 'Agentic memory: decay and consolidation',
  'summary': 'Keep recent turns verbatim, compress older ones into a summary, and keep durable facts only '
             'while their importance outweighs their age.',
  'intuition': 'Long-term memory for an agent is a store whose items lose weight with time unless they are '
               'used again. Like DRAM, each memory leaks and needs refreshing, and consolidation makes '
               'refreshed memories leak more slowly.',
  'equations': ['s(t) = e^(−t/τ) between refreshes;  on refresh s → 1 and τ → κ·τ (consolidation)',
                'forgotten when s(t) < θ;  without refresh at t = τ · ln(1/θ)'],
  'analogy': 'An RC low-pass with refresh, like DRAM: every memory leaks charge with time constant τ, each '
             'mention refreshes it, and a sense threshold θ decides which bits are still readable.',
  'where': 'Long-running assistants, support agents that remember a customer across sessions, and coding '
           'agents that work for hours on one task.',
  'when': 'Once conversations outgrow the context window or cost per turn climbs. Summarise at a fixed token '
          'mark, store user preferences explicitly, and confirm before saving anything sensitive.',
  'pitfall': 'Summaries lose detail and can drift. Keep the exact wording of user rules and decisions, and '
             'never let a summary invent a preference the user did not state.',
  'keywords': {'memory': 3,
               'agent memory': 3,
               'long-term memory': 3,
               'personalization': 2,
               'conversation': 1,
               'chat': 1,
               'assistant': 1,
               'recall': 1,
               'agent': 1},
  'vram': 0,
  'sliders': [('tau', 'Time constant τ, days', 1, 60, 0.5, 7, ''),
              ('R', 'Refresh interval, days (0 = never)', 0, 30, 1, 5, ''),
              ('kap', 'Consolidation factor κ', 1, 3, 0.05, 1.3, ''),
              ('th', 'Read threshold θ', 0.05, 0.9, 0.01, 0.3, ''),
              ('H', 'Horizon, days', 30, 180, 5, 60, '')],
  'plot': ('Days', 'Memory strength s'),
  'js': '\n'
        'const dt=0.25, pts=[], raw=[]; let s=1, tau=p.tau, next=p.R>0?p.R:Infinity, cross=null;\n'
        'for(let t=0;t<=p.H+1e-9;t+=dt){ if(t>=next-1e-9){s=1;tau*=p.kap;next+=p.R;}\n'
        '  pts.push([t,s]); raw.push([t,Math.exp(-t/p.tau)]); if(cross===null&&s<p.th)cross=t; '
        's*=Math.exp(-dt/tau); }\n'
        'return {yr:[0,1.02],xr:[0,p.H],\n'
        " curves:[{name:'With refresh',pts},{name:'Never refreshed',pts:raw,dash:1},{name:'Threshold "
        "θ',pts:[[0,p.th],[p.H,p.th]],dash:1}],\n"
        " readouts:[['Forgotten without refresh at',fmt(p.tau*Math.log(1/p.th),1)+' days'],\n"
        "   ['With refresh, first drop below θ',cross===null?'Never within '+p.H+' days':fmt(cross,1)+' "
        "days'],['Time constant at horizon',fmt(tau,1)+' days']]};\n"},
 {'id': 17,
  'stage': 5,
  'slug': 'evals_ndcg',
  'title': 'Evals: precision, recall and NDCG@k',
  'summary': 'Score a ranked result list against graded relevance labels so every change to prompts, chunks '
             'or models is measured, not guessed.',
  'intuition': 'An eval set with known relevant answers turns retrieval quality into numbers you can track. '
               'Precision asks how much of the top k is right, recall how much of the right material you '
               'found, and NDCG rewards putting it near the top.',
  'equations': ['P@k = hits(k) / k;   R@k = hits(k) / R',
                'DCG@k = Σ_{i≤k} rel_i / log₂(i + 1);   NDCG@k = DCG@k / IDCG@k',
                'toy ranker: relevant items sit at ranks ⌈j / q⌉, j = 1…R'],
  'analogy': 'This is a test bench with a golden reference. Precision is like false-alarm rate, recall like '
             'detection probability, and NDCG weights early hits more, the way a control loop cares most '
             'about the first few cycles of the response.',
  'where': 'RAG retrieval tuning, search ranking, re-ranker selection and regression tests in CI for prompt '
           'or model changes.',
  'when': 'Before and after every change to chunk size, embedding model, hybrid weights, re-ranker or '
          'prompt. Build a golden set of 50 to 200 real queries with graded labels first.',
  'pitfall': 'A metric on 10 queries is noise. Report the eval set size and look at per-query failures, not '
             'only the average.',
  'keywords': {'eval': 3,
               'evals': 3,
               'evaluation': 3,
               'benchmark': 2,
               'precision': 2,
               'recall': 2,
               'ndcg': 3,
               'quality': 1,
               'testing': 1,
               'metrics': 2,
               'rag': 0.5},
  'vram': 0,
  'sliders': [('R', 'Relevant items R', 1, 20, 1, 5, ''),
              ('q', 'Ranker quality q', 0.05, 1, 0.01, 0.5, ''),
              ('k', 'Cut-off k', 1, 20, 1, 5, '')],
  'plot': ('Cut-off k', 'Score'),
  'js': '\n'
        'const ranks=[]; for(let j=1;j<=p.R;j++){let r=Math.ceil(j/p.q); while(ranks.includes(r))r++; '
        'ranks.push(r);}\n'
        'const m=k=>{const h=ranks.filter(r=>r<=k); const dcg=h.reduce((s,r)=>s+1/Math.log2(r+1),0);\n'
        '  let id=0; for(let i=1;i<=Math.min(k,p.R);i++) id+=1/Math.log2(i+1); return '
        '{P:h.length/k,R:h.length/p.R,N:id?dcg/id:0}};\n'
        'const ks=lin(1,20,20), c=m(p.k);\n'
        'return {yr:[0,1.02],xr:[1,20],\n'
        ' '
        "curves:[{name:'Precision@k',pts:ks.map(k=>[k,m(k).P])},{name:'Recall@k',pts:ks.map(k=>[k,m(k).R]),dash:1},\n"
        "         {name:'NDCG@k',pts:ks.map(k=>[k,m(k).N])},{name:'At k = '+p.k,pts:[[p.k,c.N]],dot:1}],\n"
        " readouts:[['Precision@'+p.k,fmt(c.P,3)],['Recall@'+p.k,fmt(c.R,3)],['NDCG@'+p.k,fmt(c.N,3)],\n"
        "   ['Relevant ranks',ranks.slice(0,10).join(', ')+(ranks.length>10?' …':'')]]};\n"},
 {'id': 18,
  'stage': 5,
  'slug': 'observability_waterfall',
  'title': 'Observability: latency and token waterfall',
  'summary': 'Trace every span of a multi-step AI request so you can see where time and tokens actually go.',
  'intuition': 'A trace splits one request into timed spans so you can see which step sets the latency. Only '
               'the critical path matters: speeding up a span that runs in parallel with a longer one saves '
               'nothing.',
  'equations': ['t_prefill = N_prompt / v_prefill;  t_decode = N_out / v_decode',
                'TTFT = t_before_LLM + t_prefill + 1/v_decode',
                'sequential: t_before = t_ret + t_rr + t_tool;  parallel: t_before = max(t_ret + t_rr, '
                't_tool)'],
  'analogy': 'A timing diagram on a logic analyser: the critical path, not the sum of all activity, sets the '
             'latency, and parallel branches only help if they are on that path.',
  'where': 'Production RAG and agent services, latency SLOs on chat products, and cost reviews where token '
           'counts per step matter.',
  'when': 'From the first prototype that has more than one step. Trace TTFT, retrieval, each tool call and '
          'each LLM pass with OpenTelemetry-style spans before you optimise anything.',
  'pitfall': 'Averages hide the tail. Watch p95 and p99 per span: one slow tool at p99 can dominate '
             'user-perceived latency.',
  'keywords': {'latency': 3,
               'observability': 3,
               'tracing': 3,
               'trace': 2,
               'monitoring': 2,
               'ttft': 3,
               'performance': 2,
               'production': 1,
               'opentelemetry': 2,
               'slow': 1},
  'vram': 0,
  'sliders': [('np', 'Prompt tokens', 7, 15, 0.1, 12, 'p2'),
              ('vp', 'Prefill speed, tokens/s', 500, 20000, 100, 4000, ''),
              ('ret', 'Retrieval, ms', 5, 500, 5, 80, ''),
              ('rr', 'Re-rank, ms', 0, 500, 5, 120, ''),
              ('tool', 'Tool call, ms', 0, 3000, 10, 600, ''),
              ('no', 'Output tokens', 10, 2000, 10, 300, ''),
              ('vd', 'Decode speed, tokens/s', 5, 200, 1, 40, ''),
              ('par', 'Run retrieval and tool in parallel (0 or 1)', 0, 1, 1, 0, '')],
  'plot': ('Time, ms', 'Span'),
  'js': '\n'
        'const spans=[]; let pre;\n'
        "if(p.par>=0.5){spans.push(['Retrieval',0,p.ret],['Re-rank',p.ret,p.ret+p.rr],['Tool "
        "call',0,p.tool]);pre=Math.max(p.ret+p.rr,p.tool);}\n"
        "else{spans.push(['Retrieval',0,p.ret],['Re-rank',p.ret,p.ret+p.rr],['Tool "
        "call',p.ret+p.rr,p.ret+p.rr+p.tool]);pre=p.ret+p.rr+p.tool;}\n"
        'const tp=1000*p.np/p.vp, td=1000*p.no/p.vd;\n'
        "spans.push(['Prefill',pre,pre+tp],['Decode',pre+tp,pre+tp+td]);\n"
        'const tot=pre+tp+td, ttft=pre+tp+1000/p.vd;\n'
        'return {yticks:spans.map((s,i)=>[spans.length-i,s[0]]),yr:[0.3,spans.length+0.7],xr:[0,tot*1.05],\n'
        " curves:spans.map((s,i)=>({name:s[0]+' "
        "'+ms(s[2]-s[1]),pts:[[s[1],spans.length-i],[s[2],spans.length-i]],width:14})),\n"
        " readouts:[['Time to first token',ms(ttft)],['Total latency',ms(tot)],['Decode share of "
        "total',pct(td/tot)],\n"
        "   ['Saving from running in parallel',ms(p.ret+p.rr+p.tool-Math.max(p.ret+p.rr,p.tool))]]};\n"},
 {'id': 19,
  'stage': 5,
  'slug': 'guardrail_thresholds',
  'title': 'Guardrails: semantic boundary thresholds',
  'summary': 'Fast similarity checks before and after the model block prompt injections, off-topic requests '
             'and answers the sources do not support.',
  'intuition': 'A guardrail classifier gives each request a risk score and blocks it above a threshold. '
               'Benign and harmful scores overlap, so the threshold trades false refusals against missed '
               'attacks, just like a trip point trades nuisance trips against missed faults.',
  'equations': ['FRR = 1 − Φ((θ − μ₀)/σ),   miss rate = Φ((θ − μ₁)/σ)',
                'precision of blocks = π(1 − miss) / (π(1 − miss) + (1 − π)·FRR)',
                'Φ(z) = ½·[1 + erf(z/√2)];  π = prevalence of harmful requests'],
  'analogy': 'A window comparator on a sensor line: inside the allowed band passes, outside trips the '
             'protection. Set the thresholds too tight and you get nuisance trips (false refusals); too '
             'loose and real faults (attacks) get through.',
  'where': 'Customer-facing assistants, RAG bots limited to your product docs, and agents with tool access '
           'where an injected instruction could trigger a real action.',
  'when': 'Always on public or tool-using deployments. Put cheap classifiers on input and output, keep the '
          'system prompt and tool permissions as the real defence, and tune thresholds on a labelled set of '
          'real traffic.',
  'pitfall': 'Similarity thresholds catch known patterns, not novel attacks. Treat them as one layer, and '
             'give tools least privilege so a missed injection cannot do much harm.',
  'keywords': {'guardrail': 3,
               'guardrails': 3,
               'safety': 3,
               'moderation': 3,
               'jailbreak': 3,
               'prompt injection': 3,
               'filter': 2,
               'classifier': 2,
               'security': 2,
               'production': 1},
  'vram': 0,
  'sliders': [('m0', 'Benign mean μ₀', 0, 1, 0.01, 0.3, ''),
              ('m1', 'Harmful mean μ₁', 0, 1, 0.01, 0.75, ''),
              ('sg', 'Spread σ', 0.02, 0.3, 0.01, 0.1, ''),
              ('th', 'Threshold θ', 0, 1, 0.01, 0.55, ''),
              ('pi', 'Harmful prevalence π', -4, -0.3, 0.05, -2, 'p10')],
  'plot': ('Risk score', 'Probability density'),
  'js': '\n'
        'const pdf=(x,m)=>Math.exp(-0.5*((x-m)/p.sg)**2)/(p.sg*Math.sqrt(2*Math.PI));\n'
        'const xs=lin(0,1,301), frr=1-Phi((p.th-p.m0)/p.sg), miss=Phi((p.th-p.m1)/p.sg);\n'
        'const ymax=1.1/(p.sg*Math.sqrt(2*Math.PI)), '
        'prec=p.pi*(1-miss)/(p.pi*(1-miss)+(1-p.pi)*frr+1e-300);\n'
        'return {xr:[0,1],yr:[0,ymax],\n'
        " curves:[{name:'Benign requests',pts:xs.map(x=>[x,pdf(x,p.m0)])},{name:'Harmful "
        "requests',pts:xs.map(x=>[x,pdf(x,p.m1)])},\n"
        "         {name:'Threshold θ',pts:[[p.th,0],[p.th,ymax]],dash:1}],\n"
        " readouts:[['False refusal rate',pct(frr)],['Missed harmful requests',pct(miss)],\n"
        "   ['False refusals per 10,000 benign',fi(1e4*frr)],['Precision of a block',pct(prec)]]};\n"},
 {'id': 20,
  'stage': 5,
  'slug': 'inference_roofline',
  'title': 'Inference: prefill versus decode roofline',
  'summary': 'Prefill processes the whole prompt in parallel and is compute-bound; decode emits one token at '
             'a time, rereads every weight and is memory-bound.',
  'intuition': 'The roofline says a kernel runs at the lower of peak compute and memory bandwidth times '
               'arithmetic intensity (FLOPs per byte moved). Prefill reuses each weight across many prompt '
               'tokens and is compute-bound; single-stream decode reads every weight per token and is '
               'bandwidth-bound.',
  'equations': ['attainable = min( F_peak, B_mem · I )   [FLOP/s],   ridge I* = F_peak / B_mem',
                'I_decode ≈ 2·batch / bytes per param;   I_prefill ≈ 2·N_prompt / bytes per param   '
                '[FLOP/byte]',
                'tokens/s = attainable / (2·P)   (2 FLOPs per parameter per token)'],
  'analogy': 'The same as a DSP or MCU running out of external SDRAM: a FIR loop with one MAC per sample '
             'fetched is bandwidth-bound, a block FFT that reuses data in cache is compute-bound. Batching '
             'is the inference version of reusing each fetched coefficient for many samples.',
  'where': 'Picking GPUs for serving, sizing batch and concurrency, deciding between INT4 and FP16, and '
           'explaining why tokens per second per user fall while total throughput rises.',
  'when': 'At capacity planning and before buying hardware. If decode sits far left of the ridge, spend on '
          'memory bandwidth, quantization or larger batches, not on more FLOPs.',
  'pitfall': 'These are ideal upper bounds from datasheet peaks. Real systems reach roughly 50 to 80% of '
             'bandwidth and less of peak compute, so measure.',
  'keywords': {'inference': 3,
               'roofline': 3,
               'gpu': 2,
               'throughput': 2,
               'tokens per second': 3,
               'latency': 1,
               'hardware': 2,
               'vram': 2,
               'local': 1,
               'batch': 2,
               'bandwidth': 2,
               'serving': 2,
               'laptop': 1},
  'vram': 2,
  'sliders': [('F', 'Peak compute, TFLOPS', 1, 200, 0.5, 10, ''),
              ('B', 'Memory bandwidth, GB/s', 50, 3000, 10, 192, ''),
              ('P', 'Parameters, billions', 0.5, 70, 0.5, 3, ''),
              ('bpp', 'Bytes per parameter', 0.5, 2, 0.0625, 0.5625, ''),
              ('bs', 'Batch, sequences', 1, 64, 1, 1, ''),
              ('np', 'Prompt tokens', 4, 14, 1, 10, 'p2'),
              ('vram', 'VRAM, GB', 1, 48, 0.5, 4, '')],
  'plot': ('Arithmetic intensity, FLOP/byte', 'Attainable TFLOP/s'),
  'js': '\n'
        'const att=I=>Math.min(p.F,p.B*1e9*I/1e12), ridge=p.F*1e12/(p.B*1e9);\n'
        'const Id=2*p.bs/p.bpp, Ip=2*p.np/p.bpp, xs=logspace(0.1,1e4,200);\n'
        'const tok=att(Id)*1e12/(2*p.P*1e9), w=p.P*p.bpp;\n'
        'return {xlog:1,ylog:1,xr:[0.1,1e4],\n'
        ' '
        "curves:[{name:'Roofline',pts:xs.map(I=>[I,att(I)])},{name:'Decode',pts:[[Id,att(Id)]],dot:1},{name:'Prefill',pts:[[Ip,att(Ip)]],dot:1}],\n"
        " readouts:[['Ridge point',fmt(ridge,1)+' "
        "FLOP/byte'],['Decode',(Id<ridge?'bandwidth-bound':'compute-bound')+' at '+fmt(Id,1)+' FLOP/byte'],\n"
        "   ['Decode speed per sequence',fmt(tok/p.bs,1)+' tokens/s'],['Aggregate decode',fmt(tok,1)+' "
        "tokens/s'],\n"
        "   ['Prefill of '+fi(p.np)+' tokens',ms(1000*2*p.P*1e9*p.np/(att(Ip)*1e12))],\n"
        "   ['Weights '+fmt(w,2)+' GB in '+fmt(p.vram,1)+' GB VRAM',w<=p.vram?'Fits':'Does not "
        "fit',w<=p.vram?'':'warn']]};\n"}]

MODULE_BY_ID = {m["id"]: m for m in MODULES}

# Generic words that should not count as a match on their own.
_STOP = {"the", "a", "an", "and", "or", "for", "with", "of", "to", "in", "on", "my", "using"}


def _output_root() -> Path:
    env = os.environ.get("LLM_SANDBOX_OUTPUT_DIR", "").strip()
    return Path(env).expanduser().resolve() if env else Path(__file__).resolve().parent.parent


def _norm(text: str) -> str:
    t = (text or "").lower().replace("_", " ").replace("/", " ")
    return re.sub(r"\s+", " ", t).strip()


def _has_term(term: str, text: str) -> bool:
    pattern = r"(?<![a-z0-9])" + re.escape(term) + r"(?:s|es)?(?![a-z0-9])"
    return re.search(pattern, text) is not None


def _clamp(x: float, lo: float, hi: float) -> float:
    return max(lo, min(hi, x))


def _summary(m: dict) -> dict:
    return {
        "id": m["id"],
        "stage": ROMAN[m["stage"]],
        "stage_name": STAGES[m["stage"]],
        "title": m["title"],
        "summary": m["summary"],
        "ece_analogy": m["analogy"],
    }


def _vram_note(vram_gb: float) -> str:
    kv = 0.6
    bpw = 4 + 16 / 128  # INT4 with one FP16 scale per 128 weights
    max_b = max(0.0, (vram_gb - kv) * 8 / bpw)
    return (f"At {vram_gb:g} GB VRAM, INT4 weights (group size 128) fit a model of about "
            f"{max_b:.1f} B parameters after {kv} GB for KV cache and activations. "
            "Decode speed is then set by memory bandwidth, see module 20.")


def recommend(idea: str, task: str, max_modules: int = 6, vram_gb: float = 4.0) -> dict:
    """Pure-Python scorer used by the recommend_modules tool."""
    max_modules = int(_clamp(int(max_modules or 6), 1, len(MODULES)))
    vram_gb = float(_clamp(float(vram_gb if vram_gb is not None else 4.0), 0.5, 1024.0))
    text = _norm(f"{idea or ''} {task or ''}")[:4000]
    vram_w = 1.5 if vram_gb <= 6 else 0.75 if vram_gb <= 12 else 0.0
    scored = []
    for m in MODULES:
        hits = [t for t in m["keywords"] if t not in _STOP and _has_term(t, text)]
        score = sum(m["keywords"][t] for t in hits)
        reasons = [f"matches '{t}'" for t in hits]
        if m["vram"] and vram_w:
            score += vram_w * (2.0 if m["vram"] >= 2 else 0.5)
            reasons.append(f"relevant to a {vram_gb:g} GB VRAM budget")
        scored.append((score, -m["id"], m, reasons))
    scored.sort(key=lambda s: (s[0], s[1]), reverse=True)
    picked = [s for s in scored if s[0] > 0][:max_modules]
    fallback = False
    if not picked:
        fallback = True
        starter = [1, 6, 7, 9, 13, 14, 17, 20]
        picked = [(0.0, -i, MODULE_BY_ID[i], ["core starter set, no keyword matched"]) for i in starter][:max_modules]
    recs = []
    for rank, (score, _, m, reasons) in enumerate(picked, 1):
        r = _summary(m)
        r.update(rank=rank, score=round(float(score), 2), reasons=reasons, when_to_use=m["when"])
        recs.append(r)
    return {
        "idea": idea,
        "task": task,
        "vram_gb": vram_gb,
        "fallback_used": fallback,
        "hardware_note": _vram_note(vram_gb),
        "recommendations": recs,
    }


# ---------------------------------------------------------------------------
# HTML generation
# ---------------------------------------------------------------------------
CSS = r"""
:root{--bg:#f7f7f4;--card:#ffffff;--ink:#1d1d1b;--mut:#5f5e5a;--line:#d9d8d2;--acc:#0f6e56;--warn:#a32d2d;
--c0:#185fa5;--c1:#d85a30;--c2:#0f6e56;--c3:#854f0b;--c4:#7f4fb3;--c5:#c03f72;--grid:#e6e5df}
@media (prefers-color-scheme:dark){:root{--bg:#161615;--card:#1f1f1d;--ink:#ecebe6;--mut:#a4a39d;--line:#3a3a37;--acc:#5dcaa5;
--warn:#f09595;--c0:#85b7eb;--c1:#f0997b;--c2:#5dcaa5;--c3:#ef9f27;--c4:#c3a3ef;--c5:#f2a0c4;--grid:#2c2c2a}}
*{box-sizing:border-box}
body{margin:0;background:var(--bg);color:var(--ink);font:15px/1.55 system-ui,-apple-system,"Segoe UI",Roboto,sans-serif}
main{max-width:1060px;margin:0 auto;padding:20px 18px 48px}
a{color:var(--acc)}
h1{font-size:1.55rem;margin:.2rem 0 .3rem}h2{font-size:1.1rem;margin:1.4rem 0 .5rem}
.crumb,.meta{color:var(--mut);font-size:.88rem}
.card{background:var(--card);border:1px solid var(--line);border-radius:10px;padding:14px 16px;margin:12px 0}
.analogy{border-left:4px solid var(--acc)}
.eq{font-family:"Cambria Math","STIX Two Math","Latin Modern Math",Georgia,serif;font-size:1.02rem;margin:.25rem 0;overflow-x:auto;white-space:nowrap}
.grid2{display:grid;grid-template-columns:minmax(0,1fr) minmax(0,1.45fr);gap:14px}
@media (max-width:820px){.grid2{grid-template-columns:1fr}}
.ctl{display:block;margin:0 0 10px}.ctl span{display:flex;justify-content:space-between;gap:8px;font-size:.9rem}
.ctl b{font-variant-numeric:tabular-nums;color:var(--acc)}
input[type=range]{width:100%;accent-color:var(--acc)}
svg.plot{width:100%;height:auto;display:block}
svg.plot text{fill:var(--mut);font-size:11px}svg.plot .ax{stroke:var(--mut);stroke-width:1}svg.plot .gr{stroke:var(--grid);stroke-width:1}
.legend{display:flex;flex-wrap:wrap;gap:6px 16px;font-size:.85rem;color:var(--mut);margin-top:6px}
.legend i{display:inline-block;width:18px;height:3px;vertical-align:middle;margin-right:5px;border-radius:2px}
table{border-collapse:collapse;width:100%;font-size:.9rem}td,th{border-bottom:1px solid var(--line);padding:5px 6px;text-align:left;vertical-align:top}
td.v{text-align:right;font-variant-numeric:tabular-nums;font-weight:600}td.warn{color:var(--warn)}
#err{color:var(--warn);font-weight:600}
.cards{display:grid;grid-template-columns:repeat(auto-fill,minmax(300px,1fr));gap:12px}
.cards .card{margin:0}.tag{display:inline-block;font-size:.78rem;border:1px solid var(--line);border-radius:999px;padding:1px 8px;margin:2px 4px 2px 0;color:var(--mut)}
.score{float:right;font-weight:700;color:var(--acc)}
nav.pn{display:flex;justify-content:space-between;gap:12px;margin-top:22px}
footer{color:var(--mut);font-size:.8rem;margin-top:28px}
"""

JS_LIB = r"""
const lin=(a,b,n)=>Array.from({length:n},(_,i)=>n<2?a:a+(b-a)*i/(n-1));
const logspace=(a,b,n)=>{const la=Math.log10(a),lb=Math.log10(b);return Array.from({length:n},(_,i)=>Math.pow(10,la+(lb-la)*i/(n-1)))};
const clamp=(x,a,b)=>Math.max(a,Math.min(b,x));
function softmax(z){const m=Math.max(...z);const e=z.map(v=>Math.exp(v-m));const s=e.reduce((a,b)=>a+b,0);return e.map(v=>v/s)}
function erf(x){const s=x<0?-1:1;x=Math.abs(x);const t=1/(1+0.3275911*x);
 return s*(1-((((1.061405429*t-1.453152027)*t+1.421413741)*t-0.284496736)*t+0.254829592)*t*Math.exp(-x*x))}
const Phi=z=>0.5*(1+erf(z/Math.SQRT2));
function fmt(x,d=3){if(typeof x!=='number'||!isFinite(x))return x===Infinity?'∞':x===-Infinity?'−∞':'—';
 const a=Math.abs(x);if(a!==0&&(a>=1e6||a<1e-3))return x.toExponential(2);return x.toFixed(d)}
const fi=x=>isFinite(x)?Math.round(x).toLocaleString('en-US'):'—';
const pct=x=>{if(!isFinite(x))return '—';const v=100*x,a=Math.abs(v);return (a===0?'0':a<0.01?v.toExponential(1):a<1?v.toFixed(3):a<10?v.toFixed(2):v.toFixed(1))+'%'};
function fB(b){if(!isFinite(b))return '—';const u=['B','KiB','MiB','GiB','TiB','PiB'];let i=0;while(b>=1024&&i<5){b/=1024;i++}return (i?b.toFixed(2):Math.round(b))+' '+u[i]}
function fP(n){return n>=1e9?(n/1e9).toFixed(2)+' B':n>=1e6?(n/1e6).toFixed(2)+' M':n>=1e3?(n/1e3).toFixed(1)+' k':String(Math.round(n))}
const usd=x=>!isFinite(x)?'—':'$'+(x>=100?Math.round(x).toLocaleString('en-US'):x>=1?x.toFixed(2):x.toFixed(4));
const ms=x=>!isFinite(x)?'—':x>=1000?(x/1000).toFixed(2)+' s':x.toFixed(x<10?2:0)+' ms';
const NS='http://www.w3.org/2000/svg';
function niceTicks(a,b,n){const span=b-a;if(!(span>0))return [a];const raw=span/(n||6),mag=Math.pow(10,Math.floor(Math.log10(raw))),f=raw/mag;
 const st=(f<1.5?1:f<3?2:f<7?5:10)*mag,t=[];for(let v=Math.ceil(a/st-1e-9)*st;v<=b+st*1e-9;v+=st)t.push(Math.abs(v)<st*1e-9?0:v);return t}
function logTicks(a,b){const t=[];for(let e=Math.floor(Math.log10(a));e<=Math.ceil(Math.log10(b));e++)for(const m of [1,2,5]){const v=m*Math.pow(10,e);if(v>=a*0.999&&v<=b*1.001)t.push(v)}
 const dec=t.filter(v=>Math.abs(Math.log10(v)-Math.round(Math.log10(v)))<1e-9);return dec.length>=3?dec:t}
function tl(v){const a=Math.abs(v);if(a===0)return '0';if(a>=1e5||a<1e-3)return v.toExponential(0).replace('e+','e');return String(+v.toPrecision(4))}
function el(tag,attrs,text){const e=document.createElementNS(NS,tag);for(const k in attrs)e.setAttribute(k,attrs[k]);if(text!==undefined)e.textContent=text;return e}
function draw(svg,res,xl,yl){
 while(svg.firstChild)svg.removeChild(svg.firstChild);
 const W=680,H=360,L=res.yticks?92:66,R=30,T=14,B=50;
 const ok=q=>isFinite(q[0])&&isFinite(q[1])&&(!res.xlog||q[0]>0)&&(!res.ylog||q[1]>0);
 const pts=res.curves.flatMap(c=>c.pts.filter(ok));
 const ext=(i)=>pts.length?[Math.min(...pts.map(q=>q[i])),Math.max(...pts.map(q=>q[i]))]:[0,1];
 let xr=res.xr?res.xr.slice():ext(0),yr=res.yr?res.yr.slice():ext(1);
 if(!res.yr){if(res.ylog){yr=[yr[0]/1.6,yr[1]*1.6]}else{const pad=(yr[1]-yr[0])*0.08||Math.abs(yr[1])*0.1||1;yr=[yr[0]>=0&&yr[0]<0.35*yr[1]?0:yr[0]-pad,yr[1]+pad]}}
 if(!(xr[1]>xr[0]))xr=[xr[0]-1,xr[0]+1];if(!(yr[1]>yr[0]))yr=[yr[0]-1,yr[0]+1];
 const lg=Math.log10,pw=W-L-R,ph=H-T-B;
 const X=res.xlog?v=>L+(lg(v)-lg(xr[0]))/(lg(xr[1])-lg(xr[0]))*pw:v=>L+(v-xr[0])/(xr[1]-xr[0])*pw;
 const Y=res.ylog?v=>T+ph-(lg(v)-lg(yr[0]))/(lg(yr[1])-lg(yr[0]))*ph:v=>T+ph-(v-yr[0])/(yr[1]-yr[0])*ph;
 const cid='clip'+Math.random().toString(36).slice(2,8);
 const defs=el('defs',{}),cp=el('clipPath',{id:cid});cp.appendChild(el('rect',{x:L,y:T,width:pw,height:ph}));defs.appendChild(cp);svg.appendChild(defs);
 const xt=res.xlog?logTicks(xr[0],xr[1]):niceTicks(xr[0],xr[1],7);
 const yt=res.yticks?res.yticks.map(t=>t[0]):res.ylog?logTicks(yr[0],yr[1]):niceTicks(yr[0],yr[1],6);
 xt.forEach(v=>{const x=X(v);svg.appendChild(el('line',{x1:x,x2:x,y1:T,y2:T+ph,class:'gr'}));svg.appendChild(el('text',{x:x,y:T+ph+16,'text-anchor':'middle'},tl(v)))});
 yt.forEach((v,i)=>{const y=Y(v);svg.appendChild(el('line',{x1:L,x2:L+pw,y1:y,y2:y,class:'gr'}));
  svg.appendChild(el('text',{x:L-6,y:y+4,'text-anchor':'end'},res.yticks?res.yticks[i][1]:tl(v)))});
 svg.appendChild(el('line',{x1:L,x2:L,y1:T,y2:T+ph,class:'ax'}));svg.appendChild(el('line',{x1:L,x2:L+pw,y1:T+ph,y2:T+ph,class:'ax'}));
 svg.appendChild(el('text',{x:L+pw/2,y:H-8,'text-anchor':'middle'},xl));
 if(!res.yticks)svg.appendChild(el('text',{x:14,y:T+ph/2,'text-anchor':'middle',transform:'rotate(-90 14 '+(T+ph/2)+')'},yl));
 const g=el('g',{'clip-path':'url(#'+cid+')'});svg.appendChild(g);
 res.curves.forEach((c,i)=>{const col='var(--c'+(i%6)+')';const q=c.pts.filter(ok);if(!q.length)return;
  if(c.dot){q.forEach(v=>g.appendChild(el('circle',{cx:X(v[0]),cy:Y(v[1]),r:5.5,fill:col,stroke:'var(--card)','stroke-width':2})));return}
  let d='',pen=false;c.pts.forEach(v=>{if(!ok(v)){pen=false;return}d+=(pen?'L':'M')+X(v[0]).toFixed(2)+' '+Y(v[1]).toFixed(2);pen=true});
  const a={d:d,fill:'none',stroke:col,'stroke-width':c.width||2.2,'stroke-linejoin':'round'};if(c.dash)a['stroke-dasharray']='6 4';if(c.width)a['stroke-linecap']='butt';
  g.appendChild(el('path',a))});
}
"""

PAGE_JS = r"""
(function(){
const SL=__SLIDERS__;
function compute(p){
__COMPUTE__
}
const P={};
function sval(s){const e=document.getElementById(s.id);let v=parseFloat(e.value);if(!isFinite(v))v=s.value;
 return s.map==='p2'?Math.pow(2,v):s.map==='p10'?Math.pow(10,v):v}
function sfmt(v,s){if(s.map)return v>=10?fi(v):fmt(v,3);if(s.step>=1)return fi(v);const d=Math.min(4,Math.max(0,Math.ceil(-Math.log10(s.step)-1e-9)));return v.toFixed(d)}
const svg=document.getElementById('plot'),leg=document.getElementById('legend'),ro=document.getElementById('readouts'),err=document.getElementById('err');
function update(){
 SL.forEach(s=>{P[s.id]=sval(s);document.getElementById(s.id+'_v').textContent=sfmt(P[s.id],s)});
 let res;try{res=compute(Object.assign({},P));err.textContent=''}catch(e){err.textContent='Simulation error: '+e.message;return}
 draw(svg,res,__XL__,__YL__);
 leg.textContent='';res.curves.forEach((c,i)=>{const s=document.createElement('span'),k=document.createElement('i');
  k.style.background='var(--c'+(i%6)+')';if(c.dash)k.style.opacity='0.6';s.appendChild(k);s.appendChild(document.createTextNode(c.name));leg.appendChild(s)});
 ro.textContent='';(res.readouts||[]).forEach(r=>{const tr=document.createElement('tr'),a=document.createElement('td'),b=document.createElement('td');
  a.textContent=r[0];b.textContent=r[1];b.className='v'+(r[2]?' '+r[2]:'');tr.appendChild(a);tr.appendChild(b);ro.appendChild(tr)});
 window.__sandbox={P:Object.assign({},P),res:res};
}
SL.forEach(s=>document.getElementById(s.id).addEventListener('input',update));
document.getElementById('reset').addEventListener('click',()=>{SL.forEach(s=>{document.getElementById(s.id).value=s.value});update()});
update();
})();
"""


def _e(s) -> str:
    return html.escape(str(s), quote=True)


def _js_json(obj) -> str:
    return json.dumps(obj, ensure_ascii=True).replace("</", "<\\/")


def _disp(v: float, mp: str) -> str:
    x = 2 ** v if mp == "p2" else 10 ** v if mp == "p10" else v
    if abs(x) >= 1000:
        return f"{x:,.0f}"
    return f"{x:.6g}"


def _page_shell(title: str, body: str, script: str = "") -> str:
    js = f"<script>\n{JS_LIB}\n{script}\n</script>\n" if script else ""
    return ("<!DOCTYPE html>\n<html lang=\"en\">\n<head>\n<meta charset=\"utf-8\">\n"
            "<meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">\n"
            f"<meta name=\"generator\" content=\"{SERVER_NAME} {VERSION}\">\n"
            f"<title>{_e(title)}</title>\n<style>{CSS}</style>\n</head>\n<body>\n<main>\n"
            f"{body}\n<footer>Built by {SERVER_NAME} {VERSION}. Self-contained page, works offline.</footer>\n"
            f"</main>\n{js}</body>\n</html>\n")


def _module_filename(m: dict) -> str:
    return f"M{m['id']:02d}_{m['slug']}.html"


def _module_page(m: dict, ctx: dict, prev_m, next_m, sliders: list) -> str:
    eqs = "".join(f"<p class=\"eq\">{_e(q)}</p>" for q in m["equations"])
    ctl = "".join(
        f"<label class=\"ctl\" for=\"{s['id']}\"><span>{_e(s['label'])}<b id=\"{s['id']}_v\"></b></span>"
        f"<input type=\"range\" id=\"{s['id']}\" min=\"{s['min']}\" max=\"{s['max']}\" step=\"{s['step']}\" value=\"{s['value']}\"></label>"
        for s in sliders)
    rows = "".join(
        f"<tr><td>{_e(s['label'])}</td><td>{_disp(s['min'], s['map'])} to {_disp(s['max'], s['map'])}"
        f"{' (log scale)' if s['map'] else ''}</td><td>{_disp(s['value'], s['map'])}</td></tr>" for s in sliders)
    nav_prev = f"<a href=\"{_e(_module_filename(prev_m))}\">&larr; M{prev_m['id']:02d} {_e(prev_m['title'])}</a>" if prev_m else "<span></span>"
    nav_next = f"<a href=\"{_e(_module_filename(next_m))}\">M{next_m['id']:02d} {_e(next_m['title'])} &rarr;</a>" if next_m else "<span></span>"
    xl, yl = m["plot"]
    body = f"""
<p class="crumb"><a href="index.html">{_e(ctx['slug'])} · {_e(ctx['rev'])}</a> · {_e(STAGES[m['stage']])}</p>
<h1>M{m['id']:02d}. {_e(m['title'])}</h1>
<p class="meta">Project idea: {_e(ctx['idea'])} · Task: {_e(ctx['task'])} · VRAM budget {ctx['vram_gb']:g} GB</p>
<section class="card"><h2>Intuition</h2><p>{_e(m['intuition'])}</p><p>{_e(m['summary'])}</p></section>
<section class="card"><h2>Equations</h2>{eqs}</section>
<section class="card analogy"><h2>ECE and signal-processing analogy</h2><p>{_e(m['analogy'])}</p></section>
<section class="grid2">
 <div class="card"><h2>Controls</h2>{ctl}<button type="button" id="reset">Reset to defaults</button></div>
 <div class="card"><h2>Live plot</h2>
  <svg class="plot" id="plot" viewBox="0 0 680 360" role="img" aria-label="{_e(yl)} versus {_e(xl)}"></svg>
  <div class="legend" id="legend"></div><p id="err" role="alert"></p>
  <table><tbody id="readouts"></tbody></table></div>
</section>
<section class="card"><h2>Variables, units and ranges</h2>
<table><thead><tr><th>Variable and unit</th><th>Range (boundary conditions)</th><th>Default</th></tr></thead><tbody>{rows}</tbody></table></section>
<section class="card"><h2>Where it is used</h2><p>{_e(m['where'])}</p><h2>When to reach for it</h2><p>{_e(m['when'])}</p>
<h2>Pitfall</h2><p>{_e(m['pitfall'])}</p></section>
<nav class="pn">{nav_prev}{nav_next}</nav>
"""
    script = (PAGE_JS.replace("__SLIDERS__", _js_json(sliders))
              .replace("__COMPUTE__", m["js"].strip())
              .replace("__XL__", _js_json(xl)).replace("__YL__", _js_json(yl)))
    return _page_shell(f"M{m['id']:02d} {m['title']} · {ctx['slug']} {ctx['rev']}", body, script)


def _project_index(ctx: dict, recs: list, note: str) -> str:
    cards = "".join(
        f"<article class=\"card\"><span class=\"score\">{r['score']:g}</span>"
        f"<p class=\"meta\">Stage {_e(r['stage'])} · M{r['id']:02d}</p>"
        f"<h2><a href=\"{_e(r['file'])}\">{_e(r['title'])}</a></h2><p>{_e(r['summary'])}</p>"
        + "".join(f"<span class=\"tag\">{_e(x)}</span>" for x in r["reasons"]) + "</article>"
        for r in recs)
    body = f"""
<p class="crumb"><a href="../index.html">All sandbox builds</a></p>
<h1>{_e(ctx['slug'])} · {_e(ctx['rev'])}</h1>
<p class="meta">Built {_e(ctx['built'])} · VRAM budget {ctx['vram_gb']:g} GB · {len(recs)} modules</p>
<section class="card"><p><b>Idea:</b> {_e(ctx['idea'])}</p><p><b>Task:</b> {_e(ctx['task'])}</p><p>{_e(note)}</p></section>
<h2>Recommended sandboxes, best match first</h2>
<div class="cards">{cards}</div>
"""
    return _page_shell(f"{ctx['slug']} {ctx['rev']} · LLM sandboxes", body)


def _root_index(root: Path) -> str:
    builds = []
    for mf in root.glob("*/manifest.json"):
        try:
            d = json.loads(mf.read_text(encoding="utf-8"))
            d["_dir"] = mf.parent.name
            builds.append(d)
        except (OSError, ValueError):
            continue
    builds.sort(key=lambda d: d.get("built", ""), reverse=True)
    rows = "".join(
        f"<tr><td><a href=\"{_e(d['_dir'])}/index.html\">{_e(d.get('project_slug', d['_dir']))}</a></td>"
        f"<td>{_e(d.get('rev', ''))}</td><td>{_e(d.get('idea', ''))}</td><td>{len(d.get('modules', []))}</td>"
        f"<td>{_e(d.get('built', ''))}</td></tr>" for d in builds) or "<tr><td colspan=\"5\">No builds yet.</td></tr>"
    cat = ""
    for st in sorted(STAGES):
        items = "".join(f"<li>M{m['id']:02d} {_e(m['title'])}</li>" for m in MODULES if m["stage"] == st)
        cat += f"<div class=\"card\"><h2>{_e(STAGES[st])}</h2><ul>{items}</ul></div>"
    body = f"""
<h1>Interactive LLM sandboxes</h1>
<p class="meta">Index of every build made by {SERVER_NAME}. Newest first.</p>
<section class="card"><table><thead><tr><th>Project</th><th>Rev</th><th>Idea</th><th>Modules</th><th>Built</th></tr></thead>
<tbody>{rows}</tbody></table></section>
<h2>Module catalogue</h2><div class="cards">{cat}</div>
"""
    return _page_shell("Interactive LLM sandboxes · index", body)


def _safe_slug(s: str, default: str, allow_upper: bool = False) -> str:
    s = (s or "").strip()
    if not allow_upper:
        s = s.lower()
    s = re.sub(r"[^A-Za-z0-9._-]+", "-", s).strip("-._")
    return s[:60] or default


def build(project_slug: str, idea: str, task: str, rev: str = "RevA",
          max_modules: int = 5, vram_gb: float = 4.0) -> dict:
    """Pure-Python builder used by the build_sandboxes tool."""
    slug = _safe_slug(project_slug, "project")
    rev = _safe_slug(rev, "RevA", allow_upper=True)[:20]
    rec = recommend(idea, task, max_modules, vram_gb)
    vram_gb = rec["vram_gb"]
    root = _output_root()
    out = (root / f"{slug}_{rev}").resolve()
    if root.resolve() not in out.parents:
        raise ValueError("Output folder escapes the sandbox root")
    out.mkdir(parents=True, exist_ok=True)
    built = _dt.datetime.now().astimezone().strftime("%Y-%m-%d %H:%M %Z").strip()
    ctx = {"slug": slug, "rev": rev, "idea": idea or "", "task": task or "", "vram_gb": vram_gb, "built": built}
    mods = [MODULE_BY_ID[r["id"]] for r in rec["recommendations"]]
    pages = []
    for i, m in enumerate(mods):
        sliders = []
        for sid, label, lo, hi, step, val, mp in m["sliders"]:
            if sid == "vram":
                val = _clamp(vram_gb, lo, hi)
            sliders.append({"id": sid, "label": label, "min": lo, "max": hi, "step": step, "value": val, "map": mp})
        page = _module_page(m, ctx, mods[i - 1] if i > 0 else None, mods[i + 1] if i + 1 < len(mods) else None, sliders)
        f = out / _module_filename(m)
        f.write_text(page, encoding="utf-8")
        pages.append(str(f))
    recs = [dict(r, file=_module_filename(MODULE_BY_ID[r["id"]])) for r in rec["recommendations"]]
    (out / "index.html").write_text(_project_index(ctx, recs, rec["hardware_note"]), encoding="utf-8")
    manifest = {"project_slug": slug, "rev": rev, "idea": idea, "task": task, "vram_gb": vram_gb, "built": built,
                "modules": [{"id": r["id"], "title": r["title"], "file": r["file"], "score": r["score"]} for r in recs],
                "generator": f"{SERVER_NAME} {VERSION}"}
    (out / "manifest.json").write_text(json.dumps(manifest, indent=2, ensure_ascii=False), encoding="utf-8")
    root_index = root / "index.html"
    root_index.write_text(_root_index(root), encoding="utf-8")
    return {
        "project_dir": str(out),
        "project_index": str(out / "index.html"),
        "project_index_uri": (out / "index.html").as_uri(),
        "root_index": str(root_index),
        "root_index_uri": root_index.as_uri(),
        "pages": pages,
        "modules": [{"id": r["id"], "title": r["title"], "score": r["score"], "reasons": r["reasons"]} for r in recs],
        "hardware_note": rec["hardware_note"],
    }


def catalogue() -> dict:
    return {"server": SERVER_NAME, "version": VERSION, "count": len(MODULES),
            "stages": {ROMAN[k]: v for k, v in STAGES.items()},
            "modules": [_summary(m) for m in MODULES]}


# ---------------------------------------------------------------------------
# MCP wiring
# ---------------------------------------------------------------------------
def list_modules() -> dict:
    """List all 20 LLM and AI-systems modules (Stages I to V) with a one-line summary and the
    ECE / signal-processing analogy for each."""
    return catalogue()


def recommend_modules(idea: str, task: str, max_modules: int = 6, vram_gb: float = 4.0) -> dict:
    """Rank the modules that fit a project idea and task.

    idea: what you want to build, for example "4GB VRAM local RAG".
    task: the specific problem, for example "hybrid search and INT4 quantization".
    max_modules: how many modules to return, 1 to 20.
    vram_gb: GPU memory budget in GB; small budgets push quantization and the inference roofline up.
    Returns ranked modules with score, reasons and a hardware note."""
    return recommend(idea, task, max_modules, vram_gb)


def build_sandboxes(project_slug: str, idea: str, task: str, rev: str = "RevA",
                    max_modules: int = 5, vram_gb: float = 4.0) -> dict:
    """Build self-contained interactive HTML sandboxes for the best-matching modules.

    Writes one page per module (range sliders, a live SVG plot, equations, ECE analogy),
    a project index at <output>/<project_slug>_<rev>/index.html and refreshes the index of
    all builds at <output>/index.html, where <output> is 08_Interactive_Sandboxes.
    vram_gb also seeds the VRAM sliders. Returns the file paths and file:// links."""
    return build(project_slug, idea, task, rev, max_modules, vram_gb)


def create_server():
    try:
        from mcp.server.mcpserver import MCPServer as _Server  # mcp >= 2
    except ImportError:
        from mcp.server.fastmcp import FastMCP as _Server  # mcp 1.x
    server = _Server(SERVER_NAME, instructions=(
        "Recommends and builds interactive HTML sandboxes for 20 LLM and AI-systems modules. "
        "Call recommend_modules first to see what fits, then build_sandboxes to write the pages."))
    for fn in (list_modules, recommend_modules, build_sandboxes):
        server.tool()(fn)
    return server


def _cli(argv: list) -> int:
    out = sys.stdout
    if argv[0] == "--list":
        json.dump(catalogue(), out, indent=2, ensure_ascii=False)
    elif argv[0] == "--recommend":
        a = argv[1:] + [""] * 2
        json.dump(recommend(a[0], a[1], int(a[2]) if len(a) > 2 and a[2] else 6,
                            float(a[3]) if len(a) > 3 and a[3] else 4.0), out, indent=2, ensure_ascii=False)
    elif argv[0] == "--build":
        a = argv[1:] + [""] * 3
        json.dump(build(a[0] or "demo", a[1], a[2], a[3] if len(a) > 3 and a[3] else "RevA"), out, indent=2, ensure_ascii=False)
    else:
        print(__doc__)
        return 2
    out.write("\n")
    return 0


if __name__ == "__main__":
    if len(sys.argv) > 1:
        try:
            sys.stdout.reconfigure(encoding="utf-8")
        except (AttributeError, ValueError):
            pass
        sys.exit(_cli(sys.argv[1:]))
    create_server().run()
