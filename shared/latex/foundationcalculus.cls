\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{foundationcalculus}[2026/12/19 Native calculus r3 badge proof]
\ifdefined\BookFallbackFonts
  \LoadClass[UTF8,fontset=none,heading=false,twoside,zihao=-4]{ctexart}
\else
  \LoadClass[UTF8,fontset=windows,heading=false,twoside,zihao=-4]{ctexart}
\fi
\RequirePackage{geometry}
\geometry{paperwidth=185mm,paperheight=260mm,inner=19mm,outer=16mm,top=17.4mm,bottom=13.7mm,noheadfoot}
\RequirePackage{amsmath,fontspec,graphicx,tabularx,array,colortbl,tikz,tcolorbox,xcolor,unicode-math}
\RequirePackage{arydshln}
\usetikzlibrary{calc,arrows.meta,positioning,backgrounds,shadings,shapes.misc}
\tcbuselibrary{skins,breakable}
\RequirePackage{hyperref,bookmark}
\hypersetup{unicode=true,hidelinks,pdfauthor={张宇 主编},pdftitle={考研数学基础30讲·高等数学分册　首讲样稿}}
\ifdefined\BookFallbackFonts
  \setmainfont{texgyretermes-regular.otf}[BoldFont=texgyretermes-bold.otf,ItalicFont=texgyretermes-italic.otf,BoldItalicFont=texgyretermes-bolditalic.otf]
  \providecommand\BookProofMathFace{texgyretermes-math.otf}
  \setCJKmainfont{FandolSong-Regular.otf}[BoldFont=FandolHei-Regular.otf]
  \newCJKfontfamily\bookkai[AutoFakeBold=1.6]{FandolKai-Regular.otf}
  \newCJKfontfamily\booknotefang[BoldFont=FandolHei-Bold.otf]{FandolFang-Regular.otf}
  \setCJKsansfont{FandolHei-Regular.otf}
  \newCJKfontfamily\bookhei{FandolHei-Regular.otf}
  \newCJKfontfamily\bookexamfont[FakeStretch=.93]{FandolHei-Regular.otf}
\else
  \setmainfont{TeX Gyre Termes}
  \providecommand\BookProofMathFace{TeX Gyre Termes Math}
  \setCJKmainfont[BoldFont=SimHei]{SimSun}
  \newCJKfontfamily\bookkai[AutoFakeBold=1.6]{KaiTi}
  \newCJKfontfamily\booknotefang[BoldFont=SimHei]{FangSong}
  \newCJKfontfamily\bookhei{SimHei}
  \newCJKfontfamily\bookexamfont[FakeStretch=.93]{SimHei}
\fi
\setmathfont{\BookProofMathFace}
\definecolor{bookblue}{HTML}{066AF1}
\definecolor{bookteal}{HTML}{107DB4}
\definecolor{bookline}{HTML}{47A5C4}
\definecolor{bookpaper}{HTML}{CBEDF0}
\definecolor{bookfaint}{HTML}{ECF7F7}
\definecolor{booknotefill}{HTML}{BBE6EB}
\definecolor{bookmapwash}{HTML}{D6EDF0}
\definecolor{bookink}{HTML}{235265}
\pagestyle{empty}
\setlength{\parindent}{2em}\setlength{\parskip}{0pt}\raggedbottom
\linespread{1}
\AtBeginDocument{\fontsize{10.15bp}{15.5bp}\selectfont\setlength{\abovedisplayskip}{3pt}\setlength{\belowdisplayskip}{3pt}\setlength{\abovedisplayshortskip}{2pt}\setlength{\belowdisplayshortskip}{2pt}}
\newcommand\BookRunningTitle{考研数学基础30讲 · 高等数学分册}
\newcommand\BookChapterTitle{}
\newif\ifbookfirst\bookfirstfalse
\newcounter{booklecture}\newcounter{bookexample}[booklecture]\newcounter{bookfigure}[booklecture]
\newcounter{bookgoal}\newcounter{booksubheading}[booklecture]\newcounter{bookminor}[booksubheading]
\newcounter{bookeq}[bookexample]\newcounter{bookmethod}\newcounter{bookgraphgroup}
\renewcommand\thebookexample{\arabic{booklecture}.\arabic{bookexample}}
\renewcommand\thebookfigure{\arabic{booklecture}-\arabic{bookfigure}}
\ifdefined\BookFallbackFonts
 \newfontfamily\bookcircfamily{DejaVuSans.ttf}
