#!/bin/sh
set -eu
export HOME="$(mktemp -d)"
trap 'rm -rf "$HOME"' EXIT
cd "$HOME"
export TEXMFHOME="$HOME/tree"
# Verify the TeX Live binary can actually detect an unclosed math expression.
test "$(command -v chktex)" = /opt/texlive/bin/current/chktex
printf '%s\n' 'Test $x' | chktex -q -v0 -H1 -I0 -nall -w16 | grep -q ':16:'
fonts="$(kpsewhich -var-value=TEXMFDIST)/fonts"
test -d "$fonts"
for dir in truetype/public/yinshui afm vf type1/arphic type1/wadalab type1/uhc cmap misc/cns; do
    if [ -e "$fonts/$dir" ]; then echo "Unexpected font directory: $dir"; exit 1; fi
done
for file in xeCJK.sty ulem.sty xeCJKfntef.sty accsupp.sty lmodern.sty extarticle.cls aliascnt.sty texgyreheros-regular.otf \
            beamer.cls tikz.sty listings.sty booktabs.sty ragged2e.sty parskip.sty caption.sty; do
    kpsewhich "$file" >/dev/null || { echo "Missing $file"; exit 1; }
done
for weight in Light Medium; do
    for font in "SourceHanSansSC-$weight.otf" "ntex-SourceHanSansSC-$weight.otf" "LXGWWenKai-$weight.ttf"; do
        path=$(kpsewhich "$font")
        test -r "$path"
    done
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
\setCJKmainfont[BoldFont=LXGWWenKai-Medium.ttf]{LXGWWenKai-Light.ttf}
\setCJKsansfont[BoldFont=ntex-SourceHanSansSC-Medium.otf]{ntex-SourceHanSansSC-Light.otf}
\usepackage{tikz,amsmath,amssymb,sampleexternal}
\begin{document}
\begin{frame}
% Without XeTeX's tex-text mapping, -- silently stays two hyphens.
{\fontspec{lmroman10-regular.otf}[Ligatures=TeX]
 \sbox0{--}\sbox2{–}%
  \ifdim\wd0>\dimexpr\wd2+0.01pt\relax\errmessage{Missing en dash mapping}\fi}
{\rmfamily\External{} \textbf{中文数学}} {\sffamily\External{} \textbf{中文数学}} $\frac{1}{2}\in\mathbb{R}$ \tikz\draw (0,0) circle (2pt);
\end{frame}
\end{document}
TEX
    if [ "$cls" = article ]; then sed '/^\\begin{frame}/d; /^\\end{frame}/d' main.tex > article.tex
    else cp main.tex beamer.tex; fi
    latexmk -norc -xelatex -halt-on-error -interaction=nonstopmode "$cls.tex" > build.log || { tail -60 build.log; exit 1; }
    test -s "$cls.pdf"
    if grep 'Missing character:' "$cls.log"; then exit 1; fi
done
