"""Compose the shared vector information page into the rebuilt Foundation 30 editions."""
from pathlib import Path
import os
import subprocess

import fitz
import pikepdf

TITLE = "开源信息与交流"
REPO = "https://github.com/ai-npee/zhangyu30-26"
JOIN = "https://qm.qq.com/q/saxNRxmHaC"
GROUP = "496182293"

# A back cover is a real terminal book page, pointing to the unique "封底" bookmark.
BACK_COVERS = {
    "book": {"calculus", "linear", "probability", "core-calculation"},
    "workbook": {"calculus", "linear", "core-calculation"},
}


def compile_information(project: Path, work: Path) -> Path:
    """Build the official editable V4 page from local TeX and vectors, without network."""
    work.mkdir(parents=True, exist_ok=False)
    template = project / "shared" / "project-information"
    env = os.environ.copy()
    env.pop("TEXINPUTS", None)
    args = [
        "xelatex", "-no-shell-escape", "-interaction=nonstopmode", "-halt-on-error",
        "-file-line-error", f"-output-directory={work}", "book-info.tex",
    ]
    for pass_no in (1, 2):
        logpath = work / f"pass-{pass_no}.txt"
        with logpath.open("wb") as log:
            ran = subprocess.run(args, cwd=template, env=env, stdout=log, stderr=subprocess.STDOUT)
        if ran.returncode:
            raise RuntimeError(f"Project information page failed to build: {logpath}")
    made = work / "book-info.pdf"
    with fitz.open(made) as pdf:
        if len(pdf) != 1:
            raise RuntimeError("The project information source must make exactly one page.")
        page = pdf[0]
        text = page.get_text()
        if not all(word in text for word in (TITLE, REPO, JOIN, GROUP)):
            raise RuntimeError("Missing selectable contents on the project information page.")
        if page.get_images(full=True):
            raise RuntimeError("The information page must not use raster images.")
    with pikepdf.open(made) as pdf:
        uris = []
        for a in pdf.pages[0].get("/Annots", []):
            action = a.get("/A", {})
            if str(a.get("/Subtype")) != "/Link" or str(action.get("/S")) != "/URI":
                raise RuntimeError("Unexpected information-page annotation.")
            uris.append(str(action["/URI"]))
        if sorted(uris) != sorted([REPO, JOIN, JOIN]):
            raise RuntimeError(f"Expected precisely three clickable regions, got {uris!r}")
    return made


def _page_label_rules(node):
    if "/Nums" in node:
        if "/Kids" in node or len(node["/Nums"]) % 2:
            raise RuntimeError("Invalid PDF page-label number tree.")
        flat = list(node["/Nums"])
        for i in range(0, len(flat), 2):
            yield int(flat[i]), flat[i + 1]
    else:
        for child in node.get("/Kids", []):
            yield from _page_label_rules(child)


def _preserve_page_labels(pdf, insert_at, original_count):
    rules = sorted(_page_label_rules(pdf.Root.get("/PageLabels", {})), key=lambda item: item[0])
    if not rules or rules[0][0] != 0:
        rules.insert(0, (0, pikepdf.Dictionary(S=pikepdf.Name("/D"), St=1)))
    if len(rules) != len({n for n, _ in rules}) or any(n < 0 or n >= original_count for n, _ in rules):
        raise RuntimeError("Unexpected original PDF page-label rule.")
    shifted = {n + int(n >= insert_at): d for n, d in rules}
    shifted[insert_at] = pikepdf.Dictionary(P=pikepdf.String(TITLE))
    if insert_at < original_count and insert_at + 1 not in shifted:
        # Preserve the old label even if the inserted page interrupts a numbered range.
        start, description = next((a, b) for a, b in reversed(rules) if a <= insert_at)
        resume = pikepdf.Dictionary({str(k): v for k, v in description.items()})
        if "/S" in resume:
            resume["/St"] = int(resume.get("/St", 1)) + insert_at - start
        shifted[insert_at + 1] = resume
    flat = [item for n, d in sorted(shifted.items()) for item in (n, d)]
    pdf.Root["/PageLabels"] = pikepdf.Dictionary(Nums=pikepdf.Array(flat))


def insert_information(source: Path, information: Path, dest: Path, *, mode: str, book: str) -> int:
    """Insert before original front matter; preserve every original page object and outline target."""
    if dest.exists() or dest.resolve() in {source.resolve(), information.resolve()}:
        raise RuntimeError("The information-page merge never overwrites a PDF.")
    with fitz.open(source) as before, fitz.open(information) as leaf:
        n = len(before)
        outline = before.get_toc()
        front = [row[2] for row in outline if row[1].strip() == "封面"]
        if n < 2 or front != [1]:
            raise RuntimeError(f"Expected the unique front cover on physical page 1: {book}/{mode}, {front!r}")
        dedication = [row[2] for row in outline if row[1].strip() in ("献词", "献辞")]
        has_dedication = mode == "book" or book not in ("linear", "probability")
        if dedication != ([2] if has_dedication else []):
            raise RuntimeError(f"Unexpected original dedication in {book}/{mode}: {dedication!r}")
        cover = [row[2] for row in outline if row[1].strip() == "封底"]
        scheduled = [n] if book in BACK_COVERS[mode] else []
        if cover != scheduled:
            raise RuntimeError(f"Unexpected terminal cover in {book}/{mode}: {cover!r}")
        if len(leaf) != 1 or any(abs(a - b) > .03 for a, b in zip(leaf[0].rect, before[0].rect)):
            raise RuntimeError("The information page is not the correct paper size.")
        at = 1  # immediately after the original front cover, before any dedication or contents
    with pikepdf.open(source) as document, pikepdf.open(information) as leaf:
        if document.Root.get("/AcroForm") or document.Root.get("/Perms"):
            raise RuntimeError("Unexpected signed or interactive form booklet.")
        if any(str(d.get("/P", "")) == TITLE
               for _, d in _page_label_rules(document.Root.get("/PageLabels", {}))):
            raise RuntimeError("The source already has its project information page.")
        document.pages.insert(at, leaf.pages[0])
        _preserve_page_labels(document, at, n)
        document.save(dest, fix_metadata_version=False)
    return at + 1
