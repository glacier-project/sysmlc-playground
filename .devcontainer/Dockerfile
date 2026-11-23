# Everything the playground needs. Codespaces builds it.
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

# `uv sync` (run when the Codespace is created) installs sysmlc with Rosetta
# at the versions pinned in pyproject.toml
RUN pip install --no-cache-dir uv

# reactor-uc on branch micromode, for the uc target
RUN git clone -q -b micromode https://github.com/lf-lang/reactor-uc /opt/reactor-uc \
    && git -C /opt/reactor-uc checkout -q 344d5b26a1fd090e85c49fcc224a8fb000dac619 \
    && git -C /opt/reactor-uc submodule update -q --init --recursive \
    && /opt/reactor-uc/ulf/bin/ulfc-dev --version \
    && rm -rf /root/.gradle /opt/reactor-uc/ulf/.gradle

ENV REACTOR_UC_PATH=/opt/reactor-uc
