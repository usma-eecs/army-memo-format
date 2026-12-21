---
# Every field the template supports. Only address1-3, author, officesymbol and
# subject are needed for a basic memo; see ../main.md for the minimal version.

# Letterhead
# logo: 'DOW-Seal-BW'                # another seal; the default is the DoD seal
department: 'Department of the Army' # this is the default
address1: 'Organizational Name/Title'
address2: 'Standardized Street Address'
address3: 'City, State\ \ 12345-1234'

# Heading
documentmark: 'CUI (EXAMPLE ONLY)'
officesymbol: 'ABC-DEF-GH'
recordnumber: '25-50a'
signaturedate: '10 April 2026'      # leave out for today's date
suspensedate:                       # one date, or a list
  - '1 May 2026'
  - '15 May 2026'
thru:                               # one addressee, or a list
  - 'Logistics Information Management Division (AAAA-BBB), 100 Example Avenue, Springfield, VA\ \ 12345-0500'
  - 'Field Division (CCCC-D), 200 Example Road, Springfield, AL\ \ 12345-5000'
memofor:                            # one addressee, or a list; for a free-form line use memoline
  - 'Director of Information Management (EEEE-FFF), 300 Example Road, Springfield, VA\ \ 12345-5840'
subject: 'Preparing a Memorandum in Markdown With Every Available Field'

# Text
# oneparagraph: true                # for a memo with one unnumbered paragraph; lists start at a.

# Closing
digsig: true                        # adds a digital signature field
authority: 'For the Commander'      # printed in capitals, with a colon
author: 'John W. Smith'
rank: 'CPT'                         # civilians: leave out rank and branch
branch: 'CY'
title: 'Chief, Example Branch'
encls:
  - 'Memorandum, Example Office, 29\ Jan\ 26'
  - 'Example form'
# enclsnocount: true                # only "Encls", when the text already names them
distro:
  - 'Example Command (GGGG)'
  - 'Example Agency (HHHH)'
  - 'Example Center (JJJJ)'
distronextpage: true                # "(see next page)"; leave out to list them here
cf:
  - 'Example Office (KKKK)'
  - 'Example Directorate (LLLL)'
cfwithoutencls: true                # no CF addressee gets the enclosures
---

#. This memorandum shows every field in the Markdown template.  The source is `examples/full.md`.
#. Tables work inside a paragraph:

	| Item    | Quantity | Due         |
	|:--------|---------:|:------------|
	| Reports |        2 | 1 May 2026  |
	| Rosters |        1 | 15 May 2026 |

#. Write each paragraph as a list item that starts with `#.`\ and indent subparagraphs with a tab.  The template numbers them.
	#. First subdivisions use lowercase letters.
	#. A subdivided paragraph needs at least two subparagraphs.
		#. Second subdivisions use numbers in parentheses.
		#. Do not go deeper than the third subdivision.
			#. Third subdivisions use letters in parentheses.
			#. They are not indented any further.
#. Use **bold** or *italic* sparingly for emphasis.  Links such as the [Pandoc manual](https://pandoc.org/MANUAL.html) stay clickable but print in black.
#. The point of contact for this memorandum is Mr.\ John Doe, <doe@example.com> or (555)\ 555-1234.
