FROM debian:forky-slim
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      ca-certificates fontconfig latexmk texlive-xetex texlive-plain-generic \
      texlive-lang-chinese texlive-fonts-recommended tex-gyre fonts-texgyre fonts-lmodern \
    && xelatex --version | grep 'TeX Live 2026' \
    && fc-cache -f && rm -rf /var/lib/apt/lists/*
WORKDIR /work
USER 65534:65534
CMD ["xelatex", "--version"]
