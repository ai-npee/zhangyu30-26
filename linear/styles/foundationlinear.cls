\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{foundationlinear}[2026/12/18 R3, continuous Foundation Linear Algebra print proof]
\LoadClass[UTF8,10pt,twoside,openany,scheme=plain,fontset=none]{ctexbook}
% 185 × 260 mm is the confirmed finished size, not the scan's PDF MediaBox.
\RequirePackage[paperwidth=185mm,paperheight=260mm,inner=18.5mm,outer=14.55mm,top=17.2mm,bottom=14.0mm,headheight=0pt,headsep=0pt,footskip=0pt]{geometry}
\RequirePackage{fontspec,amsmath,unicode-math,tikz,xcolor,hyperref,refcount}
\usetikzlibrary{arrows.meta,calc,positioning,shapes,backgrounds,fit,matrix}
\hypersetup{unicode,colorlinks,linkcolor=black,pdftitle={考研数学基础30讲·线性代数分册：原印1--11校样 R3}}
\pagestyle{empty}
\setlength\parindent{6.65mm}
\setlength\parskip{0pt}
\setlength\arraycolsep{2.6pt}
\renewcommand{\arraystretch}{.93}
\setlength\abovedisplayskip{3pt}
\setlength\belowdisplayskip{3pt}

\newcounter{booklecture}
\newcounter{booksection}
\newcounter{booksubsection}
\newcounter{bookexample}
\newcounter{bookclause}
\newcounter{bookequation}
\newcounter{bookcallout}
\newif\ifbookopening
\newcommand{\booktitletext}{}
\RequirePackage{foundationlinearstyles}
\AtBeginDocument{\bookbodyfont\raggedbottom}

\newcommand{\bookproofpage}[5]{%
  \clearpage
  \setcounter{page}{#1}%
  \setcounter{booklecture}{#2}%
  \setcounter{booksection}{#3}%
  \setcounter{bookexample}{#4}%
  \setcounter{bookclause}{0}%
  \setcounter{bookequation}{0}%
  \def\booktitletext{#5}%
  \ifnum#1=1\relax\bookopeningtrue\else\bookopeningfalse\fi
}
\newcount\bookfilenumber
\newcommand{\bookinput}[2]{%
  \bookfilenumber=#1\relax
  \ifnum\bookfilenumber<1\relax
    \ClassError{foundationlinear}{Invalid first printed page #1}{Use a positive printed page number.}%
  \else\ifnum\bookfilenumber>#2\relax
    \ClassError{foundationlinear}{Inverted page range #1--#2}{Use a closed increasing range.}%
  \else
    \loop
      \edef\bookpagename{pages/pages-\ifnum\bookfilenumber<100 0\fi\ifnum\bookfilenumber<10 0\fi\number\bookfilenumber.tex}%
      \IfFileExists{\bookpagename}{\input{\bookpagename}}{\ClassError{foundationlinear}{Missing file \bookpagename}{Expected editable source file in this continuous batch.}}%
    \ifnum\bookfilenumber<#2\relax
       \advance\bookfilenumber by 1
    \repeat
  \fi\fi
}
\endinput