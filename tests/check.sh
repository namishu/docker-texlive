#!/bin/sh
set -eu
export HOME="$(mktemp -d)"
trap 'rm -rf "$HOME"' EXIT
cd /fonts
sha256sum -c - <<'SUMS'
9a50e3f0f51fad60d68152d5191bce1a495bfc4b9ceb1cee24833835511d1dca  LXGWWenKai-Light.ttf
f4b8a34d1f838fe411540cb7c97b1c384ac9738a876c4104500bc42508b2312a  LXGWWenKai-Medium.ttf
SUMS
cd "$HOME"
export TEXMFHOME="$HOME/tree"
for file in xeCJK.sty ulem.sty xeCJKfntef.sty accsupp.sty lmodern.sty extarticle.cls aliascnt.sty texgyreheros-regular.otf \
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
\usepackage[fontset=none]{ctex}
\usepackage{xeCJKfntef}
\setCJKmainfont[Path=/fonts/,BoldFont=LXGWWenKai-Medium.ttf]{LXGWWenKai-Light.ttf}
\setCJKsansfont[Path=/fonts/,BoldFont=LXGWWenKai-Medium.ttf]{LXGWWenKai-Light.ttf}
\usepackage{tikz,amsmath,sampleexternal}
\begin{document}
\begin{frame}
\External{} \textbf{中文数学} $\frac{1}{2}$ \tikz\draw (0,0) circle (2pt);
\end{frame}
\end{document}
TEX
    if [ "$cls" = article ]; then sed '/^\\begin{frame}/d; /^\\end{frame}/d' main.tex > article.tex
    else cp main.tex beamer.tex; fi
    latexmk -norc -xelatex -halt-on-error -interaction=nonstopmode "$cls.tex" > build.log || { tail -60 build.log; exit 1; }
    test -s "$cls.pdf"
    if grep 'Missing character:' "$cls.log"; then exit 1; fi
done
