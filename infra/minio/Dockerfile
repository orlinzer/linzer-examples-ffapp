FROM cgr.dev/chainguard/minio:latest AS minio
FROM debian:bookworm-slim

RUN apt-get update \
  && apt-get install -y --no-install-recommends ca-certificates curl \
  && rm -rf /var/lib/apt/lists/* \
  && groupadd -g 65532 minio \
  && useradd -u 65532 -g 65532 -s /usr/sbin/nologin minio \
  && mkdir -p /data \
  && chown 65532:65532 /data

COPY --from=minio /usr/bin/minio /usr/bin/minio

USER 65532:65532
ENTRYPOINT ["/usr/bin/minio"]
