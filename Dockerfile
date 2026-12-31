FROM debian:forky-slim@sha256:bb5ddb306e3f22778718ecf5a431d5238d01301ff307429a3f0ca9f3fbd0015c
LABEL org.opencontainers.image.source="https://github.com/namishu/docker-texlive"

ENV PATH=/opt/texlive/bin/current:$PATH
RUN set -eu; \
    apt-get update; \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        ca-certificates fontconfig perl curl xz-utils libfontconfig1; \
    rm -rf /var/lib/apt/lists/*

COPY texlive-packages.txt /opt/texlive-packages.txt
# Prune in the install layer. Keep XeTeX punctuation maps and Type 1 math fonts.
RUN set -eu; \
    mkdir /tmp/tl; cd /tmp/tl; \
    repo=https://mirrors.mit.edu/CTAN/systems/texlive/tlnet; \
    curl --retry 3 -fsSLO "$repo/install-tl-unx.tar.gz"; \
    curl --retry 3 -fsSLO "$repo/install-tl-unx.tar.gz.sha512"; \
    sha512sum -c install-tl-unx.tar.gz.sha512; \
    tar xzf install-tl-unx.tar.gz --strip-components=1; \
    perl ./install-tl -no-interaction -repository "$repo" -scheme infraonly \
        -texdir /opt/texlive -no-doc-install -no-src-install; \
    ln -s /opt/texlive/bin/*-linux /opt/texlive/bin/current; \
    tlmgr --version | grep 'version 2026'; \
    xargs -r tlmgr --repository "$repo" install < /opt/texlive-packages.txt; \
    cd /opt/texlive/texmf-dist/fonts; \
    rm -rf truetype/public/yinshui afm vf type1/arphic type1/wadalab type1/uhc cmap misc/cns; \
    mktexlsr /opt/texlive/texmf-dist; \
    xelatex --version | grep 'TeX Live 2026'; \
    cd /; rm -rf /tmp/tl

RUN --mount=type=bind,source=install-fonts.sh,target=/tmp/install-fonts.sh sh /tmp/install-fonts.sh

WORKDIR /work
USER 65534:65534
CMD ["xelatex", "--version"]
