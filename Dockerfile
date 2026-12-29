FROM debian:forky-slim@sha256:bb5ddb306e3f22778718ecf5a431d5238d01301ff307429a3f0ca9f3fbd0015c
LABEL org.opencontainers.image.source="https://github.com/namishu/docker-texlive"
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      ca-certificates fontconfig latexmk texlive-xetex texlive-plain-generic \
      texlive-lang-chinese texlive-fonts-recommended tex-gyre fonts-texgyre fonts-lmodern \
    && xelatex --version | grep 'TeX Live 2026' \
    && fc-cache -f && rm -rf /var/lib/apt/lists/*
WORKDIR /work
USER 65534:65534
CMD ["xelatex", "--version"]
