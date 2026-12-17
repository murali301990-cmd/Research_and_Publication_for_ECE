# add_ai_ee_curriculum.ps1
# Run inside Research_and_Publication_for_ECE/

$ErrorActionPreference = "Stop"

# 1. Create 09_AI_Agents_and_Automation Subfolders
$aiDirs = @(
    "09_AI_Agents_and_Automation\01_Python_Backend_FastAPI",
    "09_AI_Agents_and_Automation\02_LLM_Foundations_and_APIs",
    "09_AI_Agents_and_Automation\03_Datasheet_and_IEEE_RAG",
    "09_AI_Agents_and_Automation\04_EE_Design_Agents_LangGraph",
    "09_AI_Agents_and_Automation\05_EE_MCP_Servers",
    "09_AI_Agents_and_Automation\06_Evals_and_Guardrails",
    "09_AI_Agents_and_Automation\07_Finetuning_and_Local_Serving"
)

foreach ($d in $aiDirs) {
    New-Item -ItemType Directory -Force -Path $d | Out-Null
}

# 2. Generate the Complete 10-Chapter AI-for-EE Design TOC in 00_Project_Management
$toc = @'
# AI Engineering & Agentic Architecture for Electrical Engineering Design

## Chapter 01: Python & Backend for EE Automation (`09_AI_Agents_and_Automation/01_Python_Backend_FastAPI/`)
- [ ] 1.1 Python, `uv` & Virtual Envs for Simulink/SPICE Scripting
- [ ] 1.2 `async / await` & SSE Streaming for Live Oscilloscope Telemetry
- [ ] 1.3 `Pydantic` Schemas for BOM, Netlist & Component Validation
- [ ] 1.4 SQL, PostgreSQL, REST APIs & `FastAPI` Engineering Services
- [ ] 1.5 Git & GitHub, Docker, Linux Terminal, Row-Level Security, Quotas & Idempotency Keys

## Chapter 02: How LLMs Work in Technical Domains (`09_AI_Agents_and_Automation/02_LLM_Foundations_and_APIs/`)
- [ ] 2.1 Next-Token Prediction, Tokenization & Non-English/Math Token Cost
- [ ] 2.2 Embeddings, Cosine Similarity & Bi- vs Cross-Encoders for Datasheet Search
- [ ] 2.3 Self-Attention, Transformer, KV Cache & Mixture of Experts (MoE)
- [ ] 2.4 Temperature, Top-p & Top-k for Deterministic Engineering Calculations
- [ ] 2.5 SFT, RLHF & DPO, Hallucination Mitigation & Precision/Recall

## Chapter 03: LLM APIs & Context Engineering (`09_AI_Agents_and_Automation/02_LLM_Foundations_and_APIs/`)
- [ ] 3.1 OpenAI SDK, Claude SDK, Streaming Responses & Structured Output
- [ ] 3.2 Tool Calling (SPICE/MATLAB Execution), Retries & Backoff
- [ ] 3.3 Prompt Caching for Large IC Datasheets & Token Cost Maths
- [ ] 3.4 LiteLLM Fallbacks & Ollama Local Models for Offline Lab Work
- [ ] 3.5 Prompts & Few-Shot, Context Engineering, Token Budgeting, Lost in the Middle & Memory

## Chapter 04: Datasheet & IEEE Standard RAG (`09_AI_Agents_and_Automation/03_Datasheet_and_IEEE_RAG/`)
- [ ] 4.1 PDF Parsing (`PyMuPDF`), OCR for Scanned Schematics & Table-Aware Chunking
- [ ] 4.2 Contextual Retrieval, Embedding Models & `pgvector` + HNSW Indexing
- [ ] 4.3 Index Freshness, BM25 Keyword Search (Exact Part Numbers) & Hybrid Search + RRF
- [ ] 4.4 Cross-Encoder Reranking, Per-User Access Filters & Multilingual Search
- [ ] 4.5 Query Rewriting & HyDE, Grounding & Refusal, `LangChain` & `LlamaIndex`

## Chapter 05: Single AI Agents for Circuit & PCB Design (`09_AI_Agents_and_Automation/04_EE_Design_Agents_LangGraph/`)
- [ ] 5.1 Agent vs Workflow & The Agent Loop for Iterative Component Sizing
- [ ] 5.2 Tool Design, Dynamic Tool Loading & Parallel Tool Calls
- [ ] 5.3 Step & Cost Limits, Agent Failure Modes & Compounding Errors
- [ ] 5.4 Reliability Controls, Step Logging & Checkpoint/Resume
- [ ] 5.5 Human-in-the-Loop (Schematic/PCB Sign-Off), Splitting Agents, `LangGraph` & Postgres Checkpointer

