# syntax=docker/dockerfile:1.7

# =============================================================================
# Stage 1 — base: pinned OS + runtime, no packages
# =============================================================================
FROM python:3.13-slim-bookworm AS base

LABEL maintainer="github.com/AxlER8R" \
      stack="python" \
      layer="base"

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8

# =============================================================================
# Stage 2 — runtime: libraries needed to execute a Python application
# =============================================================================
FROM base AS runtime

LABEL maintainer="github.com/AxlER8R" \
      stack="python" \
      layer="runtime"

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    rm -f /etc/apt/apt.conf.d/docker-clean && \
    apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates \
      libssl3 \
      tini \
    && rm -rf /var/lib/apt/lists/*

# =============================================================================
# Stage 3 — deps: developer shell, compile-time toolchain, vscode user
# =============================================================================
FROM runtime AS deps

LABEL maintainer="github.com/AxlER8R" \
      stack="python" \
      layer="deps"

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    rm -f /etc/apt/apt.conf.d/docker-clean && \
    apt-get update && apt-get install -y --no-install-recommends \
      build-essential \
      locales \
      pkg-config \
    && rm -rf /var/lib/apt/lists/* \
    && locale-gen en_US.UTF-8

RUN groupadd --gid 1000 vscode && \
    useradd --uid 1000 --gid 1000 -m -s /bin/bash vscode

# =============================================================================
# Stage 4 — compiler: pip build tools (dev-only; excluded from production image)
# =============================================================================
FROM deps AS compiler

LABEL maintainer="github.com/AxlER8R" \
      stack="python" \
      layer="compiler"

RUN --mount=type=cache,target=/root/.cache/pip \
    pip install --break-system-packages --upgrade \
      pip \
      build \
      wheel \
      setuptools

WORKDIR /workspaces/python
USER vscode
ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["bash"]
