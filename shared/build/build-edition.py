"""Native Windows build for the editable Foundation30 source volumes."""
from argparse import ArgumentParser
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime
from pathlib import Path
import hashlib
import json
import os
import re
import shutil
import subprocess

try:
    import fitz
    import pikepdf
    from pdf_packets import assemble
    from project_information import compile_information, insert_information
except ImportError as error:
    raise SystemExit(f"Python dependency missing: {error}. Install shared/build/requirements.txt.")

PROJECT = Path(__file__).resolve().parents[2]
BOOKS = {
    "calculus": ("张宇基础30讲 高等数学分册.pdf", 8, 1, 748),
    "linear": ("张宇基础30讲 线性代数分册.pdf", 6, 1, 234),
    "probability": ("张宇基础30讲 概率论分册.pdf", 7, 1, 177),
    "zero-foundation": ("张宇基础30讲 零基础通关讲义分册.pdf", 3, 1, 50),
    "core-calculation": ("张宇基础30讲 核心计算通关讲义分册.pdf", 3, 1, 83),
}
WORKBOOKS = {
    "calculus": ("高等数学", 964),
    "linear": ("线性代数", 184),
    "probability": ("概率论", 174),
    "zero-foundation": ("零基础通关讲义", 79),
    "core-calculation": ("核心计算通关讲义", 288),
}
CALCULUS_CUTS = ((146, 2), (233, 6), (310, 9), (419, 14), (588, 18), (605, 18))
ENGINE_OPTIONS = (
    "-no-shell-escape", "-interaction=nonstopmode", "-halt-on-error", "-file-line-error", "-recorder",
)
BAD_LOG = re.compile(
    r"(?mi)^(?:Missing character:|Overfull|(?:LaTeX|Package .+?) Warning:.*(?:undefined|multiply defined)|"
    r"LaTeX Font Warning:.*undefined|There were undefined references)"
)

def require(ok, what):
    if not ok:
        raise RuntimeError(what)

def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()

def tex(src, entry, work, run, peers=None, job=None, workbook=False):
    env = os.environ.copy()
    env.pop("TEXINPUTS_xelatex", None)
    env.pop("TEXINPUTS.xelatex", None)
    search = (
        [".", "styles", "native", "style-profile", "../styles", "..", "../../shared/latex", "../../shared/cover"]
        if workbook else [".", "styles", "assembly", "../shared/latex", "../shared/cover"]
    )
    if peers is not None:
        search.append(peers.as_posix())
    env["TEXINPUTS"] = ";".join(search) + ";"
    log = work / f"pass-{run}-{job or entry.stem}.txt"
    with log.open("wb") as output:
        opt = [f"-jobname={job}"] if job else []
        code = subprocess.run(
            ["xelatex", *ENGINE_OPTIONS, *opt, f"-output-directory={work}", str(entry)],
            cwd=src, env=env, stdout=output, stderr=subprocess.STDOUT,
        ).returncode
    if code:
        tail = log.read_text("utf8", errors="replace")[-6000:]
        raise RuntimeError(f"XeLaTeX failed: {log}\n{tail}")

def check_tex_log(p, book):
    text = p.read_text("utf8", errors="replace")
    # Match only the two same-face medium fallbacks already present in the
    # respective certified volumes. Do not change source fonts to silence them.
    expected_face = {"linear": "FangSong(0)", "probability": "SimSun(1)"}.get(book)
    defaults = "LaTeX Font Warning: Some font shapes were not available, defaults substituted."
    if expected_face:
        f = re.escape(expected_face)
        legacy = re.compile(
            r"(?m)^LaTeX Font Warning: Font shape " +
            rf"`TU/{f}/b/n' undefined\n\(Font\)[ \t]+using `TU/{f}/m/n' instead on input line \d+\.$"
        )
        text,matches=legacy.subn("",text)
        require(matches<=1, f"Unexpected repeated font fallback in {p}.")
        if matches:
            print(f"{book}: unchanged certified {expected_face} bold -> medium fallback",flush=True)
            text=text.replace(defaults,"",1)
    found = [m.group(0) for m in BAD_LOG.finditer(text)]
    require(not found and defaults not in text, f"Unexpected final XeLaTeX warnings in {p}: {found[:8]}")

def guard(counter, value):
    return (r"\ifnum\value{" + counter + "}=" + str(value) +
            r"\relax\else\PackageError{PacketBuilder}{Unexpected real " + counter + r"}{}\fi" + "\n")

