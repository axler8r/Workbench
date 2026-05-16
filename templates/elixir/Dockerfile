# syntax=docker/dockerfile:1.7

# =============================================================================
# Stage 1 — base: Erlang/OTP runtime image, ENV only
# =============================================================================
# erlang:27.3-slim provides the BEAM virtual machine and OTP standard libraries.
# A compiled Elixir release (mix release) only needs Erlang at runtime — Elixir
# itself is not required in production.
FROM erlang:27.3-slim AS base

LABEL maintainer="github.com/AxlER8R" \
      stack="elixir" \
      layer="base"

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8

# =============================================================================
# Stage 2 — runtime: libraries needed to execute an Elixir/BEAM release
# =============================================================================
FROM base AS runtime

LABEL maintainer="github.com/AxlER8R" \
      stack="elixir" \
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
      stack="elixir" \
      layer="deps"

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    rm -f /etc/apt/apt.conf.d/docker-clean && \
    apt-get update && apt-get install -y --no-install-recommends \
      build-essential \
      locales \
      pkg-config \
      unzip \
    && rm -rf /var/lib/apt/lists/* \
    && locale-gen en_US.UTF-8

RUN groupadd --gid 1000 vscode && \
    useradd --uid 1000 --gid 1000 -m -s /bin/bash vscode

# =============================================================================
# Stage 4 — compiler: Elixir + Mix (dev-only; excluded from production image)
# =============================================================================
# Elixir runs on the BEAM VM supplied by erlang:27-slim. The compiler stage
# adds only the Elixir toolchain — this layer is not needed in production
# because mix release produces a self-contained Erlang release.
FROM deps AS compiler

LABEL maintainer="github.com/AxlER8R" \
      stack="elixir" \
      layer="compiler"

ENV ELIXIR_VERSION=1.17.3 \
    MIX_HOME=/usr/local/mix \
    HEX_HOME=/usr/local/hex \
    PATH=/usr/local/elixir/bin:$PATH

# curl is needed only to fetch the Elixir release; install it here so the
# leaner deps stage (the production target) does not carry it.
RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    rm -f /etc/apt/apt.conf.d/docker-clean && \
    apt-get update && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL "https://github.com/elixir-lang/elixir/releases/download/v${ELIXIR_VERSION}/elixir-otp-27.zip" \
      -o /tmp/elixir.zip && \
    unzip /tmp/elixir.zip -d /usr/local/elixir && \
    rm /tmp/elixir.zip && \
    mkdir -p $MIX_HOME $HEX_HOME && \
    mix local.hex --force && mix local.rebar --force && \
    chown -R vscode:vscode /usr/local/elixir $MIX_HOME $HEX_HOME

WORKDIR /workspaces/elixir
USER vscode
ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["bash"]
