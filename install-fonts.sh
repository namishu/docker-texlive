#!/bin/sh
set -eu

adobe=https://raw.githubusercontent.com/adobe-fonts/source-han-sans/2.005R
wenkai=https://github.com/lxgw/LxgwWenKai/releases/download/v1.530
dir=/usr/local/share/fonts/namishu
mkdir -p "$dir"
cd "$dir"
for weight in Light Medium; do
    curl -fsSL --retry 3 -o "SourceHanSansSC-$weight.otf" \
        "$adobe/OTF/SimplifiedChinese/SourceHanSansSC-$weight.otf"
    curl -fsSL --retry 3 -o "LXGWWenKai-$weight.ttf" \
        "$wenkai/LXGWWenKai-$weight.ttf"
done
curl -fsSL --retry 3 -o SourceHanSans-LICENSE.txt "$adobe/LICENSE.txt"
curl -fsSL --retry 3 -o LXGWWenKai-OFL.txt https://raw.githubusercontent.com/lxgw/LxgwWenKai/v1.530/OFL.txt
sha256sum -c - <<'SUMS'
b6dfc945aae0daf9b15019f59c2f7b18d17da3b92f00c3ec32fb5f0333696d9c  SourceHanSansSC-Light.otf
1df61d31687d04fd2f928a3bb6ca6cd61f0e988cc267cf317f32406edbb49f70  SourceHanSansSC-Medium.otf
9a50e3f0f51fad60d68152d5191bce1a495bfc4b9ceb1cee24833835511d1dca  LXGWWenKai-Light.ttf
f4b8a34d1f838fe411540cb7c97b1c384ac9738a876c4104500bc42508b2312a  LXGWWenKai-Medium.ttf
fcac737e761ec63dbfbdce11030a1780161920d80315edba9c8beff1c2bac5a2  SourceHanSans-LICENSE.txt
1a25e35da1031c6c3436fde545bb9cb5aca954e9873afe510c834b8b79bd21a0  LXGWWenKai-OFL.txt
SUMS

# Make file-based font selection work independently of each user's TEXMFHOME.
tree=$(kpsewhich -var-value=TEXMFLOCAL)
test -n "$tree"
otf="$tree/fonts/opentype/namishu"
ttf="$tree/fonts/truetype/namishu"
mkdir -p "$otf" "$ttf"
for font in *.otf; do
    ln -s "$dir/$font" "$otf/$font"
    ln -s "$dir/$font" "$otf/ntex-$font"
done
for font in *.ttf; do
    ln -s "$dir/$font" "$ttf/$font"
done
mktexlsr "$tree"
fc-cache -f
