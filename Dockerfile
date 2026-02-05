# First stage : setup the system and environment
FROM ubuntu:22.04 AS base

# Install OpenJDK 11 and runtime dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
        openjdk-11-jdk \
        graphviz \
        python3 \
        python3-pip \
        bash \
        git \
        make \
        gcc \
        g++ \
        musl-dev \
        python3-dev \
        vim \
        tig \
        verilator \
        curl

# Install for ca2025-mycpu
RUN apt-get install -y --no-install-recommends \
        libsdl2-dev

# Install RISC-V Architectural Test Framework
RUN pip install riscof

# Install sbt
# reference: https://www.scala-sbt.org/1.x/docs/Installing-sbt-on-Linux.html
RUN apt-get install apt-transport-https curl gnupg -yqq && \
        echo "deb https://repo.scala-sbt.org/scalasbt/debian all main" > /etc/apt/sources.list.d/sbt.list && \
        echo "deb https://repo.scala-sbt.org/scalasbt/debian /" > /etc/apt/sources.list.d/sbt_old.list && \
        curl -sL "https://keyserver.ubuntu.com/pks/lookup?op=get&search=0x2EE0EA64E40A89B84B2DF73499E82A75642AC823" | gpg --no-default-keyring --keyring gnupg-ring:/etc/apt/trusted.gpg.d/scalasbt-release.gpg --import && \
        chmod 644 /etc/apt/trusted.gpg.d/scalasbt-release.gpg

RUN apt-get update && apt-get install -y --no-install-recommends \
        sbt

#RUN adduser -D -s /bin/bash bootcamp
#RUN adduser --disabled-password --gecos "" --shell /bin/bash bootcamp

ENV SCALA_VERSION=2.12.10
ENV ALMOND_VERSION=0.9.1
ENV COURSIER_VERSION=2.1.24
ENV JUPYTER_CONFIG_DIR=/jupyter/config
ENV JUPYTER_DATA_DIR=/jupyter/data

# Second stage - download Scala requirements and the Scala kernel
FROM base AS intermediate-builder

ARG TARGETARCH

RUN mkdir /coursier_cache

RUN \
    CS_URL="https://github.com/coursier/coursier/releases/download/v${COURSIER_VERSION}/cs-x86_64-pc-linux-static.gz" && \
    curl -fL --retry 3 "$CS_URL" | gzip -d > coursier && \
    chmod +x coursier && \
    ./coursier \
        bootstrap \
        -r jitpack \
        sh.almond:scala-kernel_$SCALA_VERSION:$ALMOND_VERSION \
        --default=true \
        -o almond && \
    ./almond --install --global && \
    # Preload Chisel dependencies - coursier fetch downloads to its default cache
    # which gets picked up by Ammonite at runtime
    ./coursier fetch \
        --intransitive \
        edu.berkeley.cs:chisel3-plugin_2.12.10:3.6.1 \
        && \
    ./coursier fetch \
        edu.berkeley.cs:chisel3_2.12:3.6.1 \
        edu.berkeley.cs:chisel-iotesters_2.12:2.5.6 \
        edu.berkeley.cs:chiseltest_2.12:0.6.1 \
        edu.berkeley.cs:dsptools_2.12:1.5.6 \
        edu.berkeley.cs:rocket-dsptools_2.12:1.2.0 \
        org.scalanlp:breeze_2.12:1.0 \
        org.scalatest:scalatest_2.12:3.2.2 \
        && \
    rm -rf almond coursier

# Last stage
FROM base AS final

#USER bootcamp
WORKDIR /ca2025-mycpu

