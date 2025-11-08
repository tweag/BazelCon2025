FROM docker.io/ubuntu:24.04

RUN apt-get update && apt-get install -y \
    jq \
    wget \
    git \
    python3 \
    build-essential && \
    useradd -m -s /bin/bash devin

RUN wget 'https://github.com/bazelbuild/bazelisk/releases/download/v1.27.0/bazelisk-amd64.deb' && \
    dpkg -i bazelisk-amd64.deb && \
    rm bazelisk-amd64.deb

USER dev
