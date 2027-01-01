<h1 align="center">docker-texlive</h1>

<p align="center">轻量级 TeX Live 2026 Docker 镜像</p>

<p align="center">
  <img src="https://img.shields.io/badge/Namishu-Typesetting-000000?style=flat" alt="Namishu Typesetting">
  <img src="https://img.shields.io/badge/Version-v2026.3.0-E05D44?style=flat" alt="Version v2026.3.0">
</p>

## 简介

无需在本地安装 TeX Live，即可使用 Docker 将 LaTeX 文档编译为 PDF。

- **发行版**：TeX Live 2026
- **编译工具**：XeLaTeX、latexmk
- **源码检查**：ChkTeX
- **支持架构**：Linux amd64、arm64

### 内置宏包

镜像包含 CTeX、xeCJK、AMS-LaTeX、TikZ、Beamer 等。直接安装的宏包见[宏包清单](texlive-packages.txt)。

### 内置字体

| 字体 | 版本 | 字重 |
|---|---|---|
| 思源黑体简体中文 | 2.005 | Light、Medium |
| 霞鹜文楷 | 1.530 | Light、Medium |

ntex 和 natex 已在模板中指定中文字体。从 2026.3.0 起，镜像不再包含 Yinshui。直接使用 CTeX 或 xeCJK 时，请显式指定中文字体。以下示例使用霞鹜文楷排正文、思源黑体排无衬线文字。

```tex
\documentclass[fontset=none]{ctexart}
\setCJKmainfont[BoldFont=LXGWWenKai-Medium.ttf]{LXGWWenKai-Light.ttf}
\setCJKsansfont[BoldFont=SourceHanSansSC-Medium.otf]{SourceHanSansSC-Light.otf}
```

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
