# docker-texlive

纳米树的 TeX Live 2026 编译镜像，使用 XeLaTeX 编译中英文文章、数学文档和幻灯片。模板及专用字体通过 TEXMFHOME 单独挂载。

镜像尚未发布。可在本地构建并运行离线检查。

```sh
docker build -t namishu/texlive:local .
docker run --rm --network none -i namishu/texlive:local sh -s < tests/check.sh
```

在含有 main.tex 的目录中编译自己的文档。以下命令使用当前用户写入输出文件。

```sh
docker run --rm --network none --user "$(id -u):$(id -g)" \
  -e HOME=/tmp -v "$PWD:/work" namishu/texlive:local \
  latexmk -norc -xelatex -halt-on-error main.tex
```
