\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{zyprobability}[2026/12/18 Probability foundation native proof r2]
\LoadClass[UTF8,openany,fontset=windows,zihao=5]{ctexbook}
\RequirePackage[paperwidth=185mm,paperheight=260mm,left=20.3mm,right=12.45mm,top=22.5mm,bottom=9.5mm,headheight=0pt,headsep=0pt,footskip=0pt]{geometry}
\setlength\evensidemargin{\dimexpr\oddsidemargin-4.05mm\relax}
\RequirePackage{fontspec,unicode-math,tikz,enumitem,tcolorbox,hyperref,bookmark}
\usetikzlibrary{calc,arrows.meta,backgrounds,shapes.geometric}
\tcbuselibrary{breakable,skins}
\setmainfont{Times New Roman}
\setmathfont{TeX Gyre Termes Math}
\newCJKfontfamily\bookbrush[FakeBold=1.20]{KaiTi}
\newfontfamily\booklatinbadge{Arial}
% The note and analysis body use Fangsong; the source's blue handwritten comments stay in KaiTi.
\IfFontExistsTF{STFangsong}{\newCJKfontfamily\bookremark{STFangsong}}{\newCJKfontfamily\bookremark{FangSong}}
\xeCJKsetup{PunctStyle=kaiming,CJKecglue=\hskip .09em plus .045em minus .035em,CJKglue=\hskip 0pt plus .055em minus .012em}
\definecolor{pressblue}{HTML}{0777CF}
\definecolor{badgeblue}{HTML}{0460EF}
\definecolor{aqua}{HTML}{90D0ED}
\definecolor{bandwash}{HTML}{8BD4EA}
\definecolor{wash}{HTML}{74CDEB}
\definecolor{annotblue}{HTML}{087DC9}
\definecolor{ruleblue}{HTML}{148DCE}
\hypersetup{unicode,bookmarksopen,bookmarksnumbered=false,hidelinks,pdftitle={考研数学基础30讲·概率论与数理统计分册（印张样稿 r2）}}
\pagestyle{empty}\raggedbottom
\linespread{1}\setlength\parindent{2em}\setlength\parskip{0pt}
\newcommand{\bookbody}[2]{\fontsize{#1bp}{#2bp}\selectfont\setlength\parindent{2em}}
\newcommand{\booknormal}{\bookbody{9.88}{18.6}\setlength\abovedisplayskip{2.5pt}\setlength\belowdisplayskip{2.5pt}\setlength\abovedisplayshortskip{2.3pt}\setlength\belowdisplayshortskip{2.3pt}}
\newcommand{\bookterm}[1]{{\heiti #1}}
\newcommand{\bookannotation}[1]{{\color{annotblue}\bookbrush\fontsize{8.1bp}{10.2bp}\selectfont #1}}
\newenvironment{bookblueaside}{\par\begingroup\color{annotblue}\bookbrush\bookbody{8.1}{10.0}\noindent\ignorespaces}{\par\endgroup}
\newcommand{\bookwordanchor}[2]{\tikz[remember picture,baseline=(#1.base)]\node[inner sep=0pt,outer sep=0pt](#1){#2};}
\newcommand{\bookwordmark}[2]{\tikz[remember picture,baseline=(#1.base)]{%
 \node[inner sep=0pt,outer sep=0pt](#1){#2};%
 \begin{scope}[overlay]\draw[annotblue,line width=.4pt]([yshift=-.4mm]#1.south west)--([yshift=-.4mm]#1.south east);\end{scope}}}
\newcommand{\booklinkaside}[5]{\tikz[remember picture,overlay,baseline]{%
 \coordinate(dest)at([xshift=#2,yshift=#3]#1);%
 \draw[annotblue,line width=.45pt,-{Straight Barb[length=.95mm]}](#1) to[bend left=#4](dest);%
 \node[anchor=west,inner xsep=.8mm,inner ysep=0]at(dest){\bookannotation{#5}};}}
\newcommand{\bookvisualaside}[1]{\unskip\nobreak\vadjust{\vbox to 0pt{\hbox{#1}\vss}}}
\newcommand{\bookbooktitle}{考研数学基础30讲·概率论与数理统计分册}
\newcounter{booklecture}\newcounter{bookconcept}\newcounter{booksection}
\newcounter{bookdemo}\newcounter{bookexample}[booklecture]\newcounter{mapcue}
\newcommand{\booklecturetitle}{}
\newcommand{\booklecture}[1]{\refstepcounter{booklecture}\renewcommand\booklecturetitle{#1}\pdfbookmark[0]{第\arabic{booklecture}讲\space #1}{firstlecture}\label{lectureone}}
\newcommand{\booklecturenumber}{第{\booklatinbadge\itshape\arabic{booklecture}}讲}
\newcommand{\booktitleband}[1]{\tikz[baseline=(t.base)]{%
 \shade[left color=bandwash,right color=white,rounded corners=2.72mm] (0,-1.20mm) rectangle (81.4mm,4.22mm);%
 \node[anchor=base west,inner sep=0pt,color=pressblue,font=\bookbrush\fontsize{10.6bp}{11bp}\selectfont](t) at (5.15mm,.18mm){#1};}}
\newcommand{\bookrightband}[1]{\tikz[baseline=(t.base)]{%
 \shade[left color=white,right color=bandwash,rounded corners=2.73mm] (0,-1.17mm) rectangle (46.7mm,4.20mm);%
 \node[anchor=base east,inner sep=0pt,color=pressblue,font=\bookbrush\fontsize{10.6bp}{11bp}\selectfont](t) at (41.1mm,.18mm){#1};}}
\newcommand{\bookprintchrome}{\begin{tikzpicture}[remember picture,overlay]
 \ifnum\value{page}>1
  \ifodd\value{page}
   \node[anchor=north east,inner sep=0] at ([xshift=-12.45mm,yshift=-12.15mm]current page.north east){\bookrightband{\booklecturenumber\hspace{.9em}\booklecturetitle}};
  \else
   \node[anchor=north west,inner sep=0] at ([xshift=16.2mm,yshift=-11.65mm]current page.north west){\booktitleband{\bookbooktitle}};
  \fi
 \fi
 \ifodd\value{page}
  \begin{scope}[shift={([xshift=-16.1mm,yshift=10.5mm]current page.south east)}]
  \shade[left color=white,right color=bandwash,rounded corners=2.35mm] (-3.15mm,-2.43mm)rectangle(3.75mm,2.43mm);
 \else
  \begin{scope}[shift={([xshift=20mm,yshift=9.6mm]current page.south west)}]
  \shade[left color=bandwash,right color=white,rounded corners=2.35mm] (-3.75mm,-2.43mm)rectangle(4.25mm,2.43mm);
 \fi
 \node[text=pressblue,font=\booklatinbadge\bfseries\fontsize{8.75bp}{9bp}\selectfont] at(0,0){\thepage};\end{scope}
\end{tikzpicture}}
\AddToHook{shipout/foreground}{\bookprintchrome}
\newcommand{\booksection}[1]{\refstepcounter{booksection}\par\noindent\tikz[baseline=(t.base)]{%
 \node[draw=pressblue,fill=wash,rounded corners=.55mm,text=pressblue,inner xsep=2.0mm,inner ysep=1.15mm,minimum height=5.9mm,
 font=\heiti\fontsize{11.4bp}{12bp}\selectfont](t){\hspace{4.3mm}#1};
 \path[fill=badgeblue] ([xshift=-.18mm,yshift=.47mm]t.north west)--++(5.45mm,0)--([xshift=5.27mm,yshift=-.75mm]t.south west)--([xshift=2.54mm,yshift=-.25mm]t.south west)--([xshift=-.18mm,yshift=-.78mm]t.south west)--cycle;
 \node[text=white,inner sep=0pt,font=\songti\fontsize{10.35bp}{10.5bp}\selectfont]at([xshift=2.5mm]t.west){\chinese{booksection}};}\par}
\newcommand{\bookconcept}[3][]{\refstepcounter{bookconcept}\phantomsection\label{#2}\par\indent\tikz[baseline=(t.base)]{%
 \node[fill=badgeblue,rounded corners=1.75mm,minimum height=4.85mm,inner xsep=1.30mm,inner ysep=.70mm,text=white,
 font=\songti\fontsize{10.5bp}{11.2bp}\selectfont](t){\hspace{3.3mm}\hyperref[map#2]{#3}};
 \node[diamond,rounded corners=.65pt,fill=aqua,draw=pressblue,line width=.34pt,minimum size=5.15mm,inner sep=0pt,text=pressblue,font=\booklatinbadge\bfseries\fontsize{8.7bp}{9bp}\selectfont] at ([xshift=1.9mm]t.west){\arabic{bookconcept}};
 \if\relax\detokenize{#1}\relax\else
  \begin{scope}[overlay]\draw[annotblue,-{Straight Barb[length=1.05mm]},line width=.48pt] ([xshift=3.3mm]t.north) to[bend left=36] ++(5.9mm,3.8mm)
   node[right,inner xsep=.5mm,inner ysep=0,font=\fontsize{8.6bp}{9bp}\selectfont,text=annotblue]{#1};\end{scope}
 \fi}\par\nobreak\vspace{2.05mm}}
\newcommand{\bookpill}[3]{\tikz[baseline=(t.base)]{%
 \node[text=white,minimum width=#2,minimum height=#3,inner xsep=1.45mm,inner ysep=.83mm,font=\songti\fontsize{10.0bp}{10.5bp}\selectfont](t){#1};
 \begin{scope}[on background layer]
  \fill[badgeblue,rounded corners=2.45mm](t.north west)rectangle(t.south east);
  \fill[badgeblue,rounded corners=.53mm](t.north west)rectangle([xshift=2.8mm]t.south west);
  \fill[badgeblue]([xshift=1.6mm]t.north west)rectangle([xshift=3.75mm]t.south west);
 \end{scope}}}
\newenvironment{bookdemonstration}{\refstepcounter{bookdemo}\par\smallskip\indent\bookpill{示例\,\arabic{bookdemo}}{14.0mm}{5.5mm}\enspace\ignorespaces}{\par}
\newenvironment{bookillustration}{\par\smallskip\indent\bookpill{示例}{14.0mm}{5.5mm}\enspace\ignorespaces}{\par}
\newcommand{\bookexamplebadge}{\bookpill{\tikz[baseline=-.08em,x=1mm,y=1mm]{%
 \fill[white,rounded corners=.63mm] (0,-.65)rectangle(4.35,3.61);
 \path[fill=badgeblue,rounded corners=.12mm](.59,.12)--(2.07,-.12)--(2.07,2.79)--(.59,2.95)--cycle;
 \path[fill=badgeblue,rounded corners=.12mm](2.23,-.12)--(3.77,.12)--(3.77,2.95)--(2.23,2.79)--cycle;
 }\kern.40em 例\,\arabic{booklecture}.\arabic{bookexample}}{18.25mm}{5.55mm}}
\newenvironment{bookexample}{\refstepcounter{bookexample}\par\indent\bookexamplebadge\enspace\ignorespaces}{\par}
\newcommand{\bookanalysisbadge}{\tikz[baseline=(t.base)]{%
 \node[draw=pressblue,line width=.56pt,rounded corners=1.51mm,inner xsep=1.15mm,inner ysep=.30mm,minimum width=12.45mm,minimum height=4.0mm,
 text=badgeblue,font=\heiti\fontsize{8.8bp}{9bp}\selectfont](t){%
 \tikz[x=1mm,y=1mm,line width=.66pt,baseline=-.12mm]{\draw[pressblue](1.48,1.55)circle[radius=.72mm];\draw[pressblue,line cap=round](.98,1.00)--(.23,.24);}\,分析};}}
\newenvironment{bookanalysis}{\par\indent\bookanalysisbadge\enspace\bookremark\fontsize{9.25bp}{14bp}\selectfont\ignorespaces}{\par}
\newcommand{\booksolutionbadge}{\tikz[baseline=(t.base)]{%
 \node[text=white,inner xsep=.86mm,inner ysep=.6mm,minimum width=5.25mm,minimum height=4.75mm,font=\kaishu\fontsize{9.75bp}{10bp}\selectfont](t){解};
 \begin{scope}[on background layer]
 \fill[badgeblue,rounded corners=.39mm] (t.north west)--(t.north east)--([yshift=-1.17mm]t.south east)--([yshift=.46mm]t.south)--([yshift=-1.17mm]t.south west)--cycle;
 \end{scope}}}
\newenvironment{booksolution}{\par\indent\booksolutionbadge\enspace\ignorespaces}{\par}
\newcommand{\booknotebadge}{\tikz[baseline=(t.base)]{%
 \node[text=white,inner xsep=1.23mm,inner ysep=.42mm,minimum width=6mm,minimum height=4.20mm,font=\kaishu\fontsize{9.0bp}{9.4bp}\selectfont](t){注};
 \begin{scope}[on background layer]
 \fill[badgeblue,rounded corners=.38mm] (t.north west)--(t.north east)--(t.south east)--([yshift=-.23mm]t.south)--(t.south west)--cycle;
 \draw[ruleblue,line width=.6pt,line join=round]([xshift=-.38mm,yshift=2.22mm]t.south west)--([xshift=-.38mm,yshift=.01mm]t.south west)--([yshift=-.52mm]t.south)--([xshift=.32mm,yshift=.01mm]t.south east)--([xshift=.32mm,yshift=2.22mm]t.south east);
 \end{scope}}}
\newenvironment{booknote}[1][]{\begin{tcolorbox}[enhanced,zy30 note,boxsep=0pt,
 left=2.10mm,right=2.10mm,top=1.48mm,bottom=1.57mm,before skip=4.10mm,after skip=4.10mm,#1]
 \ZYThirtyNoteFace\bookbody{9.67}{19.45}\indent\booknotebadge\enspace\ignorespaces}{\end{tcolorbox}}
\newlist{bookparts}{enumerate}{1}
\setlist[bookparts]{label=(\arabic*),ref=\arabic*,labelindent=1.9em,labelwidth=1.24em,labelsep=.17em,leftmargin=1.9em,itemindent=!,align=left,topsep=0pt,partopsep=0pt,parsep=0pt,itemsep=0pt}
\newlist{bookpoints}{enumerate}{1}
\newcommand{\bookcircled}[1]{\tikz[baseline=(v.base)]\node[draw,circle,line width=.49pt,inner sep=.15pt,font=\rmfamily\fontsize{7.8bp}{8bp}\selectfont,minimum size=.99em](v){#1};}
\setlist[bookpoints]{label=\protect\bookcircled{\arabic*},labelindent=1.85em,labelwidth=1.25em,labelsep=.17em,leftmargin=0pt,itemindent=!,align=left,topsep=0pt,partopsep=0pt,parsep=0pt,itemsep=0pt}
\newcommand{\booksourceleafbreak}{\unskip\vadjust{\penalty-10000}\linebreak[4]\ignorespaces}
\newcommand{\bookinput}[1]{\input{#1}}
\endinput