def split_driver(book, src, work):
    original = (src / "main.tex").read_text("utf-8-sig")
    begin = r"\begin{document}"
    require(original.count(begin) == 1, f"{book}/main.tex must have one {begin}")
    pre, body = original.split(begin, 1)
    bodies = []
    if book == "calculus":
        for f, chapter in CALCULUS_CUTS:
            key = r"\input{pages/pages-" + f"{f:03d}" + "}"
            require(body.count(key) == 1, f"No unique calculus cut at original {f}")
            a, b = body.split(key, 1)
            v = [x.strip() for x in a.strip().splitlines()
                 if x.strip() and not x.lstrip().startswith(("%", r"\ifnum\value{"))]
            require(bool(v) and v[-1] in (r"\BookHTurn", r"\BookProofTurn"), (f, v[-1:]))
            mark = {588: r"\BookBBAppendix{1}{", 605: r"\BookBDStartOptional"}.get(f, r"\BookJLecture")
            require(mark in (src / "pages" / f"pages-{f:03d}.tex").read_text("utf8"), (f, mark))
            bodies.append(a + guard("page", f) + guard("booklecture", chapter) + "\\endgroup\n\\end{document}")
            state = r"\BookHPace{23.7}" + "\n" if f == 146 else ""
            body = (
                "\n" + r"\ZYBOneBodytrue\setcounter{page}{" + str(f) +
                r"}\setcounter{booklecture}{" + str(chapter) +
                "}\n" + r"\BookEditionBodyNumbers" + "\n" + r"\begingroup" + "\n" + state + key + b
            )
        bodies.append(body)
    else:
        key = r"\bookinput{pages/pages-161}"
        require(body.count(key) == 1, "No unique probability elective boundary")
        a, b = body.split(key, 1)
        require(a.rstrip().endswith(r"\bookinput{pages/pages-160}\clearpage"), "Probability p160 boundary changed")
        bodies = [
            a + guard("page", 161) + guard("booklecture", 6) + r"\end{document}",
            "\n" + r"\pagenumbering{arabic}\ZYBOneBodytrue\setcounter{page}{161}\setcounter{booklecture}{6}" + "\n" + key + b,
        ]
    parts = []
    for i, content in enumerate(bodies):
        imports = []
        for j, _ in enumerate(bodies):
            if i == j:
                continue
            name = f"zy-peer-{j:02d}"
            imports.append(
                r"\IfFileExists{" + name + r".aux}{\externaldocument{" + name + "}[" + f"part-{j:02d}.pdf" + "]}{}"
            )
        p = work / f"part-{i:02d}.tex"
        p.write_text(pre + "\\usepackage{xr-hyper}\n" + "\n".join(imports) + "\n" + begin + content + "\n", "utf8")
        parts.append(p)
    return parts

def aux_labels(p):
    data = {}
    for record in p.read_text("utf8").splitlines():
        m = re.match(r"\\newlabel\{([^{}]+)\}", record)
        if m:
            require(m[1] not in data, f"Duplicate label {m[1]} in {p}")
            data[m[1]] = record
    return data

