"""Hybrid Datasheet & IEEE Standard RAG pipeline for 01_Datasheets_and_References/."""

from pathlib import Path
from typing import List, Dict
import fitz  # PyMuPDF
from rank_bm25 import BM25Okapi


DATASHEET_ROOT = Path(__file__).resolve().parents[2] / "01_Datasheets_and_References"


def extract_pdf_chunks(pdf_path: Path, chunk_chars: int = 1200, overlap: int = 150) -> List[Dict]:
    """Extract page-grounded text chunks from a datasheet or IEEE standard PDF."""
    doc = fitz.open(pdf_path)
    chunks: List[Dict] = []
    for page_idx, page in enumerate(doc, start=1):
        text = page.get_text("text").strip()
        if not text:
            continue
        start = 0
        while start < len(text):
            end = start + chunk_chars
            chunks.append({
                "source": pdf_path.name,
                "subfolder": pdf_path.parent.name,
                "page": page_idx,
                "text": text[start:end],
            })
            start += max(1, chunk_chars - overlap)
    return chunks


def build_bm25_index(root: Path = DATASHEET_ROOT):
    """Build a BM25 keyword index across all PDFs in 01_Datasheets_and_References/."""
    all_chunks: List[Dict] = []
    for pdf in root.rglob("*.pdf"):
        all_chunks.extend(extract_pdf_chunks(pdf))
    tokenized = [c["text"].lower().split() for c in all_chunks]
    bm25 = BM25Okapi(tokenized) if tokenized else None
    return bm25, all_chunks


def query_datasheets(query: str, top_k: int = 5) -> List[Dict]:
    """Search datasheets and return grounded excerpts with [source, page]."""
    bm25, chunks = build_bm25_index()
    if not bm25 or not chunks:
        return []
    scores = bm25.get_scores(query.lower().split())
    ranked = sorted(zip(scores, chunks), key=lambda x: x[0], reverse=True)
    return [
        {
            "citation": f"[{c['source']}, p.{c['page']}]",
            "subfolder": c["subfolder"],
            "score": round(float(score), 4),
            "excerpt": c["text"][:400],
        }
        for score, c in ranked[:top_k]
        if score > 0
    ]


if __name__ == "__main__":
    results = query_datasheets("BQ76952 I2C CRC", top_k=3)
    for item in results:
        print(item["citation"], item["score"], "->", item["excerpt"][:120].replace("\n", " "))