## Chapter 06: Agentic & Multi-Agent Hardware Workflows (`09_AI_Agents_and_Automation/04_EE_Design_Agents_LangGraph/`)
- [ ] 6.1 Autonomy Levels & Per-Action Approval for Manufacturing Outputs (`04_Manufacturing_Outputs/`)
- [ ] 6.2 Gate, Router, Vote & Plans as Data (`TOC` Execution)
- [ ] 6.3 DAG Execution, Replanning, Reflection & Evaluator-Optimizer Loops
- [ ] 6.4 Long-Running Agents, Progress Files & Memory
- [ ] 6.5 Manager vs Handoff, Merging Parallel Work, Guards Across Handoffs, Concurrency Safety & `pass^k` Reliability

## Chapter 07: Model Context Protocol (MCP) for EDA Tools (`09_AI_Agents_and_Automation/05_EE_MCP_Servers/`)
- [ ] 7.1 Why MCP (`N x M`), Host, Client & Server Architecture
- [ ] 7.2 MCP Tools, Resources (Datasheets/Netlists) & Prompts
- [ ] 7.3 `stdio` Transport (Local KiCad/LTspice) & Streamable HTTP
- [ ] 7.4 OAuth & Token Checks, Building a Custom EE MCP Server & MCP Client in an Agent
- [ ] 7.5 Tenant Scoping, Intent-Shaped Tools, Remote MCP Servers, Versioning & Tool Poisoning Defense

## Chapter 08: Evals & Observability (`09_AI_Agents_and_Automation/06_Evals_and_Guardrails/`)
- [ ] 8.1 Golden Datasets (Verified Power Electronics & BMS Calculations)
- [ ] 8.2 Deterministic Scoring (Unit/Equation Checks), LLM-as-Judge & Judge Bias/Calibration
- [ ] 8.3 Human Annotation, Significance Tests, Faithfulness & Recall & Evals in CI
- [ ] 8.4 OpenTelemetry Traces, Arize Phoenix, Ragas, DeepEval, Promptfoo & Experiment Tracking

## Chapter 09: Security & Hardware Guardrails (`09_AI_Agents_and_Automation/06_Evals_and_Guardrails/`)
- [ ] 9.1 OWASP LLM Top 10, Prompt Injection & Indirect Injection via External Datasheets
- [ ] 9.2 Lethal Trifecta, Tool Composition Risk & Excessive Agency
- [ ] 9.3 Least Privilege, Sandboxing & Egress & Human Approval Gates
- [ ] 9.4 Dual-LLM Pattern, PII in Traces, Presidio, Red Teaming, Attack Success Rate & EU AI Act

## Chapter 10: Fine-Tuning, Serving & Local GPU Optimization (`09_AI_Agents_and_Automation/07_Finetuning_and_Local_Serving/`)
- [ ] 10.1 When to Fine-Tune vs RAG/Prompt Baselines for EE Design
- [ ] 10.2 LoRA & QLoRA, PEFT, TRL & DPO/GRPO Alignment
- [ ] 10.3 Prefill vs Decode, Quantization (4-bit for 4GB VRAM GPUs) & KV Cache Paging
- [ ] 10.4 vLLM Serving, p95 Load Testing, Self-Host vs API, Semantic Cache Trap, Azure AI Foundry & Search
'@

New-Item -ItemType Directory -Force -Path "00_Project_Management" | Out-Null
Set-Content -Path "00_Project_Management\AI_for_EE_Design_Curriculum_TOC.md" -Value $toc -Encoding UTF8

# 3. Append Folder 09 to AGENTS.md if present
if (Test-Path "AGENTS.md") {
    $line = '- `09_AI_Agents_and_Automation/` — Python FastAPI backends, Datasheet RAG, LangGraph agents, EE MCP servers, Evals, and local quantized LLMs.'
    if (-not (Select-String -Path "AGENTS.md" -SimpleMatch "09_AI_Agents_and_Automation" -Quiet)) {
        Add-Content -Path "AGENTS.md" -Value "`n$line" -Encoding UTF8
    }
}

Write-Host "Added 09_AI_Agents_and_Automation and 10-Chapter AI-for-EE TOC successfully!" -ForegroundColor Green
