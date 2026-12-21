#!/usr/bin/env python3
"""Build small memos and measure them against AR 25-50.

Usage: tests/check.py [xelatex|lualatex]
Needs pandoc, pdftotext and pdfinfo (poppler). Works in a temporary folder.
"""
import re
import shutil
import subprocess
import sys
import tempfile
import zlib
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ENGINE = sys.argv[1] if len(sys.argv) > 1 else "xelatex"
LINE = 14.45  # one line of 12 pt text, in PDF points

HEAD = r"""\address{Unit}\address{100 Street}\address{West Point, NY~~10996}
\officesymbol{MADN-EC}\signaturedate{1 June 2026}
"""
SIGNER = r"\author{Jane Doe}\rank{MAJ}\branch{AV}\title{Course Director}"
WORDS = "Words fill this line until it wraps around and continues on the next line of the page. "


def tex(body, setup="", signer=SIGNER, options="", subject="Test"):
    return (rf"\documentclass[{options}]{{armymemo}}" + "\n" + HEAD + signer
            + rf"\subject{{{subject}}}" + setup
            + "\n\\begin{document}\n" + body + "\n\\end{document}\n")


def items(n, last=""):
    return (r"\begin{enumerate}" + "\\item Short.\n" * n + last + r"\end{enumerate}")


def md(meta="", body="#. Body.\n", base=True):
    basic = ("address1: Unit\naddress2: 100 Street\naddress3: West Point\n"
             "author: Jane Doe\nofficesymbol: MADN-EC\nsubject: Test\n")
    return "---\n" + (basic if base else "officesymbol: MADN-EC\n") + meta + "\n---\n\n" + body


NEST = (r"\begin{enumerate}\item One. Two: three.\begin{enumerate}\item Sub."
        r"\begin{enumerate}\item Paren.\begin{enumerate}\item Letter.\end{enumerate}"
        r"\end{enumerate}\end{enumerate}\item Last.\end{enumerate}")
MEMOS = {
    "plain.tex": tex(NEST),
    "authority.tex": tex(NEST, r"\authority{For the Commander}\addencl{A}\addencl{B}"),
    "civilian.tex": tex("Body.", signer=r"\author{Jane Doe}\title{" + "Long Title " * 8 + "}"),
    "distro.tex": tex("Body.", r"\adddistro{Alpha}\addcf{Charlie}"),
    "nextpage.tex": tex("Body.", r"\adddistro{Alpha}\distronextpage\addcf{Charlie}"
                        r"\addencl{Hidden}\enclsnocount\cfwithoutencls"),
    "suspense.tex": tex("Body.", r"\suspensedate{1 July 2026}\suspensedate{2 July 2026}\recordnumber{25-50a}"),
    "subject.tex": tex(r"Body.\newpage More.", subject="Many Words in This Subject " * 4),
    "sub.tex": tex(items(12, r"\begin{enumerate}\item Suba.\item Subb.\end{enumerate}")),
    "split.tex": tex(items(13, r"\item First\\second")),
    "wrap.tex": tex(items(12, r"\item " + WORDS * 2)),
    "onepara.tex": tex(r"Body.\begin{enumerate}\item Sub.\begin{enumerate}\item Paren."
                       r"\end{enumerate}\end{enumerate}", r"\oneparagraph"),
    "thru.tex": tex("Body.", r"\multimemothru{Alpha}\multimemofor{Bravo}"),
    "thrumany.tex": tex("Body.", r"\multimemothru{Alpha}\multimemothru{Bravo}\multimemofor{Charlie}\multimemofor{Delta}"),
    "date.tex": tex("Body.", r"\day=5 \month=1 \year=2026 \signaturedate{\today}"),
    "small.tex": tex("Body.", options="11pt"),
    "soul.tex": tex(r"\st{Struck}", r"\usepackage{soul}"),
    "ordinal.tex": tex("Body.", r"\addcf{501\st\ Legion}"),
    "quotes.tex": tex(r'"Said" \texttt{print("hi")}'),
    "digsig.tex": tex("Body.", options="digsig"),
    "noaddress.md": md(base=False),
    "mdthru.md": md("thru: [Alpha, Bravo]\nmemofor: Charlie"),
    "mdrecord.md": md(),
    "mdonepara.md": md("oneparagraph: true", "Body.\n\n#. Suba.\n#. Subb.\n"),
    "mdimage.md": md(body="#. Body.\n\n    ![Seal](DODb1.pdf)\n"),
    "mdcode.md": md("digsig: true\ndepartment: Dept of Testing",
                    '#. A ~~b~~ `f("x")`.\n\n    ```python\n    f("x")\n    ```\n\n    | A | B |\n    |---|---|\n    | 1 | 2 |\n'),
}


