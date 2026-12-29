<h1 align="center">docker-texlive</h1>

<p align="center">轻量级 TeX Live 2026 Docker 镜像</p>

<p align="center">
  <img src="https://img.shields.io/badge/Namishu-Typesetting-000000?style=flat" alt="Namishu Typesetting">
  <img src="https://img.shields.io/badge/Version-v2026.1.0-E05D44?style=flat" alt="Version v2026.1.0">
</p>

## 简介

无需在本地安装 TeX Live，即可使用 Docker 将 LaTeX 文档编译为 PDF。

- **编译工具**：XeLaTeX、latexmk
- **中文排版**：CTeX、xeCJK
- **数学排版**：AMS-LaTeX、TikZ
- **演示文稿**：Beamer
- **支持架构**：Linux amd64、arm64

查看[完整宏包清单](texlive-packages.txt)。自定义模板需自行提供。

源码构建的镜像内置思源黑体简体中文 2.005 和霞鹜文楷 1.530，各含 Light 和 Medium 两个字重。已发布的 2026.1.0 仍需自行提供中文字体。

## 快速开始

拉取镜像。

```bash
docker pull ghcr.io/namishu/texlive:2026
```

在 `main.tex` 所在目录执行编译。

```bash
docker run --rm \
  --user "$(id -u):$(id -g)" \
  -e HOME=/tmp \
  -v "$PWD:/work" \
  ghcr.io/namishu/texlive:2026 \
  latexmk -xelatex main.tex
```

编译完成后，在当前目录查看 `main.pdf`。
