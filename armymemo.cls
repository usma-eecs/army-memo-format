% Army memo class

% https://github.com/glallen01/army-memorandum-class

\ProvidesClass{armymemo}[2026/03/29 0.3.0 Army Memorandum Class]
\NeedsTeXFormat{LaTeX2e}

\RequirePackage{etoolbox}

% options: digsig adds a signature field; any other goes to scrartcl, after the
% defaults, so [11pt] works
\newbool{am@digsig}
\DeclareOption{digsig}{\booltrue{am@digsig}}
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{scrartcl}}
\PassOptionsToClass{12pt,oneside,headings=small,DIV=15}{scrartcl}
\ProcessOptions\relax
\LoadClass{scrartcl}

% Lists of addressees, enclosures and so on:
% \am@newlist{name}, \am@addto{name}{item} (blank items are ignored),
% \am@ifany{name}{true}{false}, \am@each{name}{\handler}
\newcommand{\am@newlist}[1]{\newcounter{am@#1@count}\csdef{am@list@#1}{}}
\newcommand{\am@addto}[2]{\ifblank{#2}{}{%
  \stepcounter{am@#1@count}\listcsadd{am@list@#1}{#2}}}
\newcommand{\am@ifany}[1]{\ifnumcomp{\value{am@#1@count}}{>}{0}}
\newcommand{\am@ifone}[1]{\ifnumcomp{\value{am@#1@count}}{=}{1}}
\newcommand{\am@each}[2]{\forlistcsloop{#2}{am@list@#1}}

\AtBeginDocument{%
  \am@ordinals%
  \am@pdfmetadata%
  \ifdefempty{\am@documentmark}{}{%
    \AddToHook{shipout/background}{\am@classmark{\am@documentmark}}%
  }
  \am@sentencespacing%
  \am@putlogo%
  \dodheader%
  \vspace*{1\baselineskip}
  \am@plainlinebreaks%
}
% \RaggedRight makes \\ end the paragraph, which defeats the widow and club
% penalties (AR 25-50 2-5c(1)); this makes \\ an ordinary line break again.
\newcommand{\am@plainlinebreaks}{%
  \let\\\@normalcr
  \let\@gnewline\@raggedtwoe@saved@gnewline
}

% The closing: authority line, signature block and enclosures never separate from
% each other or from the last lines of the text (AR 25-50 2-5c(4)).
\AtEndDocument{\am@closing}
\newcommand{\am@closing}{%
  \par
  \setlength{\parskip}{0pt}%
  \ifdefempty{\am@authorityline}{}{%
    \nobreak\vskip\baselineskip
    \noindent\strut\am@authorityline\par}%
  % signature block on the fifth line below the authority line or text (6-4b)
  \nobreak\vskip4\baselineskip
  \noindent
  \parbox[t]{0.5\textwidth-0.25in}{\am@closingpar\am@encls}%
  \hspace{0.25in}%
  \parbox[t]{0.5\textwidth}{\am@closingpar\am@signature}\par
  \am@distro%
  \am@cf%
  \ifbool{am@distro@nextpage}{\clearpage\am@distrolist}{}%
}
\newcommand{\am@closingpar}{%
  \RaggedRight\am@plainlinebreaks
  \setlength{\parskip}{0pt}\setlength{\parindent}{0pt}\hyphenpenalty=10000 }

% name; grade and branch, if any (civilians have neither, 6-4c); title, with
% continuation lines indented 1/4 inch
\newcommand{\am@signature}{%
  \ifbool{am@digsig}{%
    \raisebox{\baselineskip}[0pt][0pt]{\rlap{%
      \begin{Form}\am@digsigfield{3in}{3\baselineskip}{signature}\end{Form}}}%
  }{}%
  \strut\ifdefempty{\am@author}{\am@MissingRequiredArgWarning{author}{NAME}}{%
    \MakeUppercase \am@author}\strut\par
  \ifdefempty{\am@rank}{\ifdefempty{\am@branch}{}{\strut\am@branch\strut\par}}{%
    \strut\am@rank\ifdefempty{\am@branch}{}{, \am@branch}\strut\par}%
  \ifdefempty{\am@title}{}{\hangindent=0.25in\hangafter=1 \strut\am@title\strut\par}%
}

% Setting penalties for widows and orphans: broken paragraphs with only one line
% at the top or bottom of the page. This messes up other formatting leaving lots
% of space at the bottom of some pages that requires manual intervention.
%% http://www.tex.ac.uk/cgi-bin/texfaq2html?label=widows
\widowpenalty=10000
\clubpenalty=10000
% lists restore \clubpenalty from this
\@clubpenalty=10000

% allow automatic quote expansion
\RequirePackage{csquotes}
\MakeOuterQuote{"}
% but keep straight quotes in code
\NewCommandCopy{\am@texttt}{\texttt}
\DeclareRobustCommand{\texttt}[1]{\begingroup\VerbatimQuotes\am@texttt{#1}\endgroup}
% for font selection
\RequirePackage{fontspec}
\RequirePackage[english]{babel}
% AR 25-50 allows command direction of font selection. This fork requires Arial
% for both body and letterhead, and fails to compile if Arial is not installed:
% no substitute fonts. Override the body with \setmainfont{Times New Roman}.
%
% \defaultfontfeatures must come before \setmainfont, or XeLaTeX prints ``quotes''
% as literal backticks.
\defaultfontfeatures{Ligatures=TeX}
\setmainfont{Arial}
\setsansfont{Arial}

% used to change date format
\RequirePackage{datetime}
\newdateformat{mildate}{\THEDAY\ \monthname[\THEMONTH] \THEYEAR}
\mildate
% for logo and other includes
\RequirePackage{graphicx}
% marks missing required fields in red
\RequirePackage[dvipsnames]{xcolor}
% required for graphics placement
\RequirePackage{tikz}
% for custom paragraph numbering and indents
\RequirePackage{enumitem}


% for margins
\RequirePackage{calc}
\RequirePackage[letterpaper
  ,margin=1in
  % in order to get 2-line offset between bottom of text and page number
  % (because it looks nicer)
  ,bottom=1in-2\baselineskip
  ,includehead
  % includefoot, but then we manually adjust the bottom margin above, in order
  % to also adjust the overall \textheight
  % also the AR examples show the page number above the classification marking
  ,includefoot
  ,footskip=3\baselineskip
  ,footnotesep=\baselineskip
  % office symbol and a one-line subject; \am@headextra adds to this for longer ones
  ,headheight=2\baselineskip
  ,headsep=2\baselineskip
  ]{geometry}
% make sure the paragraph spacing matches the linespacing
\setlength{\parskip}{\baselineskip}

% setup page headers
\RequirePackage{scrlayer-scrpage}
\setlength{\footheight}{2\baselineskip}
\clearpairofpagestyles%
\lohead[]{\RaggedRight\am@noaddresshyphens\am@officeline\hspace*{\fill}\\\am@subject}
\cofoot[]{\thepage}
\pagestyle{scrheadings}
\setkomafont{pagehead}{\normalfont}
\setkomafont{pagefoot}{\normalfont}

% Keep the office symbol 1 inch from the top (AR 25-50 2-5a) when the office symbol
% or subject needs more than one line: grow the header downward, into the text area.
\newlength{\am@headextra}
\AtEndPreamble{%
  \begingroup
    \let\am@MissingRequiredArgError\@gobbletwo
    \let\am@MissingRequiredArgWarning\@gobbletwo
    \everypar{}% allow typesetting this box before \begin{document}
    \normalfont\normalsize
    \setbox\z@=\vbox{\hsize=6.5in \RaggedRight\usekomafont{pagehead}%
      \am@noaddresshyphens
      \noindent\am@officeline\par \@tempcnta=\prevgraf
      \noindent\am@subject\par \advance\@tempcnta by \prevgraf
      \global\am@headextra=\@tempcnta\baselineskip
      \global\advance\am@headextra by -2\baselineskip}%
  \endgroup
  \ifdim\am@headextra>\z@
    \geometry{headheight=2\baselineskip+\am@headextra}%
  \else
    \setlength{\am@headextra}{0pt}%
  \fi
}


% we don't always do tables, but when we do:
\RequirePackage{booktabs}
\RequirePackage{longtable}
% for the column types that Markdown tables use
\RequirePackage{array}

% \RaggedRight is a bit more compact, but allows lots of hyphens
% reduce hyphens with a combination of \hypenpenalty and microtype
\RequirePackage{microtype}

% links stay clickable but print in black (AR 25-50 1-20)
\RequirePackage[hidelinks,breaklinks=true]{hyperref}
\ifbool{am@digsig}{\RequirePackage{digsig}}{}
% \am@digsigfield{width}{height}{name}: digsig.sty has no XeTeX support (it only logs
% a warning), so there the field is written the way hyperref writes its text fields
\newcommand{\am@digsigfield}{\digsigfield}
\ifdefined\XeTeXversion
  \renewcommand{\am@digsigfield}[3]{%
    \begingroup
    \pdfstringdef\Fld@name{#3}%
    \def\Fld@align{1}\Fld@hiddenfalse \let\Fld@calculate@code\@empty
    \setbox\pdfm@box=\hbox{\vrule width\z@ height#2\kern#1}%
    \HyField@AdvanceAnnotCount
    \leavevmode
    \@pdfm@mark{ann @sig\HyField@TheAnnotCount\space
      \dvipdfm@setdim << /Type /Annot \PDFFormExtension@Signature >>}%
    \unhbox\pdfm@box
    \HyField@AddToFields{sig}%
    \endgroup}
\fi
\urlstyle{same}

\RequirePackage{ragged2e}
\RaggedRight
% \RaggedRight allows only 2em of stretch, so a paragraph ending in a long
% unbreakable word (an email address, say) finds no acceptable break and runs
% off the margin. \emergencystretch only applies to paragraphs that fail that way.
\setlength{\emergencystretch}{3em}

% AR 25-50 allows for hyphenation (just not across pages per AR 25-50 2-5-c-3)
% and we want less hyphenation than more
\hyphenpenalty=5000
\brokenpenalty=10000
% (a later \setlist{...} replaces these settings, so keep them together)
\setlist{topsep=0pt,itemsep=0pt,parsep=\baselineskip,partopsep=0pt,endpenalty=10000}
%% from https://github.com/jschaf/army-memos/blob/master/src/memorandum-for-record.tex
\renewcommand{\theenumi}{\arabic{enumi}}\renewcommand{\labelenumi}{\theenumi.}
\renewcommand{\theenumii}{\alph{enumii}}\renewcommand{\labelenumii}{\theenumii.}
\renewcommand{\theenumiii}{\arabic{enumiii}}\renewcommand{\labelenumiii}{(\theenumiii)}
\renewcommand{\theenumiv}{\alph{enumiv}}\renewcommand{\labelenumiv}{(\theenumiv)}
% Labels: a. at 1/4 inch, (1) and (a) at 1/2 inch (AR 25-50 fig 2-1), with 1/4 inch
% after the parenthesis (1-39b(10)). A zero labelwidth lets labelsep start at the
% end of the label.
% endpenalty keeps the signature block with the last paragraph at any list level;
% page breaks before the next \item are still allowed.
\newcommand{\am@subparalayout}[1]{%
  \setlist[#1]{labelwidth=12pt,labelsep=4pt,leftmargin=0pt,itemindent=\dimexpr0.25in+16pt\relax,align=left}}
\newcommand{\am@parenlayout}[1]{%
  \setlist[#1]{labelwidth=0pt,labelsep=0.25in,leftmargin=0pt,itemindent=0.75in,align=left}}
\setlist[1]{labelwidth=12pt,labelsep=4pt,leftmargin=0pt,itemindent=16pt,align=left}
\am@subparalayout{2}
\am@parenlayout{3}
\am@parenlayout{4}

% One-paragraph memo (AR 25-50 2-4b(4)(a), fig 2-13): the text is not numbered, and
% lists start at the subparagraph level, a.
\newcommand{\oneparagraph}{%
  \renewcommand{\theenumi}{\alph{enumi}}\renewcommand{\labelenumi}{\theenumi.}%
  \renewcommand{\theenumii}{\arabic{enumii}}\renewcommand{\labelenumii}{(\theenumii)}%
  \renewcommand{\theenumiii}{\alph{enumiii}}\renewcommand{\labelenumiii}{(\theenumiii)}%
  \am@subparalayout{1}\am@parenlayout{2}\am@parenlayout{3}}

% Two spaces after periods and question marks, one after commas, colons and
% semicolons (AR 25-50 1-39b(9)). After an abbreviation, write "Mr.\ Smith" or
% "Mr.~Smith" to get a single space.
\newcommand{\am@sentencespacing}{%
  \nonfrenchspacing
  \sfcode`\:=1000 \sfcode`\;=1000 \sfcode`\,=1000
  \normalfont\normalsize
  \xspaceskip=2\fontdimen2\font\relax
}
% do not hyphenate, or break ZIP codes, in address and subject lines
\newcommand{\am@noaddresshyphens}{\hyphenpenalty=10000 \exhyphenpenalty=10000 }

% superscripts for use in unit addresses, etc.; these may need to be followed by '\ '.
% Defined late, so that a package may own the name (soul also has an \st).
\newcommand{\am@ordinals}{%
  \providecommand{\st}{\textsuperscript{st}}%
  \providecommand{\nd}{\textsuperscript{nd}}%
  \providecommand{\rd}{\textsuperscript{rd}}%
  \providecommand{\thh}{\textsuperscript{th}}%
}

% commands for error/warning messages for missing values
\newcommand{\am@MissingRequiredArgError}[2]{%
  \textcolor{red}{#2}
  \ClassError{army-memo}{%
    #1{} is a required field\MessageBreak
    press enter to continue}{}}
\newcommand{\am@MissingRequiredArgWarning}[2]{%
  \textcolor{red}{#2}%
  \ClassWarningNoLine{army-memo}{%
    #1{} is a required field\MessageBreak
    press enter to continue}}

% header info
\newcommand{\signaturedate}[1]{\def \am@signaturedate{#1}}
\signaturedate{\am@MissingRequiredArgWarning{signaturedate}{DRAFT}}
% repeat \suspensedate for more than one suspense (AR 25-50 fig 2-2)
\am@newlist{suspense}
\newcommand{\suspensedate}[1]{\am@addto{suspense}{#1}}
\newcommand{\am@do@suspense}[1]{\noindent\hspace*{\fill}\textbf{S: #1}\par}
\newcommand{\officesymbol}[1]{\def \am@officesymbol{#1}}
\officesymbol{\am@MissingRequiredArgError{officesymbol}{OFFICE SYMBOL}}
% Army record number, printed in parentheses after the office symbol (AR 25-50 2-4a(2))
\newcommand{\recordnumber}[1]{\def\am@recordnumber{#1}}\recordnumber{}
\newcommand{\am@officeline}{\am@officesymbol\ifdefempty{\am@recordnumber}{}{ (\am@recordnumber)}}
% allow replacing the logo
\newcommand{\logo}[1]{\def\am@logo{\ifstrempty{#1}{DODb1}{#1}}}\logo{}

%%%%% Memolines:-------------------------------------------------------
%
% example 1:
% nothing or just \mfr -- MEMORANDUM FOR RECORD
%
% example 2:
% \addmemoline{MEMORANDUM FOR ...} % this is hopefully what most people need most of the time
%
% example 3:
% \multimemothru{....}    % one THRU addressee prints on the MEMORANDUM THRU line; more
% \multimemothru{....}    % print below it, with hanging indents (AR 25-50 figs 2-11, 2-12).
% \addmemoline{FOR ...}   % FOR must be specified in the \addmemoline
%
% example 4:
% \multimemofor{....}     % the same for MEMORANDUM FOR, or for FOR when there is a THRU
% \multimemofor{....}     % (AR 25-50 figs 2-5 to 2-7)
%
\am@newlist{memoline}
\am@newlist{memothru}
\am@newlist{memofor}
\newcommand{\addmemoline}[1]{\am@addto{memoline}{#1}}
\newcommand{\memoline}{\addmemoline}
\newcommand{\mfr}{\addmemoline{MEMORANDUM FOR RECORD}}
\newcommand{\multimemothru}[1]{\am@addto{memothru}{#1}}
\newcommand{\multimemofor}[1]{\am@addto{memofor}{#1}}
\newcommand{\am@domemoline}[1]{\vspace{\baselineskip}\noindent{}#1\\}
\newcommand{\am@do@addressee}[1]{\noindent{}\hangindent=0.25in{}#1\\}
\newcommand{\am@do@oneaddressee}[2]{\am@domemoline{#1 #2}}
% #1 list, #2 label: one addressee on the label's line, several below it
\newcommand{\am@addressees}[2]{%
  \am@ifany{#1}{%
    \am@ifone{#1}{\am@each{#1}{\am@do@oneaddressee{#2}}}{%
      \am@domemoline{#2}%
      \vspace{\baselineskip}%
      \am@each{#1}{\am@do@addressee}}%
  }{}}

\newcommand{\am@memoline}{%
  \am@ifany{memoline}{}{\am@ifany{memofor}{}{%
    \am@ifany{memothru}{%
      \addmemoline{\am@MissingRequiredArgWarning{the FOR line after MEMORANDUM THRU}{FOR}}%
    }{\mfr}}}%
  \vspace{\baselineskip}%
  \am@addressees{memothru}{MEMORANDUM THRU}%
  \am@addressees{memofor}{\am@ifany{memothru}{FOR}{MEMORANDUM FOR}}%
  \am@each{memoline}{\am@domemoline}%
}


%%%%% ----------------------------------------------------------------

\renewcommand{\subject}[1]{\def\am@subjecttext{#1}}
\newcommand{\am@subject}{SUBJECT: \am@subjecttext}
% PDF title and author, for viewers and file searches
\newcommand{\am@pdfmetadata}{%
  \begingroup
  \let\am@MissingRequiredArgWarning\@gobbletwo
  \hypersetup{pdftitle={\am@subjecttext},pdfauthor={\am@author}}%
  \endgroup}
\subject{\am@MissingRequiredArgWarning{subject}{DRAFT}}

% top and bottom of page classification markings
% TODO should be highest of any portion marking (how to track/test)?
\newcommand{\documentmark}[1]{\def \am@documentmark{#1}}\documentmark{}

% authority line
\newcommand{\authority}[1]{\ifstrempty{#1}{\def\am@authorityline{}}{\def\am@authorityline{\uppercase{#1}:}}}
\authority{}

% signature block
\renewcommand{\author}[1]{\def \am@author{#1}}\author{}
\newcommand{\rank}[1]{\def \am@rank{#1}}\rank{}
\newcommand{\branch}[1]{\def \am@branch{#1}}\branch{}
\renewcommand{\title}[1]{\def \am@title{#1}}\title{}


% add enclosures along with a total count
% use \enclsnocount when the text already identifies the enclosures: prints only
% "Encl" or "Encls", without a count or list (AR 25-50 4-2c(4), table 4-4)
\am@newlist{encl}
\newcounter{am@encl@item}
\newbool{am@encls@nocount}
\newcommand{\enclsnocount}{\booltrue{am@encls@nocount}}
\newcommand{\addencl}[1]{\am@addto{encl}{#1}}
\newcommand{\am@do@encl}[1]{%
  \stepcounter{am@encl@item}%
  \hangindent=16pt\hangafter=1
  \strut\makebox[16pt][l]{\arabic{am@encl@item}.}#1\strut\par}
\newcommand{\am@do@oneencl}[1]{\strut#1\strut\par}
\newcommand{\am@encls}{%
  \am@ifany{encl}{%
    \am@ifone{encl}{%
      \strut Encl\strut\par
      \ifbool{am@encls@nocount}{}{\am@each{encl}{\am@do@oneencl}}%
    }{%
      \strut\ifbool{am@encls@nocount}{}{\theam@encl@count{} }Encls\strut\par
      \ifbool{am@encls@nocount}{}{\am@each{encl}{\am@do@encl}}%
    }%
  }{\strut}%
}

% Distribution and CF start on the second line below whatever is above them. The
% struts add up to exactly one \baselineskip, so no interline glue is needed.
\newcommand{\am@do}[1]{\noindent\strut#1\strut\par}
\newcommand{\am@closinghead}[1]{%
  \vskip\baselineskip\nointerlineskip
  \noindent\strut#1\strut\par\nobreak}

% use \distronextpage to print "(see next page)" and put the whole list on its own
% page (AR 25-50 fig 2-9)
\am@newlist{distro}
\newbool{am@distro@nextpage}
\newcommand{\distronextpage}{\booltrue{am@distro@nextpage}}
\newcommand{\adddistro}[1]{\am@addto{distro}{#1}}
\newcommand{\am@distro}{%
  \am@ifany{distro}{%
    \am@closinghead{DISTRIBUTION:}%
    \ifbool{am@distro@nextpage}{\am@do{(see next page)}}{%
      \am@each{distro}{\am@do}}}{}}
\newcommand{\am@distrolist}{%
  \am@ifany{distro}{%
    \am@do{DISTRIBUTION:}\am@each{distro}{\am@do}}{}}
% insert \continuedistro at the beginning of an \adddistro list in order to push it to the next page
\newcommand{\continuedistro}{\adddistro{(CONTINUED)\clearpage
    \noindent DISTRIBUTION:}}

% add cf, with an option for continuation on the next page
% use \cfwithoutencls when no CF addressee gets the enclosures (AR 25-50 2-4c(5))
\am@newlist{cf}
\newbool{am@cf@withoutencls}
\newcommand{\cfwithoutencls}{\booltrue{am@cf@withoutencls}}
\newcommand{\addcf}[1]{\am@addto{cf}{#1}}
\newcommand{\am@cf}{%
  \am@ifany{cf}{%
    \am@closinghead{CF:\ifbool{am@cf@withoutencls}{ (w/o
      \am@ifone{encl}{encl}{encls})}{}}%
    \am@each{cf}{\am@do}}{}}
% insert \continuecf at the beginning of an \addcf list in order to push it to the next page
\newcommand{\continuecf}{\addcf{(CONTINUED)\clearpage
    \noindent CF:}}


% top and bottom markings on every page, drawn at shipout from the page's top-left
% corner. (The background package nested this in its own tikzpicture, which
% XeLaTeX placed mid-page.) Plain coordinates need no extra LaTeX pass.
\newcommand{\am@classmark}[1]{%
  \put(0,0){\begin{tikzpicture}[overlay]
    \node[align=center,anchor=north,yshift=-24pt] at (0.5\paperwidth,0) {\normalfont#1};
    \node[align=center,anchor=south,yshift=36pt] at (0.5\paperwidth,-\paperheight) {\normalfont#1};
  \end{tikzpicture}}%
}

\newcommand{\am@putlogo}{%
  \begin{tikzpicture}[remember picture, overlay]%
    \node[anchor=north west,inner sep=0pt,xshift=0.5in, yshift=-0.5in]%
      at (current page.north west) {\includegraphics[width=1in]{\am@logo}};%
  \end{tikzpicture}%
}


% \dodheader alternate implementation possibility:
%    https://www.ntg.nl/maps/31/15.pdf "Exact layout with LaTeX" Siep Kroonenberg
%    uses plain tex and picture environment

\am@newlist{address}
\newcommand{\department}[1]{\def\am@department{\ifstrempty{#1}{DEPARTMENT OF THE ARMY}{\uppercase{#1}}}}\department{}
\newcommand{\address}[1]{\am@addto{address}{#1}}
\newcommand{\am@do@address}[1]{\textbf{\uppercase{#1}}\par}
\newcommand{\dodheader}{%
  \am@ifany{address}{}{%
    \address{\am@MissingRequiredArgWarning{address}{Organizational Name/Title}}}%
  \thispagestyle{plain}%
  \begingroup
  \begin{tikzpicture}[remember picture, overlay]%
    \node[anchor=north,inner sep=0pt,yshift=-0.625in] at (current page.north) {%
      \parbox{\textwidth}{\centering\setlength{\parskip}{0pt}\sffamily
        \fontsize{10pt}{10pt}\selectfont\textbf{\am@department}\par
        \fontsize{8pt}{10pt}\selectfont
        \am@each{address}{\am@do@address}}%
    };%%
  \end{tikzpicture}%%
  \par%there must be a \par here, or things break!
  \vspace{-2\baselineskip}
  \vspace{-\am@headextra}
  \am@noaddresshyphens
  % suspense dates end two lines above the memorandum date
  \am@ifany{suspense}{%
    \begingroup
    \setlength{\parskip}{0pt}%
    \vspace{-\value{am@suspense@count}\baselineskip}%
    \am@each{suspense}{\am@do@suspense}%
    \endgroup}{}
  \noindent\am@officeline\hspace*{\fill}\am@signaturedate\\
  \am@memoline
  \vspace{\baselineskip}
  \noindent\am@subject
  \par
  \endgroup
}
