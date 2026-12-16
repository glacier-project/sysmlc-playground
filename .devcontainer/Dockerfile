# Build the toolchain for GHCR. The Dev Container pins the published digest.
FROM mcr.microsoft.com/devcontainers/python:1-3.12-bookworm

# Drop the base image's Yarn package source. Its signing key has expired.
RUN rm -f /etc/apt/sources.list.d/yarn.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends openjdk-17-jdk-headless cmake ninja-build \
    && rm -rf /var/lib/apt/lists/*

# Lingua Franca compiler, straight from its release page
RUN curl -fsSL https://github.com/lf-lang/lingua-franca/releases/download/v0.13.0/lf-cli-0.13.0-Linux-$(uname -m).tar.gz \
    | tar -xz -C /opt \
    && ln -s /opt/lf-cli-0.13.0-Linux-$(uname -m)/bin/* /usr/local/bin/

# Fetch the tested reactor-uc revision directly.
RUN git init -q /opt/reactor-uc \
    && git -C /opt/reactor-uc remote add origin https://github.com/lf-lang/reactor-uc \
    && git -C /opt/reactor-uc fetch -q --depth 1 origin 344d5b26a1fd090e85c49fcc224a8fb000dac619 \
    && git -C /opt/reactor-uc checkout -q --detach FETCH_HEAD \
    && git -C /opt/reactor-uc submodule update -q --init --recursive \
    && /opt/reactor-uc/ulf/bin/ulfc-dev --version \
    && rm -rf /root/.gradle /opt/reactor-uc/ulf/.gradle \
        /opt/reactor-uc/ulf/build/distributions /opt/reactor-uc/ulf/cli/lfc/build

ENV REACTOR_UC_PATH=/opt/reactor-uc

# `uv sync --locked` (run when the Codespace is created) installs sysmlc with Quake and Rosetta
# at the versions pinned in pyproject.toml
RUN pip install --no-cache-dir uv==0.12.23
