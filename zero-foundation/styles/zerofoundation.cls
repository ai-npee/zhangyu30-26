\NeedsTeXFormat{LaTeX2e}[2020/10/01]
\ProvidesClass{zerofoundation}[2026/12/20 Zhang Yu standalone foundation handout]
% Reuse only the signed print appearance; this handout owns its own counters and pages.
\LoadClass{foundationcalculus}
\input{art/zero-native-column-bands.tex}
\RemoveFromHook{shipout/foreground}[calculus/pageart]
\RequirePackage{zerofoundation-body}
\hypersetup{hidelinks,pdftitle={考研数学基础30讲·高等数学分册：零基础通关讲义},pdfauthor={张宇 主编；高昆轮 副主编}}
\endinput
