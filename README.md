# docker-texlive

纳米树的 TeX Live 2026 编译镜像，支持 Linux amd64 上的 XeLaTeX 和 latexmk。业务模板和专用字体由调用方提供。镜像尚未发布。

## 构建和检查

Debian 基础镜像按摘要固定。上游安装器通过 SHA-512 校验后安装最小环境，tlmgr 按 [宏包清单](texlive-packages.txt) 安装直接依赖并解析间接依赖。构建会检查 TeX Live 年份。系统包和 TeX Live 仓库仍会更新，同年重建可能得到不同的宏包修订版。

在仓库根目录执行以下命令。

```sh
docker build --platform linux/amd64 -t namishu/texlive:local .
sh tests/run.sh namishu/texlive:local
```

检查脚本联网下载霞鹜文楷 1.530 的 Light 和 Medium 字体，随后在断网容器中只读挂载字体并校验 SHA-256。两个字重均须通过校验。检查覆盖外部 TEXMFHOME 模板、中文文章、数学公式、TikZ 和 Beamer。测试结束后删除临时字体。

## 编译文档

在包含 main.tex 的目录中执行以下命令，输出文件归当前用户所有。将模板放在 texmf/tex/latex 下，字体放在 texmf/fonts/truetype 下，并在中文文档或模板中明确指定所需字体。

```sh
docker run --rm --network none --user "$(id -u):$(id -g)" \
  -e HOME=/tmp -e TEXMFHOME=/work/texmf -v "$PWD:/work" namishu/texlive:local \
  latexmk -norc -xelatex -halt-on-error main.tex
```
