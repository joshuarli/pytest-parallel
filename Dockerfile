FROM oci.17166969.xyz/fleet/alpine@sha256:2d75a80170d9754876d0afe00242df944d95f78d69098c39b1651fcb5aa789c4
COPY --from=oci.17166969.xyz/owned-tools@sha256:17b15658eaa48a259182d74f7b3cef5269a3f706f88a29ac07ce511db32ede1e /opt/laputa/cpython /opt/laputa/cpython
COPY --from=ghcr.io/astral-sh/uv:0.13.7@sha256:96f40d3904aad8d0bd010539001d36c8e2188b981e1334471a90c4a1d93bb490 /uv /usr/local/bin/uv
ENV PATH=/opt/laputa/cpython/bin:$PATH UV_PYTHON=/opt/laputa/cpython/bin/python3.15 UV_PYTHON_DOWNLOADS=never

WORKDIR /app
COPY pyproject.toml uv.lock README.md LICENSE ./
COPY src ./src
RUN uv sync --frozen
COPY tests ./tests
COPY benchmarks ./benchmarks
COPY Makefile ./

CMD ["sh", "-c", "uv run pytest tests/ -q --serial && uv run pytest tests/ -q --parallel-start-method=forkserver && uv run pytest tests/ -q --parallel-start-method=spawn"]
