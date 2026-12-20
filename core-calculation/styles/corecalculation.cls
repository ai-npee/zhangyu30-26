\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{corecalculation}[2026/12/20 Independent printed Core Calculation book]
\PassOptionsToPackage{hypertexnames=false}{hyperref}
\newif\ifZYBOneBody
\LoadClass{foundationcalculus}
\RemoveFromHook{shipout/foreground}[calculus/pageart]
\hypersetup{hidelinks,pdftitle={张宇基础30讲·核心计算通关讲义分册},pdfauthor={张宇 主编；高昆轮 副主编}}
\newif\ifCorePrinted
\newcommand\CoreRunningTitle{核心计算通关讲义}
\AddToHook{shipout/foreground}[core/pageart]{\ifCorePrinted
 \ifodd\value{page}
  \ifnum\value{page}>1\BookLocalHead{1}{\CoreRunningTitle}\fi
  \BookLocalFolio{1}{\thepage}%
 \else \BookLocalHead{0}{\CoreRunningTitle}\BookLocalFolio{0}{\thepage}\fi\fi}
\newcommand\CorePace[1]{\fontsize{10.08bp}{#1bp}\selectfont
 \setlength\parindent{2em}\setlength\parskip{.25mm}%
 \setlength\abovedisplayskip{2.3pt}\setlength\belowdisplayskip{2.3pt}%
 \setlength\abovedisplayshortskip{1.1pt}\setlength\belowdisplayshortskip{1.1pt}%
 \thinmuskip=2.05mu\medmuskip=2.15mu plus .5mu\thickmuskip=2.90mu plus .5mu}
\newcommand\CorePage[3]{\ifnum\value{page}=#1\relax\else
 \PackageError{corecalculation}{Unexpected printed folio #1 (actual \thepage)}{An editable original leaf must stay one physical page.}\fi
 \global\CorePrintedtrue\gdef\CoreGapRatio{1}\CorePace{#2}\phantomsection\label{core-page-#1}\par\vspace*{#3mm}}
\newcommand\CoreTurn{\par\clearpage}

% Two original blue outline weights, one visual asset. Both keep the glyphs selectable.
\IfFontExistsTF{SimHei}{\newCJKfontfamily\CoreHeadingFont[AutoFakeBold=1.92]{SimHei}}{%
 \newCJKfontfamily\CoreHeadingFont{FandolHei-Bold.otf}}
\newcommand\CoreAnswerBadge{\tikz[x=1mm,y=1mm,baseline=(sol.base)]{%
 \path[fill=bookblue](-2.60,-2.40)--(0,-1.18)--(2.60,-2.40)
  --(2.60,2.79)arc[start angle=0,end angle=90,radius=.54]
  --(-2.06,3.33)arc[start angle=90,end angle=180,radius=.54]--cycle;
 \node[inner sep=0pt,outer sep=0pt,text=white,
  font=\bookkai\fontsize{9.75bp}{10.2bp}\selectfont](sol)at(0,.60){解};}}
\AtBeginDocument{\renewcommand\BookSolutionBadge{\CoreAnswerBadge}}
\newcommand\CoreScroll[1]{\par\noindent\makebox[\linewidth][c]{%
 \begin{tikzpicture}[x=1mm,y=1mm]
 \shade[top color=bookpaper,bottom color=bookline!55!white](0,0)rectangle(83.6,15.6);
 \fill[white](3.2,1.62)rectangle(80.4,13.98);
 \foreach \x in {0,78.7}{%
  \fill[bookblue,rounded corners=.78mm](\x,-1.08)rectangle++(5.05,17.95);
  \fill[bookblue!83!bookteal,rounded corners=.32mm]({\x+1.03},-2.29)rectangle++(3.07,1.42);
  \fill[bookblue!83!bookteal,rounded corners=.32mm]({\x+1.03},16.55)rectangle++(3.07,1.42);}
 \node[font=\CoreHeadingFont\fontsize{21.2bp}{23bp}\selectfont,text=bookblue]at(41.8,7.95){#1};
 \end{tikzpicture}}\par}
\endinput

