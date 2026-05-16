# syntax=docker/dockerfile:1.7

# =============================================================================
# Stage 1 — base: pinned OS, no packages
# =============================================================================
FROM debian:bookworm-20250630-slim AS base

LABEL maintainer="github.com/AxlER8R" \
      stack="rust" \
      layer="base"

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8

# =============================================================================
# Stage 2 — runtime: libraries needed to execute a compiled Rust binary
# =============================================================================
FROM base AS runtime

LABEL maintainer="github.com/AxlER8R" \
      stack="rust" \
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
      stack="rust" \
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
# Stage 4 — compiler: rustup + cargo (dev-only; excluded from production image)
# =============================================================================
FROM deps AS compiler

LABEL maintainer="github.com/AxlER8R" \
      stack="rust" \
      layer="compiler"

ENV RUSTUP_HOME=/usr/local/rustup \
    CARGO_HOME=/usr/local/cargo \
    PATH=/usr/local/cargo/bin:$PATH

# curl is needed only to fetch the rustup installer; install it here so the
# leaner deps stage (the production target) does not carry it.
RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    rm -f /etc/apt/apt.conf.d/docker-clean && \
    apt-get update && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/*

RUN --mount=type=cache,target=/usr/local/cargo/registry \
    mkdir -p $RUSTUP_HOME $CARGO_HOME && \
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs \
      | sh -s -- -y --no-modify-path --profile minimal --default-toolchain 1.83.0 && \
    chown -R vscode:vscode $RUSTUP_HOME $CARGO_HOME

WORKDIR /workspaces/rust
USER vscode
ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["bash"]