def build(folder, name, text):
    (folder / name).write_text(text)
    stem = name.split(".")[0]
    if name.endswith(".md"):
        runs = [["pandoc", "-o", stem + ".pdf", "--pdf-engine=" + ENGINE,
                 "--template=default.latex", name]]
    else:
        runs = [[ENGINE, "-interaction=nonstopmode", "-halt-on-error", name]] * 2
    for run in runs:
        done = subprocess.run(run, cwd=folder, capture_output=True, text=True, errors="replace")
        if done.returncode:
            return stem, None, (done.stdout + done.stderr)[-600:]
    return stem, words(folder / (stem + ".pdf")), done.stdout


def words(pdf):
    """[(page, x, y of the word's bottom, word)]"""
    out = subprocess.run(["pdftotext", "-bbox", str(pdf), "-"], capture_output=True, text=True).stdout
    page, found = 0, []
    for line in out.splitlines():
        if "<page " in line:
            page += 1
        m = re.search(r'xMin="([\d.-]+)".*xMax="([\d.-]+)" yMax="([\d.-]+)">(.*)</word>', line)
        if m:
            found.append((page, float(m[1]), float(m[3]), m[4], float(m[2])))
    return found


failures = []


def expect(what, got, want, tolerance=0):
    """Exact by default: page numbers and yes/no answers need tolerance 0."""
    ok = got == want if got is None or not tolerance else abs(got - want) <= tolerance
    if not ok:
        failures.append(f"{what}: got {got}, want {want}")


class Memo:
    def __init__(self, name, found):
        self.name, self.words = name, found

    def at(self, word, nth=0):
        hits = [w for w in self.words if w[3] == word]
        if len(hits) <= nth:
            failures.append(f"{self.name}: no word {word!r}")
            return (0, 0.0, 0.0, word, 0.0)
        return hits[nth]

    def text(self):
        return " ".join(w[3] for w in self.words)

    def lines(self, what, upper, lower, count, nth=0):
        a, b = self.at(upper), self.at(lower, nth)
        expect(f"{self.name}: {what}, page", b[0], a[0])
        expect(f"{self.name}: {what}, lines", (b[2] - a[2]) / LINE, count, 0.1)

    def x(self, what, word, want):
        expect(f"{self.name}: {what}, x", self.at(word)[1], want, 1)

    def has(self, text, present=True):
        expect(f"{self.name}: contains {text!r}", text in self.text(), present)


def measure(memos, logs):
    m = memos["plain"]
    m.lines("memo line below office symbol", "MADN-EC", "RECORD", 3)
    m.lines("subject below memo line", "RECORD", "SUBJECT:", 2)
    m.lines("text below subject", "SUBJECT:", "1.", 3)
    m.lines("signature below text", "Last.", "JANE", 5)
    m.x("signature at page center", "JANE", 306)
    m.x("a. indent", "a.", 72 + 18)
    m.x("(1) indent", "(1)", 72 + 36)
    m.x("(a) indent", "(a)", 72 + 36)
    expect("plain: 1/4 inch after parenthesis", m.at("Paren.")[1] - m.at("(1)")[4], 18, 1)
    dept, army = m.at("DEPARTMENT"), m.at("ARMY")
    expect("plain: letterhead centered", (dept[1] + army[4]) / 2, 306, 1)
    space = m.at("MAJ,")[4], m.at("AV")[1]
    word = space[1] - space[0]
    expect("plain: two spaces after a period", (m.at("Two:")[1] - m.at("One.")[4]) / word, 2, 0.2)
    expect("plain: one space after a colon", (m.at("three.")[1] - m.at("Two:")[4]) / word, 1, 0.2)

    m = memos["authority"]
    m.lines("authority line below text", "Last.", "COMMANDER:", 2)
    m.lines("signature below authority line", "COMMANDER:", "JANE", 5)
    m.lines("enclosures level with signature", "JANE", "Encls", 0)

    m = memos["civilian"]
    m.lines("title directly below name", "JANE", "Long", 1)
    m.has(" , ", False)
    second = [w for w in m.words if abs(w[2] - m.at("JANE")[2] - 2 * LINE) < 2]
    expect("civilian: title indent", min((w[1] for w in second), default=None), 306 + 18, 1)
    expect("civilian: inside right margin", max(w[4] for w in m.words) <= 541, True)

    m = memos["distro"]
    m.lines("distribution below signature block", "Course", "DISTRIBUTION:", 2)
    m.lines("CF below distribution", "Alpha", "CF:", 2)
    m = memos["nextpage"]
    m.has("(see next page)")
    m.has("CF: (w/o encl)")
    m.has("Hidden", False)
    expect("nextpage: list on page 2", m.at("Alpha")[0], 2)

    m = memos["suspense"]
    m.has("MADN-EC (25-50a)")
    m.lines("suspense above date", "2", "MADN-EC", 2)
    memos["plain"].has("(25", False)
    m = memos["subject"]
    header = [w for w in m.words if w[0] == 2 and w[3] == "MADN-EC"][0]
    short = [w for w in memos["nextpage"].words if w[0] == 2 and w[3] == "MADN-EC"][0]
    expect("subject: office symbol height on page 2", header[2], short[2], 1)

    for name, last in (("sub", "Subb."), ("split", "First"), ("wrap", None)):
        m = memos[name]
        expect(f"{name}: two pages", max(w[0] for w in m.words), 2)
        if last:
            expect(f"{name}: last paragraph with signature", m.at(last)[0], m.at("JANE")[0])
        body = [w for w in m.words if w[0] == 2 and 130 < w[2] < m.at("JANE")[2] - 5]
        expect(f"{name}: text above signature on page 2", bool(body), True)
    for m in memos.values():
        closing = [w[2] for w in m.words if w[3] in ("Director", "Charlie")]
        expect(f"{m.name}: closing above bottom margin", max(closing, default=0) <= 720, True)

    m = memos["onepara"]
    m.x("unnumbered text", "Body.", 72)
    m.lines("subparagraph below text", "Body.", "a.", 2)
    m.x("a. indent", "a.", 90)
    m.x("(1) indent", "(1)", 108)
    memos["mdonepara"].has("a. Suba.")

    memos["thru"].has("MEMORANDUM THRU Alpha FOR Bravo SUBJECT:")
    m = memos["thrumany"]
    m.has("MEMORANDUM THRU Alpha Bravo FOR Charlie Delta SUBJECT:")
    m.lines("THRU list below label", "THRU", "Alpha", 2)
    m.lines("THRU list single spaced", "Alpha", "Bravo", 1)
    m.lines("FOR below THRU list", "Bravo", "FOR", 2)
    memos["mdthru"].has("MEMORANDUM THRU Alpha Bravo FOR Charlie SUBJECT:")
    memos["mdthru"].has("RECORD", False)
    memos["mdrecord"].has("MEMORANDUM FOR RECORD SUBJECT:")
    memos["date"].has(" 5 January 2026")
    memos["ordinal"].has("Legion")
    memos["quotes"].has("\u201cSaid\u201d")
    memos["quotes"].has("print(&quot;hi&quot;)")
    memos["mdcode"].has("DEPT OF TESTING")
    memos["noaddress"].has("ORGANIZATIONAL NAME/TITLE")
    memos["noaddress"].has("12345", False)
    size = [memos[n].at("MEMORANDUM") for n in ("small", "plain")]
    expect("small: 11pt option used", size[0][4] - size[0][1] < size[1][4] - size[1][1] - 3, True)