def compile_packets(book, src, work, front, first, last):
    peers = work / "peer-aux"
    peers.mkdir()
    parts = split_driver(book, src, work)
    previous = None
    minimum_passes = 4 if book == "calculus" else 3
    for run in range(1, 8):
        def make(part):
            tex(src, part, work, run, peers)
            return aux_labels(part.with_suffix(".aux"))
        with ThreadPoolExecutor(max_workers=min(4, max(2, (os.cpu_count() or 2) // 4))) as pool:
            labels = list(pool.map(make, parts))
        duplicates = [k for k, v in Counter(y for x in labels for y in x).items() if v != 1]
        require(not duplicates, f"Duplicate semantic labels between {book} packets: {duplicates[:12]}")
        print(f"{book}: XeLaTeX {run} / {len(parts)} packets", flush=True)
        if run >= minimum_passes and labels == previous:
            break
        for i, part in enumerate(parts):
            shutil.copyfile(part.with_suffix(".aux"), peers / f"zy-peer-{i:02d}.aux")
        previous = labels
    else:
        raise RuntimeError(f"{book}: cross-packet labels did not stabilize")
    for p in parts:
        check_tex_log(p.with_suffix(".log"),book)
    title = '考研数学基础30讲·高等数学分册（正文1–748）' if book=='calculus' else '考研数学基础30讲·概率论与数理统计分册（正文原印1–177）'
    results = assemble(work, parts, first, last, front, title, book == "calculus")
    expected = [106, 87, 77, 109, 169, 17, 192] if book=="calculus" else [167,18]
    require(results["chunks"] == expected, f"{book}: split sizes differ from intentional book boundaries")
    result = work / "batch.pdf"
    return result,run,results["chunks"]

def inspect_product(pdf, front, first, last, has_back=True):
    with fitz.open(pdf) as d:
        require(not d.is_repaired and len(d) == front + last - first + 1 + int(has_back), f"Wrong physical page count: {pdf}")
        require([p.get_label() for p in d][front:len(d)-int(has_back)]==[str(x) for x in range(first,last+1)], f"Wrong folio sequence: {pdf}")
        toc = d.get_toc()
        require([x[2] for x in toc if x[1] == "封底"] == ([len(d)] if has_back else []), f"Wrong back cover presence: {pdf}")
        n = 0
        for p in d:
            require(not p.get_images(full=True), f"Unexpected image at physical page {p.number+1}: {pdf}")
            links = p.get_links()
            require(all(x["kind"] in (fitz.LINK_GOTO,fitz.LINK_NAMED) and 0 <= x["page"] < len(d) for x in links), f"Unresolved link on page {p.number+1}: {pdf}")
            n += len(links)
        return {"physical":len(d),"reading_folios":[first,last],"links":n,"outlines":len(toc),"destinations":len(d.resolve_names())}

def actual_compiler_inputs(files, requested, run):
    """Check recorder boundaries: no external project, absolute old staging path or scanned PDF."""
    locations = []
    runtime = Path(shutil.which("xelatex")).resolve()
    dist = runtime.parents[2] if runtime.parent.name.lower() == "windows" else runtime.parent
    sys_windows = Path(os.environ.get("WINDIR", "C:/Windows")).resolve(strict=True)
    for fls in files:
        txt = fls.read_text("utf8")
        pwd = Path(next(x[4:] for x in txt.splitlines() if x.startswith("PWD ")))
        for d in {x[6:] for x in txt.splitlines() if x.startswith("INPUT ")}:
            p = (pwd / d).resolve(strict=True)
            if p.is_relative_to(PROJECT/"shared") or p.is_relative_to(PROJECT/requested):
                locations.append(p.relative_to(PROJECT).as_posix())
            elif p.is_relative_to(run):
                continue
            else:
                require(p.is_relative_to(dist) or p.is_relative_to(sys_windows),
                        f"Unexpected input outside this project ({fls.name}): {p}")
    return sorted(set(locations))

def inspect_workbook(pdf, book):
    with fitz.open(pdf) as d:
        require(not d.is_repaired and len(d) > 4, f"Invalid workbook: {pdf}")
        toc = d.get_toc()
        require(toc and all(0 < r[2] <= len(d) for r in toc),f"Invalid outline target: {pdf}")
        n = 0
        for p in d:
            require(not p.get_images(full=True), f"Unexpected physical image on workbook page {p.number+1}: {pdf}")
            links=p.get_links()
            require(all(x["kind"] in (fitz.LINK_GOTO,fitz.LINK_NAMED) and 0 <= x["page"] < len(d)
                        for x in links), f"Unresolved workbook link at physical {p.number+1}: {pdf}")
            n += len(links)
        with pikepdf.open(pdf) as raw:
            for page in raw.pages:
                for a in page.obj.get("/Annots", []):
                    if a.get("/Subtype") != pikepdf.Name("/Link"):
                        continue
                    node=a.get("/A")
                    require((node is None and "/Dest" in a) or
                            (node is not None and node.get("/S")==pikepdf.Name("/GoTo") and "/F" not in node),
                            f"Non-local workbook target: {pdf}")
        return {"physical":len(d),"links":n,"outlines":len(toc),"destinations":len(d.resolve_names())}

def build_workbook(book, src, work, run):
    for k in range(1,4):
        tex(src,Path("main.tex"),work,k,job="batch",workbook=True)
        print(f"{book}: workbook XeLaTeX {k}",flush=True)
    log=work/"batch.log"
    check_tex_log(log,book)
    sums = re.findall(r"ZY30WB TOTAL\s+(\d+)",log.read_text("utf8",errors="replace"))
    title, qnum = WORKBOOKS[book]
    require(sums and int(sums[-1])==qnum,f"Incorrect workbook question total: {log}: {sums}")
    actual=actual_compiler_inputs([work/"batch.fls"],book,run)
    expect="shared/latex/zhangyu30-workbook.sty"
    require(expect in actual, f"{book} did not use the one shared workbook engine")
    require(not any(re.search(r"/pages/pages-\d+\.tex$",x) for x in actual),
            f"{book} workbook loaded ordinary-book body pages")
    require(any(x.startswith(book+"/workbook/") for x in actual),f"{book}: no workbook inputs")
    name=f"[做题本] 张宇基础30讲 {title}分册.pdf"
    pdf=work/"batch.pdf"
    return pdf,name,3,[inspect_workbook(pdf,book)["physical"]],actual,{"questions":qnum,**inspect_workbook(pdf,book)}

def start():
    p = ArgumentParser(description=__doc__)
    p.add_argument("--mode",choices=["book","workbook"],default="book")
    p.add_argument("--book",choices=["all",*BOOKS],default="all")
    p.add_argument("--output",type=Path,required=True)
    p.add_argument("--without-project-information", action="store_true",
                   help="rebuild the old edition without the project information page")
    args = p.parse_args()
    if os.name != "nt":
        raise SystemExit("This edition was verified with Windows XeLaTeX and the original system fonts.")
    for exe in ("xelatex","xdvipdfmx"):
        require(shutil.which(exe), f"{exe} is not on PATH")
    books = list(BOOKS) if args.book == "all" else [args.book]
    base = args.output.resolve()
    require(not any(base.is_relative_to(PROJECT / k) for k in ("dist","shared",*BOOKS)),
            "Use a separate output location, never dist/ or a source directory.")
    for b in books:
        if args.mode == "workbook":
            require((PROJECT/b/"workbook/main.tex").is_file(), f"Missing {b} workbook source")
        else:
            require((PROJECT/b/"main.tex").is_file() and (PROJECT/b/"pages").is_dir(), f"Missing {b} source")
    run = base / datetime.now().strftime("%Y%m%d-%H%M%S-%f")
    run.mkdir(parents=True)
    print(f"Build output: {run}", flush=True)
    finished = {}
    for b in books:
        pdfname,front,first,last = BOOKS[b]
        src = PROJECT/b
        work = run/"work"/b
        work.mkdir(parents=True)
        if args.mode == "workbook":
            pdf,pdfname,passes,chunks,actual,data=build_workbook(b,src/"workbook",work,run)
            (work/"recorded-sources.json").write_text(json.dumps(actual,ensure_ascii=False,indent=2)+"\n","utf8")
            finished[b]=(pdf,pdfname,{**data,"sha256":sha(pdf),"file":pdfname,"passes":passes,"packets":chunks,"recorded_project_inputs":len(actual)})
            continue
        if b in ("linear", "zero-foundation", "core-calculation"):
            for k in range(1,4):
                tex(src, Path("main.tex"), work, k, job="batch")
                print(f"{b}: XeLaTeX {k}", flush=True)
            check_tex_log(work/"batch.log",b)
            if b == "zero-foundation":
                log = (work/"batch.log").read_text("utf8",errors="replace")
                require("ZERO-PROJECT-ENDmajor=6;minor=3;example=75;figure=32;owner=document" in re.sub(r"\s","",log),
                        "Zero final owner/counters not settled")
                require(not re.search(r"Token not allowed|duplicate ignored|Rerun to get",log),
                        "Zero final PDF warning, see batch.log")
            if b == "core-calculation":
                log=(work/"batch.log").read_text("utf8",errors="replace")
                require(re.search(r"CORE EDITION folios 1--83; answer groups\s*7",log),
                        "Core final note or group ownership/counters not settled")
            pdf,passes,chunks = work/"batch.pdf",3,[{"linear":241,"zero-foundation":53,"core-calculation":87}[b]]
        else:
            pdf,passes,chunks = compile_packets(b,src,work,front,first,last)
        data = inspect_product(pdf,front,first,last,has_back=(b != "zero-foundation"))
        actual = actual_compiler_inputs(sorted(work.glob("*.fls")),b,run)
        require(any(x.startswith(b+"/pages/") for x in actual), f"No recorded leaf inputs for {b}")
        (work/"recorded-sources.json").write_text(json.dumps(actual,ensure_ascii=False,indent=2)+"\n","utf8")
        finished[b] = (pdf,pdfname,{**data,"sha256":sha(pdf),"file":pdfname,"passes":passes,"packets":chunks,"recorded_project_inputs":len(actual)})
    if not args.without_project_information:
        leaf = compile_information(PROJECT, run / "work" / "project-information")
        for b, (pdf, name, data) in list(finished.items()):
            with_information = run / "work" / b / "with-project-information.pdf"
            inserted_at = insert_information(pdf, leaf, with_information, mode=args.mode, book=b)
            data["original_physical"] = data["physical"]
            data["physical"] += 1
            data["project_information_page"] = inserted_at
            data["project_information_uri_regions"] = 3
            data["sha256"] = sha(with_information)
            finished[b] = (with_information, name, data)
    # No normal release PDF is copied to the new output root until all requested books build.
    for source,name,r in finished.values():
        shutil.copyfile(source,run/name)
        require(sha(run/name) == r["sha256"], f"Output copy failed: {name}")
        print(run/name,flush=True)
    result = {k:z for k,(_,_,z) in finished.items()}
    (run/"PDF-SHA256.txt").write_text("".join(f"{r['sha256']}  {r['file']}\n" for r in result.values()),"utf8")
    (run/"build-result.json").write_text(json.dumps(result,ensure_ascii=False,indent=2)+"\n","utf8")

if __name__ == "__main__":
    start()
