# Project image: the R stage (targets, DESeq2, limma, Quarto) and the
# hello-world Nextflow processes. Built from the repo root:
#   docker build --platform linux/amd64 -f containers/Dockerfile -t bulk-rnaseq:dev .
# Drop --platform on Linux and in CI. The context is the repo root so the
# build can read pixi.toml, pixi.lock and vendor/; .dockerignore (repo root)
# sends only those.

# --- Build stage: solve nothing, install exactly what pixi.lock says ---------
# Pixi's own image, pinned to the same Pixi version as requires-pixi in
# pixi.toml and pixi-version in CI. The -noble variant is Ubuntu 24.04, the
# same base as the final stage.
FROM ghcr.io/prefix-dev/pixi:0.85.0-noble AS build

# Pixi fetches the pinned r-base64url source to check pixi.lock, even on
# linux-64, where it isn't built. Its image has no Git. Build stage only:
# the final image gets just the installed environment.
RUN apt-get update \
 && apt-get install -y --no-install-recommends git ca-certificates \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY pixi.toml pixi.lock ./
# Build manifest for r-base64url (osx-arm64 only). The root pixi.toml points
# to it, so --locked needs it present on linux-64 too.
COPY vendor/ vendor/

# Only the analysis environment (linux-64): R and its packages, no Nextflow
# or Java. --locked fails if pixi.lock is out of date instead of re-solving.
RUN pixi install --locked -e analysis

# Write an entrypoint that activates the environment (PATH, R_HOME and the
# packages' activation scripts), then runs whatever command was given.
RUN printf '#!/bin/bash\n' > /app/entrypoint.sh \
 && pixi shell-hook -e analysis -s bash >> /app/entrypoint.sh \
 && printf 'exec "$@"\n' >> /app/entrypoint.sh

# --- Final stage: plain Ubuntu plus the installed environment --------------
# No Pixi, no package cache. The environment must keep the same path
# (/app/.pixi/envs/analysis) because conda packages record their prefix.
# ubuntu:24.04 also has what Nextflow and the hello-world need: bash,
# ps (task metrics) and tr. The release image is pinned by digest in CI.
FROM ubuntu:24.04

LABEL org.opencontainers.image.title="bulk-rnaseq" \
      org.opencontainers.image.description="R analysis stage of the bulk-rnaseq pipeline" \
      org.opencontainers.image.licenses="MIT"

COPY --from=build /app/.pixi/envs/analysis /app/.pixi/envs/analysis
COPY --from=build --chmod=0755 /app/entrypoint.sh /app/entrypoint.sh

# PATH as well as the entrypoint: if a tool runs the container with its own
# entrypoint (as Nextflow may), R and Quarto are still found.
ENV PATH=/app/.pixi/envs/analysis/bin:$PATH

ENTRYPOINT ["/app/entrypoint.sh"]
CMD ["bash"]
