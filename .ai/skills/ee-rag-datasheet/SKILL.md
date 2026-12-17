---
name: ee-rag-datasheet
description: Build and query hybrid RAG pipelines (PyMuPDF + BM25 + vector/pgvector + reranking) over IC datasheets and IEEE standards in 01_Datasheets_and_References/.
---
# EE Datasheet & IEEE RAG Standard

1. **Source Scope**: Index PDFs from `01_Datasheets_and_References/` (`ICs_and_Controllers/`, `Passives_and_Magnetics/`, `App_Notes_and_Standards/`).
2. **Table-Aware Parsing**: Use `PyMuPDF` (`fitz`) to preserve pinout tables, absolute maximum ratings, and electrical characteristics.
3. **Hybrid Retrieval**: Combine exact-match BM25 (for part numbers like `BQ76952`, `UCC28780`, `IEEE 519`) with dense embeddings + Reciprocal Rank Fusion (RRF).
4. **Grounding**: Always cite `[Filename, Page X]` and refuse to guess missing datasheet limits.
5. **Implementation Location**: `09_AI_Agents_and_Automation/03_Datasheet_and_IEEE_RAG/`.
