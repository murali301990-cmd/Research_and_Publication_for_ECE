"""Build this project's flash cards with the Mathematic World card maker.

Usage: python make_flashcards.py [deck.json ...]   (default: every deck in this folder)
Writes 08_Study_and_Important_Notes/PDF/<slug>_Flashcards_RevA.pdf and
08_Study_and_Important_Notes/HTML/<slug>_Flashcards_Animated_RevA.html
"""
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
NOTES = HERE.parents[1]                                   # 08_Study_and_Important_Notes
sys.path.insert(0, str(HERE.parents[3] / "Mathematic_World" / "02_Simulations_and_Calculations" / "Python"))
sys.dont_write_bytecode = True
import Mathematic_World_Flashcard_Maker_RevA as maker      # noqa: E402

LABEL = "Power Supply Sub-Circuits"                        # the maker prints its own project name


def main(argv):
    for f in [Path(a) for a in argv] or sorted(HERE.glob("*.json")):
        deck = json.loads(f.read_text(encoding="utf-8"))
        name = deck["slug"] + "_Flashcards"
        pdf = NOTES / "PDF" / f"{name}_RevA.pdf"
        maker.to_pdf(maker.build_pdf_html(deck).replace("Mathematic World", LABEL), pdf)
        page = NOTES / "HTML" / f"{name}_Animated_RevA.html"
        page.parent.mkdir(parents=True, exist_ok=True)
        page.write_text(maker.build_anim_html(deck).replace("Mathematic World", LABEL), encoding="utf-8")
        print(f"{len(deck['cards'])} cards -> {pdf.name} and {page.name}")


if __name__ == "__main__":
    main(sys.argv[1:])