\else
 \newfontfamily\bookcircfamily{Segoe UI Symbol}
\fi
\newcommand\BookCirc[1]{{\bookcircfamily\char\numexpr"245F+#1\relax}}
\newcommand\BookHand[1]{{\color{bookteal}\bookkai #1}}
\newcommand\BookSmallHand[1]{{\color{bookteal}\bookkai\fontsize{7.2bp}{8.6bp}\selectfont #1}}
\newcommand\BookStar{\tikz[x=1mm,y=1mm,baseline=-.42mm]{\fill[bookblue] (90:1.19)--(126:.47)--(162:1.19)--(198:.47)--(234:1.19)--(270:.47)--(306:1.19)--(342:.47)--(18:1.19)--(54:.47)--cycle;}}
\newcommand\BookLocalHead[2]{\begin{tikzpicture}[overlay,remember picture,x=1mm,y=1mm]
\ifnum#1=1
\begin{scope}[shift={([xshift=-15.8mm,yshift=-14.2mm]current page.north east)}]
\node[anchor=east,text=bookteal,inner sep=0pt,font=\bookkai\bfseries\fontsize{10.1bp}{11bp}\selectfont](t)at(-4.4,0){#2};
\begin{scope}[on background layer]\shade[rounded corners=2.4mm,left color=white,right color=bookpaper] ([xshift=-2mm,yshift=-.55mm]t.south west)rectangle([xshift=4.4mm,yshift=.5mm]t.north east);\end{scope}
\end{scope}
\else
\begin{scope}[shift={([xshift=16.2mm,yshift=-14.2mm]current page.north west)}]
\node[anchor=west,text=bookteal,inner sep=0pt,font=\bookkai\bfseries\fontsize{10.1bp}{11bp}\selectfont](t)at(4.6,0){#2};
\begin{scope}[on background layer]\shade[rounded corners=2.4mm,left color=bookpaper,right color=white] ([xshift=-4.6mm,yshift=-.62mm]t.south west)rectangle([xshift=2.7mm,yshift=.56mm]t.north east);\end{scope}
\end{scope}\fi\end{tikzpicture}}
\newcommand\BookLocalFolio[2]{\begin{tikzpicture}[remember picture,overlay,x=1mm,y=1mm]
\ifnum#1=1\coordinate(h)at([xshift=-15.2mm,yshift=10.3mm]current page.south east);\else\coordinate(h)at([xshift=15.8mm,yshift=10.3mm]current page.south west);\fi
\begin{scope}[shift={(h)}]
\ifnum#1=1\shade[rounded corners=2.4mm,left color=white,right color=bookpaper](-7.9,-2.3)rectangle(0,2.3);\else
\shade[rounded corners=2.4mm,left color=bookpaper,right color=white](0,-2.3)rectangle(7.9,2.3);\fi
\node[inner sep=0pt,text=bookteal,font=\sffamily\bfseries\fontsize{8.8bp}{9bp}\selectfont]at(\ifnum#1=1-4.3\else4.7\fi,-.08){#2};\end{scope}\end{tikzpicture}}
\newcommand\BookRunHead[2]{\BookLocalHead{#1}{#2}}
\newcommand\BookFolio[2]{\BookLocalFolio{#1}{#2}}
\AddToHook{shipout/foreground}[calculus/pageart]{%
 \ifZYBOneBody
 \ifdefined\ZYThirtyRenderPageChrome
   \begingroup\color{ZYThirtyHeaderInk}%
   \ifbookfirst
      \ZYThirtyRenderPageChrome{1}{\arabic{booklecture}}{\BookChapterTitle}{\arabic{page}}%
   \else
      \ZYThirtyRenderPageChrome{0}{\arabic{booklecture}}{\BookChapterTitle}{\arabic{page}}%
   \fi\endgroup
 \else
 \ifodd\value{page}
 \ifbookfirst\else\BookRunHead{1}{第\arabic{booklecture}讲\quad\BookChapterTitle}\fi\BookFolio{1}{\thepage}%
 \else
 \ifbookfirst\else\BookRunHead{0}{\BookRunningTitle}\fi\BookFolio{0}{\thepage}%
 \fi\fi\fi}
\newcommand\BookProofTurn{\par\clearpage\global\bookfirstfalse}
\newcommand\BookProofPacing{\fontsize{10.08bp}{18.65bp}\selectfont\setlength\parskip{1.36mm}\setlength\smallskipamount{6.75pt}}
\newcommand\BookLocalLecturePortrait[2]{\begin{tikzpicture}[baseline=(title.base),x=1mm,y=1mm]
\shade[top color=bookpaper,bottom color=bookline!55!white] (0,-5.65) rectangle (29.7,8.5);
\fill[white,rounded corners=.6mm](2,-4.0)rectangle(28.0,6.75);
\fill[bookline!50!bookblue,rounded corners=.5mm](-1,-6.8)rectangle(3.4,9.65);
\fill[bookblue!83!bookteal](-.25,-8.0)rectangle(2.55,-6.65);
\fill[bookblue!83!bookteal](-.25,9.6)rectangle(2.55,10.85);
\fill[bookteal](29.35,-5.9)rectangle(30.12,8.77);
\node[text=bookteal,font=\bookkai\fontsize{18.8bp}{20bp}\selectfont] at(15.95,1.28){#1};
\node[anchor=west,inner sep=0pt,text=bookteal,font=\bookkai\fontsize{16.7bp}{18.5bp}\selectfont](title)at(33.8,1.25){#2};
\end{tikzpicture}}
\newcommand\BookLecturePortrait[2]{\BookLocalLecturePortrait{#1}{#2}}
\newcommand\BookLecture[2]{\global\bookfirsttrue\refstepcounter{booklecture}\gdef\BookChapterTitle{#1}\label{#2}%
\bookmark[level=0,dest=\@currentHref]{第\arabic{booklecture}讲　#1}%
\ifdefined\ZYThirtyRenderPageChrome
  \AddToHookNext{shipout/foreground}{\ZYLectureHeading{\arabic{booklecture}}{#1}}%
  \par\vspace*{42.65mm}%
\else
  \par\vspace*{12.6mm}\noindent\hspace*{36.2mm}\BookLecturePortrait{第\textit{\arabic{booklecture}}讲}{#1}\par\vspace{10.9mm}%
\fi}
\newcommand\BookGoalsBegin{\setcounter{bookgoal}{0}}
\newcommand\BookGoal[1]{\refstepcounter{bookgoal}\BookCirc{\value{bookgoal}}#1\par}
\newcommand\BookExam[4]{\par\noindent{\arrayrulecolor{bookline!71!white}\setlength{\dashlinedash}{.36mm}\setlength{\dashlinegap}{.30mm}\setlength\tabcolsep{1.15mm}\renewcommand\arraystretch{1.060}
\bookexamfont\fontsize{9.0bp}{17.6bp}\selectfont
\renewcommand{\tabularxcolumn}[1]{m{##1}}\begin{tabularx}{\dimexpr\linewidth-2.2pt\relax}{|>{\centering\arraybackslash\columncolor{bookfaint}\color{bookteal}\bookhei}m{12.7mm}:>{\raggedright\arraybackslash}X|}\hline
考题&#1\\\hdashline 题型&#2\\\hdashline 目标&\BookGoalsBegin #3\\\hdashline 重难点&#4\\\hline
\end{tabularx}}\par}
\newenvironment{bookstructure}{}{}
% Shared column bands now come from zhangyu30.
\newcommand\BookMainHeading[2]{\par\refstepcounter{booksubheading}\label{#2}\noindent\begin{tikzpicture}[baseline=(h.base)]
\node[anchor=base west,fill=bookfaint,draw=bookline,rounded corners=.55mm,text=bookteal,font=\bookhei\fontsize{11.6bp}{13bp}\selectfont,inner ysep=.68mm,inner xsep=1.20mm](h)at(5.25mm,0){#1};
\node[anchor=east,fill=bookblue,text=white,inner xsep=.75mm,inner ysep=.6mm,minimum width=5.8mm,font=\bookkai\fontsize{12.1bp}{14bp}\selectfont] (s)at([xshift=.1mm]h.west){\chinese{booksubheading}};
\fill[bookblue](s.south west)--++(0,-.70mm)--(s.south)--([yshift=-.70mm]s.south east)--(s.south east)--cycle;
\end{tikzpicture}\par}
\newcommand\BookMinorHeading[2]{\par\refstepcounter{bookminor}\label{#2}\indent\tikz[baseline=(h.base)]{\node[rounded corners=1.65mm,fill=bookblue,text=white,inner xsep=1.6mm,inner ysep=.41mm,font=\bookhei\fontsize{9.6bp}{11bp}\selectfont](h){\hspace{1.75mm}#1};\node[draw=bookline,rotate=45,fill=bookfaint,inner sep=.88mm,rounded corners=.18mm]at(h.west){\rotatebox{-45}{\color{bookteal}\sffamily\bfseries\fontsize{7.6bp}{8bp}\selectfont\arabic{bookminor}}};}\par}
% All examples and solutions are streaming: one owner can span neighbouring leaf inputs.
\newcommand\BookOpenIcon{\tikz[x=1mm,y=1mm,baseline=-.87mm]{\fill[white,rounded corners=.49mm](0,-1.52)rectangle(4.34,2.08);\fill[bookblue,rounded corners=.12mm](.47,-1.02)rectangle(3.87,1.56);\draw[white,line width=.15mm] (.84,1.20)--(1.94,.96)--(1.94,-.75)--(.84,-.54)--cycle (2.28,.96)--(3.45,1.20)--(3.45,-.54)--(2.28,-.75)--cycle;\draw[white,line width=.12mm](2.11,1.27)--(2.11,-.81);}}
\newcommand\BookLocalExampleBadge[1]{\tikz[baseline=(h.base)]{\node[text=white,inner xsep=1.12mm,inner ysep=.56mm,font=\fontsize{9.8bp}{11bp}\selectfont](h){\BookOpenIcon\,例\,#1\hspace{1.15mm}};\begin{scope}[on background layer]\fill[bookblue,rounded corners=2.25mm](h.south west)rectangle(h.north east);\fill[bookblue,rounded corners=.68mm](h.south west)rectangle([xshift=6mm]h.north west);\end{scope}}}
\newcommand\BookExampleBadge[1]{\BookLocalExampleBadge{#1}}
\newcommand\BookLocalSolutionBadge{\tikz[baseline=(s.base)]{\node[fill=bookblue,text=white,rounded corners=.47mm,inner xsep=.83mm,inner ysep=.62mm,font=\bookkai\fontsize{10.2bp}{11bp}\selectfont](s){解};\fill[bookblue](s.south west)--++(0,-.92mm)--(s.south)--([yshift=-.92mm]s.south east)--(s.south east)--cycle;}}
\newcommand\BookSolutionBadge{\BookLocalSolutionBadge}
\newenvironment{bookexample}[2][]{\par\refstepcounter{bookexample}\label{#2}\bookmark[level=2,dest=\@currentHref]{例\thebookexample}\indent\if\relax\detokenize{#1}\relax\else\BookStar\,\fi
\BookExampleBadge{\thebookexample}\nobreak\hspace{.5em}\ignorespaces}{\par}
\newenvironment{booksolution}{\par\smallskip\indent\BookSolutionBadge\nobreak\hspace{.38em}\ignorespaces}{\par}
\newcommand\BookIcon[1]{\begingroup\begin{tikzpicture}[baseline=-.54mm,x=1mm,y=1mm,color=bookteal,line width=.29mm,line cap=round,line join=round]
\ifcase#1\or\draw(1.36,.63)circle(.61);\draw(.94,.18)--(.20,-.61);\or
\draw(.13,.39)--(.87,1.14)--(1.72,1.01)--(2.12,-.21)--(1.52,-.79)--(.55,-.42)--cycle;\fill(1.04,.39)circle(.20);
\or\begin{scope}[rotate=36]\draw[rounded corners=.32mm](-.60,-.33)rectangle(.64,.33);\draw[rounded corners=.32mm](.39,-.33)rectangle(1.70,.33);\end{scope}\fi\end{tikzpicture}\endgroup}
\newcommand\BookLocalRoleBadge[2]{\tikz[baseline=(r.base)]{\node[draw=bookline,fill=white,rounded corners=2mm,line width=.21mm,inner xsep=1.03mm,inner ysep=.26mm,text=bookteal,font=\bookhei\fontsize{8.7bp}{10bp}\selectfont](r){\BookIcon{#1}\,#2};}}
\newcommand\BookRoleBadge[2]{\BookLocalRoleBadge{#1}{#2}}
\newcommand\BookRole[3]{\par\smallskip\indent\BookRoleBadge{#1}{#2}\nobreak\hspace{.4em}{\bookkai #3}\par}
\newcommand\BookAnalysis[1]{\BookRole{1}{分析}{#1}}
\newcommand\BookMethod[1]{\BookRole{2}{方法总结}{#1}}
\newcommand\BookFormula[1]{\BookRole{3}{公式}{#1}}
\newcommand\BookLocalNoteBadge{\tikz[baseline=(t.base)]{\node[fill=bookblue,text=white,rounded corners=.4mm,inner xsep=.86mm,inner ysep=.33mm,font=\bookkai\fontsize{10.0bp}{10.2bp}\selectfont](t){注};\draw[bookteal,line width=.19mm]([xshift=-.43mm,yshift=1.5mm]t.south west)--([xshift=-.43mm,yshift=-.30mm]t.south west)--([yshift=-.40mm]t.south)--([xshift=.43mm,yshift=-.30mm]t.south east)--([xshift=.43mm,yshift=1.5mm]t.south east);}}
\newcommand\BookNoteBadge{\BookLocalNoteBadge}
\newcommand\BookNoteFont{\booknotefang\fontsize{9.92bp}{19.7bp}\selectfont}
\newenvironment{booknote}[1][]{\begin{tcolorbox}[enhanced,breakable,colback=booknotefill,colframe=bookline,boxrule=.28mm,arc=1.68mm,left=1.65mm,right=1.65mm,top=2.0mm,bottom=2.05mm,boxsep=0pt,before skip=2.1mm,after skip=2.1mm,#1]\BookNoteFont\setlength\parindent{2em}\indent\BookNoteBadge\,\ignorespaces}{\end{tcolorbox}}
\newcommand\BookFigOwner[2]{\refstepcounter{bookfigure}\label{#1}\par\centerline{\hspace{5.5mm}\bookhei\fontsize{9bp}{10bp}\selectfont 图\,\thebookfigure}\par}
\newcommand\BookGraphIndex{\refstepcounter{bookgraphgroup}\BookSmallHand{\BookCirc{\value{bookgraphgroup}}}}
\newcommand\BookBlueBox[1]{\begingroup\setlength\fboxsep{.3mm}\setlength\fboxrule{.18mm}\fcolorbox{bookline}{white}{#1}\endgroup}
\newcommand\BookEq[2]{\par\refstepcounter{bookeq}\label{#1}\noindent\makebox[0pt][l]{\makebox[\linewidth][r]{\BookCirc{\value{bookeq}}}}\makebox[\linewidth][c]{$\displaystyle #2$}\par}
\newcommand\BookEqRef[1]{\hyperref[#1]{\BookCirc{\getrefnumber{#1}}}}
\newcommand\BookBlank[1][3.15em]{\rule{#1}{.27pt}}

\newcommand\BookMarkedRef[2]{\tikz[baseline=(s.base)]{\node[inner sep=.3mm,draw=bookline,line width=.18mm](s){#1};\node[overlay,anchor=north,inner sep=0pt,text=bookteal,font=\fontsize{6.4bp}{7bp}\selectfont]at(s.south){\BookEqRef{#2}};}}
% Optional production shared renderers. Local counters and page glue are unchanged.
\ifdefined\BookSharedStyleRoot
  \edef\ZhangyuStyleRoot{\BookSharedStyleRoot}
  \RequirePackage[calculus]{zhangyu30}
  \input{\ZhangyuStyleRoot/adapters/30-visual-common.tex}
  \renewcommand\BookExampleBadge[1]{{\color{white}\ZYExampleBadge{#1}}}
  \def\ZYThirtyExampleMin{18.65}
  \renewcommand\BookSolutionBadge{\ZYRoleBadge{solution}}
  \renewcommand\BookNoteBadge{{\color{white}\ZYRoleBadge{note}}}
  \renewcommand\BookRoleBadge[2]{{\color{ZYThirtyRoleInk}\ifcase#1\or\ZYRoleBadge{analysis}\or\ZYRoleBadge{method}\or\ZYRoleBadge{formula}\fi}}
  \renewcommand\BookStar{\ZYThirtyExampleStar}
\fi
\input{assets/badge-adapter-r3}
\endinput
