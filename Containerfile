# image-prog: the HEIG-VD programming labs' workspace image, derived from
# quiz-base (Quiz's ADR-146). It adds Baygon 0.10 (in place of the base's
# 0.7), clang and clang-format. Everything else, the platform's hardening
# included, is quiz-base's: keep its User, Entrypoint and Cmd, never touch
# /etc/code-server/settings.json's protected keys, and derive from a
# released quiz-base, by digest.

# 1. Baygon in a venv under /opt/baygon, as quiz-base builds its own: on the
#    base's Debian (same python3, 3.13), every package pinned by version and
#    hash, wheels only, no dependency resolution, pip removed afterwards.
FROM docker.io/library/debian:trixie-slim@sha256:abc9cb88a5587630d7f915f47b23b0668fe250fbfc6457aa4d52b534c1bbf73f AS baygon
COPY baygon/requirements.txt /opt/baygon-requirements.txt
RUN apt-get update && \
    apt-get install -y --no-install-recommends python3 python3-venv && \
    python3 -m venv /opt/baygon && \
    /opt/baygon/bin/pip install --no-cache-dir --disable-pip-version-check \
        --require-hashes --only-binary=:all: --no-deps \
        -r /opt/baygon-requirements.txt && \
    /opt/baygon/bin/pip uninstall -y --disable-pip-version-check pip && \
    mv /opt/baygon-requirements.txt /opt/baygon/requirements.txt && \
    /opt/baygon/bin/baygon --version

# 2. The image: quiz-base 1.0.0, by digest.
FROM ghcr.io/heig-tin-info/quiz-base:1.0.0@sha256:22eb2f951f903979e1602c4d0a6a572eaad60bb3b00cfa25a425c64ea0b6d81b
USER root

# clang and clang-format, Debian's (trixie: LLVM 19, clangd's version).
RUN apt-get update && \
    apt-get install -y --no-install-recommends clang clang-format && \
    rm -rf /var/lib/apt/lists/* && \
    clang --version && clang-format --version

# Baygon 0.10 replaces the base's 0.7: the old venv goes first, so no file
# of 0.7 survives beside the new one. /usr/local/bin/baygon still points
# into it.
RUN rm -rf /opt/baygon
COPY --from=baygon /opt/baygon /opt/baygon
RUN baygon --version | grep -F 0.10.0

# Back to the base's user: the portal refuses an image whose User,
# Entrypoint or Cmd differ from quiz-base's.
USER 1000:1000

ARG VERSION=dev
ARG REVISION=unknown
LABEL org.opencontainers.image.title="image-prog" \
      org.opencontainers.image.description="HEIG-VD programming labs: quiz-base + Baygon 0.10, clang, clang-format" \
      org.opencontainers.image.source="https://github.com/heig-tin-info/image-prog" \
      org.opencontainers.image.version="$VERSION" \
      org.opencontainers.image.revision="$REVISION"
