FROM python:3.13-slim AS builder

# git is required by setuptools_scm to determine the version
RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    git \
    && rm -rf /var/lib/apt/lists/*

RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

COPY . /src
WORKDIR /src

# Linters and type checks run in CI (see .github/workflows/ci.yml)
RUN pip install --no-cache-dir .


FROM python:3.13-slim

RUN useradd --create-home --shell /usr/sbin/nologin metricq

COPY --from=builder /opt/venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

USER metricq
WORKDIR /home/metricq

ENTRYPOINT [ "metricq-source-example" ]
