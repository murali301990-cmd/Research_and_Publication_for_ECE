#!/usr/bin/env python3
"""Build separate MATLAB Simulink/Simscape books & individual module PDFs for:
  1. System-only modules (top-level system_root.xml, no internal subsystems)
  2. Subsystem modules (models containing internal system_*.xml subsystems)

Outputs (non-overlapping with chapter folders):
  book/simscape_circuit_book/system_modules_book/
      system_modules_book.md
      system_modules_book.html
      system_modules_book.pdf
      pdfs/<model_name>.pdf   (one PDF per module)

  book/simscape_circuit_book/subsystem_modules_book/
      subsystem_modules_book.md
      subsystem_modules_book.html
      subsystem_modules_book.pdf
      pdfs/<model_name>.pdf   (one PDF per module)
"""
from __future__ import annotations

import concurrent.futures
import html
import tempfile
from pathlib import Path

import generate_simscape_book as gsb

HERE = Path(__file__).resolve().parent


def html_to_pdf_isolated(browser: str, html_path: Path, pdf_path: Path, timeout: int = 120) -> bool:
    import subprocess
    with tempfile.TemporaryDirectory() as udir:
        cmd = [
            browser,
            "--headless",
            "--disable-gpu",
            "--no-sandbox",
            f"--user-data-dir={udir}",
            f"--print-to-pdf={pdf_path.resolve()}",
            "--no-pdf-header-footer",
            html_path.resolve().as_uri(),
        ]
        try:
            res = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
            return res.returncode == 0 and pdf_path.exists()
        except subprocess.TimeoutExpired:
            return False


def render_single_model_html(m: gsb.ModelSpec, ch_title: str) -> str:
    """Render a standalone, print-ready HTML for a single Simulink/Simscape model."""
    return gsb.render_chapter_html(
        m.chapter,
        f"{ch_title} — {m.stem}",
        [m],
        embed_images=True,
    )


def render_group_book(
    out_dir: Path,
    book_slug: str,
    book_title: str,
    models: list[gsb.ModelSpec],
    browser: str | None,
    workers: int = 8,
) -> tuple[int, int]:
    pdfs_dir = out_dir / "pdfs"
    pdfs_dir.mkdir(parents=True, exist_ok=True)

    # 1. Markdown book
    md_parts = [
        f"# {book_title}",
        "",
        f"Total Simulink/Simscape modules: **{len(models)}**",
        "",
        "## Table of Contents",
        "",
    ]
    for m in models:
        md_parts.append(
            f"- [Ch{m.chapter} Q{m.chapter}.{m.question} — `{m.stem}`](pdfs/{m.stem}.pdf): {m.title}"
        )
    md_parts.extend(["", "---", ""])
    for m in models:
        md_parts.append(gsb.render_model_markdown(m, rel_prefix="../../../"))
        md_parts.extend(["---", ""])

    (out_dir / f"{book_slug}.md").write_text("\n".join(md_parts), encoding="utf-8")

    # 2. Combined HTML book (use relative waveform paths for fast rendering of 400+ models)
    # HTML + combined PDF are final material: flat in 08/HTML and 08/PDF
    html_path = gsb.HTML_DIR / f"{book_slug}.html"
    html_path.write_text(
        gsb.render_chapter_html(0, book_title, models, embed_images=False),
        encoding="utf-8",
    )

    # 3. Individual per-module PDFs in parallel (isolated user-data-dir per worker) + Combined PDF
    pdf_count = 0
    if browser:
        with tempfile.TemporaryDirectory() as tmpdir:
            tmp_path = Path(tmpdir)

            def build_one(m: gsb.ModelSpec) -> bool:
                _, ch_title, _ = gsb.CHAPTER_META.get(
                    m.chapter, (f"ch{m.chapter:02d}", f"Chapter {m.chapter}", "")
                )
                m_html = tmp_path / f"{m.stem}.html"
                m_pdf = pdfs_dir / f"{m.stem}.pdf"
                if m_pdf.exists() and m_pdf.stat().st_size > 0:
                    return True
                m_html.write_text(render_single_model_html(m, ch_title), encoding="utf-8")
                return html_to_pdf_isolated(browser, m_html, m_pdf, timeout=90)

            with concurrent.futures.ThreadPoolExecutor(max_workers=6) as ex:
                results = list(ex.map(build_one, models))
                pdf_count = sum(1 for r in results if r)

        html_to_pdf_isolated(browser, html_path, gsb.PDF_DIR / f"{book_slug}.pdf", timeout=300)

    return len(models), pdf_count


