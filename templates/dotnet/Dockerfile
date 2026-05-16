# syntax=docker/dockerfile:1.7

# =============================================================================
# Stage 1 — base: pinned ASP.NET runtime image, no extra packages
# =============================================================================
FROM mcr.microsoft.com/dotnet/aspnet:9.0-bookworm-slim AS base

LABEL maintainer="github.com/AxlER8R" \
      stack="dotnet" \
      layer="base"

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8

# =============================================================================
# Stage 2 — runtime: certificates and init process to execute .NET apps
# =============================================================================
FROM base AS runtime

LABEL maintainer="github.com/AxlER8R" \
      stack="dotnet" \
      layer="runtime"

# ca-certificates and tini are added here; libssl3 is already present in the
# aspnet base image.
RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    rm -f /etc/apt/apt.conf.d/docker-clean && \
    apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates \
      tini \
    && rm -rf /var/lib/apt/lists/*

# =============================================================================
# Stage 3 — deps: developer shell, compile-time toolchain, vscode user
# =============================================================================
FROM runtime AS deps

LABEL maintainer="github.com/AxlER8R" \
      stack="dotnet" \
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
# Stage 4 — compiler: .NET SDK (dev-only; excluded from production image)
# =============================================================================
FROM deps AS compiler

LABEL maintainer="github.com/AxlER8R" \
      stack="dotnet" \
      layer="compiler"

ENV DOTNET_SDK_VERSION=9.0.105 \
    DOTNET_ROOT=/usr/local/dotnet-sdk \
    PATH=$PATH:/usr/local/dotnet-sdk \
    DOTNET_CLI_TELEMETRY_OPTOUT=1 \
    DOTNET_NOLOGO=1

# curl is needed only to fetch dotnet-install.sh; install it here so the
# leaner deps stage (the production target) does not carry it.
RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    rm -f /etc/apt/apt.conf.d/docker-clean && \
    apt-get update && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/*

RUN curl -sSL https://dot.net/v1/dotnet-install.sh \
      | bash -s -- --version $DOTNET_SDK_VERSION --install-dir $DOTNET_ROOT --no-path && \
    chown -R vscode:vscode $DOTNET_ROOT

WORKDIR /workspaces/dotnet
USER vscode
ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["bash"]
