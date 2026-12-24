# 张宇基础30讲 LaTeX 项目

> **最新修正版 [v1.0.3](https://github.com/ai-npee/zhangyu30-26/releases/tag/v1.0.3)**：已更正信息页 QQ 群邀请链接及二维码，其他内容保持原样。旧 Release 保留。

五册普通版与各自的做题本，提供可编辑的 LaTeX 逐页源码和 Windows 一键构建。做题本保留原题、条件、选项与必要题图，以 PDF 书签索引，不附解答。

| 分册 | 源码目录 | 普通版 PDF 页数 | 做题本 PDF 页数 | 题数 |
| --- | --- | ---: | ---: | ---: |
| 高等数学 | `calculus/` | 758 | 374 | 964 |
| 线性代数 | `linear/` | 242 | 85 | 184 |
| 概率论 | `probability/` | 186 | 84 | 174 |
| 零基础通关讲义 | `zero-foundation/` | 54 | 42 | 79 |
| 核心计算通关讲义 | `core-calculation/` | 88 | 110 | 288 |

## 下载与校验

十份整册 PDF 在 [Releases](https://github.com/ai-npee/zhangyu30-26/releases) 分别下载，不进入 Git 历史。附件展示完整中文书名，下载文件使用稳定的英文文件名，请按 Release 附带的 `SHA256SUMS.txt` 校验。根目录 `PDF-SHA256.txt` 对应本地版本的中文文件名。

仓库中的八份小型 PDF 是封面和扉页的矢量编译素材，各有同名 SVG，并非整册成品。不需要另装 SVG 转换工具。仓库不含原始扫描件、编译缓存或工作校样。

## 编辑与构建

各册 `main.tex` 是普通版入口，`pages/` 按原书印页保留一页一个 TeX。各册 `workbook/main.tex` 为独立题本入口，读取可编辑题干，不从 PDF 抽题，也不读取普通册的答案页。五册题本使用同一 `shared/latex/zhangyu30-workbook.sty`。

高数原印第 48–795 页对应本版正文第 1–748 页；原印页仍保留在源码文件名中。原书第 1–47 页未收入该分册。零基础通关讲义原印第 1–50 页单独成册；核心计算通关讲义保留本册原印第 1–83 页，不是高数选学的简单页码平移。各书书衣标记、版印和版权信息保留各自事实。

需要 Windows 的 XeLaTeX、xdvipdfmx、Python 3.10+，以及宋体 SimSun、黑体 SimHei、仿宋 FangSong、楷体 KaiTi、Arial、Times New Roman、Segoe UI Symbol 和 TeX Live 的 TeX Gyre Termes / Termes Math。系统与发行版字体不随仓库分发。细身积分字形和 OFL 许可证在 `shared/fonts/`。

```powershell
python -m pip install -r .\shared\build\requirements.txt
.\build.ps1 -Mode book -Book all
.\build.ps1 -Mode workbook -Book all
```

`-Book` 也可指定上表的单册目录名。输出默认写入 `编译输出/<时间>/`，可用 `-OutputDirectory` 改指定位置，不会覆盖 `dist/`。高数和概率普通册按真实章节边界拆编后合成，保留同卷页码、目录和链接。

## 权利与第三方素材

自编的 LaTeX 样式、构建工具和说明，与原教材文字、题目、图表、封面及相关标识的权利相互独立。公开提供本项目不构成向下载者授予原教材内容的再分发或再许可权利；原版权信息与第三方许可证保持独立。见 [第三方素材与许可证](THIRD-PARTY-NOTICES.md)。

## 开源信息与交流（v1.0.2）

普通版与做题本的一键构建默认附一页「开源信息与交流」。信息页在真实封面之后，原有献词或献辞排在信息页之后；没有献词的题本仍直接放在封面后。原版有封底的，封底仍在最后一页，书尾不再附信息页。 核心计算通关讲义普通版与做题本共用高数的 2026 封面，只替换竖签「计算通关讲义」；原书内版权页不变。正文页码、奇偶版式、书签和原有链接都不重新编号。新页可复制文字、打开项目与 QQ 交流群链接，二维码是静态可编辑矢量。

单页源码位于 `shared/project-information/`；与普通版和做题本正文分别编译后合入，没有对旧发行 PDF 的依赖。需要复编旧式、不含信息页的版本，可在原命令上加 `-WithoutProjectInformation`。旧发行版 [v1.0.0](https://github.com/ai-npee/zhangyu30-26/releases/tag/v1.0.0) 与 [v1.0.1](https://github.com/ai-npee/zhangyu30-26/releases/tag/v1.0.1) 仍保留。
