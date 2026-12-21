# Army Memorandum LaTeX Class and Pandoc Template

Provides a basic AR 25-50 memo in latex.

## Setup

- Requires LuaLaTeX or XeLaTeX for font handling.
- Arial is required for both the body and the letterhead.
  There is no fallback: if Arial is not installed, compiling fails.
  Upstream defaults the body to Times New Roman; to match it, put `\setmainfont{Times New Roman}` in the preamble.
- Strikethrough in Markdown (`~~text~~`) uses the `soul` package.

Arch Linux (Arial comes from the AUR package `ttf-ms-fonts`, which pacman cannot install):

```bash
sudo pacman -S texlive-xetex texlive-luatex texlive-latexextra texlive-fontsrecommended texlive-plaingeneric texlive-binextra pandoc-cli
fc-match Arial
```

Debian (the font installer is in `contrib`):

```bash
sudo apt-get install texlive-xetex texlive-luatex texlive-latex-extra texlive-plain-generic fonts-lmodern latexmk pandoc ttf-mscorefonts-installer
sudo fc-cache
fc-match Arial
```

## Usage

See `main.tex` and `main.md`, and the memos in `examples/`.
For Markdown, `examples/main.pdf` is the minimal `main.md`, and `examples/full.md` uses every field.
`make -C examples` rebuilds those and needs `latexmk` (Arch: `texlive-binextra`).

If using Markdown, please follow the [Pandoc Markdown](https://pandoc.org/MANUAL.html#pandocs-markdown) standards.
In particular, it is important that lists use `#.` to denote each item to avoid overriding the Army memorandum template Latex styling for lists.

A minimum set of declarations are required for the office-symbol, subject, signature block, etc.
After these options, within `\begin{document}` ... `\end{document}`, the structure is based on an `enumerate` list.

The basic structure looks like:

```latex
\documentclass{armymemo}

\address{Organizational Name/Title}
\address{Standardized Street Address}
\address{CITY, STATE~~12345-1234}
% AR 25-50 (10OCT2020) 5-10.b requires two spaces between state and zip.
% The +4 is optional: "CITY, STATE~~12345" prints just that.
% this can be either ` \ ` to add two spaces, or `~~` to use two non-breaking spaces.

\author{John W. Smith}\rank{CPT}\branch{CY}\title{S-3}            % optional
\officesymbol{ABC-DEF-GH}
\recordnumber{25-50a}                                             % optional ARIMS record number
\suspensedate{12 April 2019}                                      % optional
\signaturedate{10 April 2019}
\memoline{MEMORANDUM FOR RECORD}
\documentmark{CUI (EXAMPLE ONLY)} % optional
\subject{The creation of memos using \LaTeX}
\authority{BY ORDER OF THE COMMANDER}                             % optional

\begin{document}

\begin{enumerate}
\item This memo is a demo.
\item This item contains sub items.
  \begin{enumerate}
  \item Thing one.
  \item Thing two.
  \end{enumerate}
\item Point of contact is the undersigned.
\end{enumerate}

\end{document}
```

### Fields

| LaTeX | Markdown metadata | Effect |
|---|---|---|
| `\recordnumber{25-50a}` | `recordnumber` | ARIMS record number, in parentheses after the office symbol; nothing prints if unset |
| `\suspensedate{...}` (repeatable) | `suspensedate` (one or a list) | Bold suspense date above the memo date |
| `\documentmark{CUI}` | `documentmark` | Marking at the top and bottom of every page |
| `\memoline{...}` | `memoline` | The whole address line as you type it; `MEMORANDUM FOR RECORD` if there are no addressees |
| `\multimemofor{...}` (repeatable) | `memofor` (one or a list) | FOR addressees: one prints on the label's line, several below it |
| `\multimemothru{...}` (repeatable) | `thru` (one or a list) | THRU addressees; add the FOR line with `memofor`, or a `memoline` that starts with `FOR` |
| `\oneparagraph` | `oneparagraph: true` | For a single unnumbered paragraph: lists start at a. (AR 25-50 fig 2-13) |
| `\documentclass[digsig]{armymemo}` | `digsig: true` | Digital signature field above the signer's name |
| `\logo{...}` | `logo` | Image file for the seal |
| `\department{...}` | `department` | First letterhead line; the default is Department of the Army |
| `\authority{FOR THE COMMANDER}` | `authority` | Authority line; the colon is added |
| `\addencl{...}` (repeatable) | `encls` (list) | Enclosure listing |
| `\enclsnocount` | `enclsnocount: true` | Prints only "Encl" or "Encls", for enclosures already identified in the text |
| `\adddistro{...}` (repeatable) | `distro` (list) | Distribution list |
| `\distronextpage` | `distronextpage: true` | "(see next page)", with the whole list on its own page |
| `\addcf{...}` (repeatable) | `cf` (list) | Copies furnished |
| `\cfwithoutencls` | `cfwithoutencls: true` | `CF: (w/o encls)` |

Civilian signers: leave out `\rank` and `\branch` (or `rank` and `branch`); the block is then name and title.

Periods and question marks are followed by two spaces.
After an abbreviation, write `Mr.~Smith` (LaTeX) or `Mr.\ Smith` (either) to get one.

### Not covered

- "(CONT)" is not added when a distribution list runs onto another page; use `\distronextpage`, or start the list with `\continuedistro`.
- Enclosure ranges such as "1-3. as" (AR 25-50 table 4-6).
- Signature boxes on THRU lines (fig 2-12).
- Memorandums of understanding or agreement, decision memorandums, and letters.

## Compile

`make` builds `out.pdf` from `main.md` and `main.pdf` from `main.tex`.
Choose the engine with `make ENGINE=lualatex` (the default is `xelatex`).
`make clean` removes only those build products.
`make check` builds small test memos in a temporary folder and measures them against AR 25-50 (needs Python 3 and poppler's `pdftotext`).

### LaTeX

```bash
latexmk -pdf -pvc -lualatex main.tex
```

### Markdown

```bash
pandoc -o out.pdf --pdf-engine=xelatex --template=default.latex main.md
```

### Overleaf

1. Download the file that starts “DOD” from GitHub – this is the image logo that appears in the upper left corner
2. Upload the DOD file into your overleaf project
3. Copy in the `armymemo.cls` file from GitHub into a new file of the same name in your overleaf project
4. Copy in the `main.tex` file from GitHub into the existing file of that name in your overleaf project – replacing the existing content of `main.tex`
5. Click the overleaf logo in the upper left corner of the overleaf web page and select the XeLaTex compiler in the settings.
6. Click ***“Recompile”*** button in overleaf.
7. You should see the memo template generate

---

Pandoc LaTeX template copyright (c) 2020 Nathaniel Stickney.

Army memorandum LaTeX class copyright (c) 2011 George Allen, all rights reserved.

This program is free software; you can redistribute it and/or modify it under
the terms of the GNU General Public License as published by the Free Software
Foundation; either version 2 of the License, or (at your option) any later
version.

This program is distributed in the hope that it will be useful, but WITHOUT ANY
WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A
PARTICULAR PURPOSE. See the GNU General Public License for more details.

You should have received a copy of the GNU General Public License along with
this program; if not, write to the Free Software Foundation, Inc., 59 Temple
Place, Suite 330, Boston, MA 02111-1307 USA