def signature_boxes(pdf):
    """The /Rect of every signature field, looking inside compressed streams."""
    raw = pdf.read_bytes()
    parts = [raw]
    for m in re.finditer(rb"stream\r?\n", raw):
        try:
            parts.append(zlib.decompressobj().decompress(raw[m.end():]))
        except zlib.error:
            pass
    boxes = []
    for part in parts:
        for m in re.finditer(rb"/FT\s*/Sig", part):
            near = part[max(m.start() - 200, 0):m.end() + 200]
            rect = re.search(rb"/Rect\s*\[([^\]]*)\]", near)
            boxes.append([float(v) for v in rect[1].split()] if rect else None)
    return boxes


def main():
    with tempfile.TemporaryDirectory() as tmp:
        folder = Path(tmp)
        for f in ("armymemo.cls", "digsig.sty", "default.latex", "DODb1.pdf"):
            shutil.copy(ROOT / f, folder)
        with ThreadPoolExecutor(6) as pool:
            results = list(pool.map(lambda kv: build(folder, *kv), MEMOS.items()))
        memos, logs = {}, {}
        for name, found, log in results:
            logs[name] = log
            if found is None:
                failures.append(f"{name}: does not build\n{log}")
            else:
                memos[name] = Memo(name, found)
        if len(memos) == len(results):
            measure(memos, logs)
            info = subprocess.run(["pdfinfo", str(folder / "plain.pdf")], capture_output=True, text=True).stdout
            expect("plain: PDF title", bool(re.search(r"Title: +Test", info)), True)
            boxes = signature_boxes(folder / "digsig.pdf")
            expect("digsig: one signature field", len(boxes), 1)
            expect("digsig: no field unless asked", len(signature_boxes(folder / "plain.pdf")), 0)
            if boxes and boxes[0]:
                left, bottom, right, _ = boxes[0]
                expect("digsig: field starts at the signature block", left, 306, 2)
                expect("digsig: field is 3 inches wide", right - left, 216, 3)
                name = 792 - memos["digsig"].at("JANE")[2]
                expect("digsig: field is above the name", bottom - name, 15, 6)
            expect("plain: PDF author", bool(re.search(r"Author: +Jane Doe", info)), True)
    print("\n".join(failures) or f"{len(MEMOS)} memos built with {ENGINE}, all measurements pass")
    return bool(failures)


if __name__ == "__main__":
    sys.exit(main())
