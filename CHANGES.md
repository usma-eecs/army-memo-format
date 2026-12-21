# Changelog

---

## [Unreleased]

### Code review

Changed behavior:
- One `\multimemothru` or `\multimemofor` addressee prints on the label's line (figs 2-3, 2-11).
- Lists stop at the third subdivision (four levels), as AR 25-50 does; a fifth reports "Too deeply nested".
- The class no longer loads `setspace` or `inputenc`, or defines the `L` column type.

Fixed:
- `\today` has no leading zero: `5 January 2026` (1-25a).
- Class options such as `[11pt]` take effect.
- One `\address` line no longer gains three placeholder lines; none gives a red placeholder and a warning.
- A THRU without a FOR line warns; in Markdown it no longer prints `MEMORANDUM FOR RECORD`.
- `soul` can be loaded in a LaTeX memo.
- Quotes in inline code stay straight.
- `[digsig]` creates its field under XeLaTeX too; before, only a warning was logged.
- Continuation headers use the body font.
- Markdown memos with images, or without address lines, build.
- The examples rebuild when the class changes.
- README package lists are complete.

Added:
- `\oneparagraph` (fig 2-13).
- Markdown fields `memofor`, `oneparagraph`, `digsig`, `logo`, `department`.
- A warning when the author is missing; PDF title and author.
- `make check`.

### AR 25-50 compliance (10 October 2020, administrative revision of 4 October 2024)

Changed behavior:
- `\enclsnocount` prints only "Encl" or "Encls", without the list (4-2c(4), table 4-4).
- `SUBJECT:` is followed by one space, not two (1-39b(9)). This replaces the 0.3.0 change, which cited 1-17 in error.
- `\suspensedate` adds a date each time it is used, instead of replacing the last one (fig 2-2).
- Links print in black (1-20).

Fixed:
- Signature block is on the fifth line below the text when there is no authority line (6-4b); it was on the sixth.
- Signature block has real height: it stays inside the bottom margin, and DISTRIBUTION and CF start below it (2-4c).
- Signature block and authority line stay with the end of the last paragraph at every list level (2-5c(4)).
- `\\` no longer lets a short paragraph split between pages (2-5c(1)).
- Civilian signature blocks have no stray comma; long titles wrap with a 1/4 inch indent (6-4c).
- Subparagraph indents are exactly 1/4 and 1/2 inch (fig 2-1), with 1/4 inch after the parenthesis (1-39b(10)).
- Two full spaces after periods and question marks, one after colons (1-39b(9)).
- Continuation pages keep the office symbol 1 inch from the top when the subject wraps (2-5a).
- Letterhead is centered; page numbers are upright; address and subject lines are not hyphenated.

Added:
- `\recordnumber`, `\distronextpage`, `\cfwithoutencls`.
- Pandoc template fields: `recordnumber`, `documentmark`, `authority`, `thru`, `encls`, `enclsnocount`, `distro`, `distronextpage`, `cf`, `cfwithoutencls`.

### Changed
- Fork (usma-eecs): Arial is required for body and letterhead, with no fallback; compiling fails if Arial is missing.
- `\setlength{\emergencystretch}{3em}` so a paragraph ending in a long unbreakable word (such as an email address) no longer runs into the margin.

### Fixed
- `\documentmark` under XeLaTeX: the top/bottom marking was drawn mid-page (and over body text); it is now placed from the `shipout/background` hook instead of a tikzpicture nested inside the `background` package, which is no longer loaded. The marking is now always regular weight (page 1 was accidentally bold).
- XeLaTeX printed ``` ``quotes'' ``` as literal backticks: `\defaultfontfeatures` now precedes `\setmainfont`.
- Pandoc template: Markdown tables no longer fail (`No counter 'none' defined`), code blocks get highlighting macros, and strikethrough uses `soul` instead of the class's superscript `\st`.
- `make clean` no longer deletes the tracked seal PDFs.

---

## [0.3.0] - 2026-03-29

### Added
- `[digsig]` class option: enables an interactive PDF digital signature field in the signature block, positioned above the signer name line and aligned to the signature block indent
- Bundled `digsig.sty` v2.3 (2022-03-31, MIT, Martin Lottermoser) -- provides `\digsigfield` macro via hyperref extension
- `examples/digsig.sty` symlink so examples compile without TEXINPUTS changes
- `examples/example-sig.tex` -- new example demonstrating the `[digsig]` option with a custom logo
- `\enclsnocount`: new command for unnumbered enclosure list (AR 25-50 Figure 4-4)

### Fixed
- `\enclsnocount` command -- suppresses enclosure count per AR 25-50 Figure 4-4
- `SUBJECT:` line now uses double-space per AR 25-50 1-17
- Added `\brokenpenalty=10000` to prevent hyphenation across page breaks

### Changed

- Removed `\frenchspacing` -- 4 OCT 24 update: 1-39.b.(9) two spaces after
  sentences. *The space between sentences in LaTeX is stretchy anyway, and
  there's hardly any visible difference between the two. This restores the
  default behavior.* See discussion: https://tex.stackexchange.com/q/4705
- 4 OCT 24 update: 1-19. Leaders can direct fonts and formatting. -- Font
  default changed from Arial to Times New Roman Following IG guidance for Army
  Senior leaders (below). Can be overridden by placing `\setmainfont{Arial}` in
  the preamble.  As cited at  https://ig.army.mil/Portals/101/Documents/IG%20Training%20Documents/DAIG_2025%20Correspondence%20and%20Reports%20Guide_web.pdf?ver=tD5_JdJC9pYy11ki077Fow%3D%3D

    > As of May 2024, all correspondence addressed to the Top 4 Army Senior leaders (Secretary,
    > Under Secretary, Chief of Staff, and Vice Chief of Staff) will adhere to the standards issued by
    > Executive Communications and Control (ECC). In particular, this includes the use of Times New
    > Roman in all communications (except the letterhead itself, which remains in Arial).

- Refactored `\am@encls` to proper if/else chain

---

## Assets

### DOW-Seal-BW.pdf

- **Fetched:** 2026-03-28
- **Source:** https://www.war.gov/Portals/1/Page-Assets/branding-guide/seals/DOW-Seal-BW.ai
- **Conversion:** `pdftocairo -pdf orig-DOW-Seal-BW.ai DOW-Seal-BW.pdf`
- **Result:** 2.2 MB → 392 KB (stripped embedded JPEG preview and ICC profile)

## Bundled Dependencies

### digsig.sty

- **Version:** 2.3 (2022-03-31)
- **Source:** https://gitlab.mn.tu-dresden.de/nsm/templates/nsm-proposal/-/raw/93a60a51e98b07ed4de3480a5ce1cb034f3e5c86/digsig.sty
- **Author:** Martin Lottermoser
- **License:** MIT (SPDX-License-Identifier: MIT)
- **Purpose:** Provides LaTeX macros for digital signature fields in PDF files via hyperref extension
- **Location:**
  - `/digsig.sty` (canonical copy in repo root)
  - `/examples/digsig.sty` (symlink for example compilation)
