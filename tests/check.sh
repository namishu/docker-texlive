#!/bin/sh
set -eu
export HOME="$(mktemp -d)"
trap 'rm -rf "$HOME"' EXIT
cd "$HOME"
export TEXMFHOME="$HOME/tree"
for file in xeCJK.sty ulem.sty FandolHei-Regular.otf texgyreheros-regular.otf \
            beamer.cls tikz.sty listings.sty booktabs.sty ragged2e.sty parskip.sty caption.sty; do
    kpsewhich "$file" >/dev/null || { echo "Missing $file"; exit 1; }
done
mkdir -p "$TEXMFHOME/tex/latex/sample"
cat > "$TEXMFHOME/tex/latex/sample/sampleexternal.sty" <<'TEX'
\ProvidesPackage{sampleexternal}\newcommand{\External}{外部模板}
TEX
for cls in article beamer; do
    printf '\\documentclass{%s}\n' "$cls" > main.tex
    cat >> main.tex <<'TEX'
\usepackage[fontset=fandol]{ctex}
\usepackage{tikz,amsmath,sampleexternal}
\begin{document}
\begin{frame}
\External{} 中文数学 $\frac{1}{2}$ \tikz\draw (0,0) circle (2pt);
\end{frame}
\end{document}
TEX
    if [ "$cls" = article ]; then sed '/^\\begin{frame}/d; /^\\end{frame}/d' main.tex > article.tex
    else cp main.tex beamer.tex; fi
    latexmk -norc -xelatex -halt-on-error -interaction=nonstopmode "$cls.tex" > build.log || { tail -60 build.log; exit 1; }
    test -s "$cls.pdf"
    if grep 'Missing character:' "$cls.log"; then exit 1; fi
done