def main() -> int:
    slx_files = sorted(gsb.MODELS_DIR.glob("q*.slx"))
    all_models: list[gsb.ModelSpec] = []

    # Cache metadata per chapter
    meta_cache: dict[int, tuple[dict, dict, dict, str]] = {}
    for f in slx_files:
        ch, qnum, _ = gsb.parse_model_filename(f.name)
        if ch == 0:
            continue
        if ch not in meta_cache:
            _, _, ml_file = gsb.CHAPTER_META.get(
                ch, (f"ch{ch:02d}", f"Chapter {ch}", f"make_waveforms_ch{ch:02d}.m")
            )
            tmeta = gsb.load_topic_metadata(ch)
            mtitles, mdetails = gsb.load_matlab_metadata(ml_file)
            meta_cache[ch] = (tmeta, mtitles, mdetails, ml_file)
        tmeta, mtitles, mdetails, ml_file = meta_cache[ch]
        all_models.append(gsb.parse_slx(f, tmeta, mtitles, mdetails, ml_file))

    all_models.sort(key=lambda m: (m.chapter, m.question, m.stem))

    system_models = [m for m in all_models if not m.subsystems]
    subsystem_models = [m for m in all_models if m.subsystems]

    browser = gsb.find_browser()
    print(f"Found {len(system_models)} system-only modules, {len(subsystem_models)} subsystem modules.")

    sys_dir = HERE / "system_modules_book"
    sub_dir = HERE / "subsystem_modules_book"

    s_total, s_pdfs = render_group_book(
        sys_dir,
        "system_modules_book",
        "MATLAB Simulink / Simscape — System Modules Book (Top-Level Circuits)",
        system_models,
        browser,
    )
    print(f"System Modules Book: {s_total} models, {s_pdfs} individual PDFs")

    sub_total, sub_pdfs = render_group_book(
        sub_dir,
        "subsystem_modules_book",
        "MATLAB Simulink / Simscape — Subsystem Modules Book (Hierarchical Circuits)",
        subsystem_models,
        browser,
    )
    print(f"Subsystem Modules Book: {sub_total} models, {sub_pdfs} individual PDFs")

    # Append links to README.md if not already present
    readme_path = HERE / "README.md"
    if readme_path.exists():
        txt = readme_path.read_text(encoding="utf-8")
        marker = "## Separate System & Subsystem Books (All Modules in PDF)"
        if marker not in txt:
            extra = [
                "",
                marker,
                "",
                "| Book | Scope | Modules | Individual PDFs | Combined Book |",
                "|---|---|---:|---:|---|",
                f"| **System Modules Book** | Top-level `system_root` modules only | {s_total} | {s_pdfs} (`system_modules_book/pdfs/`) | [MD](system_modules_book/system_modules_book.md) / [HTML]({gsb.TO_HTML}system_modules_book.html) / [PDF]({gsb.TO_PDF}system_modules_book.pdf) |",
                f"| **Subsystem Modules Book** | Modules with internal `system_*` subsystems | {sub_total} | {sub_pdfs} (`subsystem_modules_book/pdfs/`) | [MD](subsystem_modules_book/subsystem_modules_book.md) / [HTML]({gsb.TO_HTML}subsystem_modules_book.html) / [PDF]({gsb.TO_PDF}subsystem_modules_book.pdf) |",
            ]
            readme_path.write_text(txt + "\n".join(extra) + "\n", encoding="utf-8")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
