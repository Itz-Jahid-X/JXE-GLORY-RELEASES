FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive \
    JXE_DATA_DIR=/data \
    PORT=20000

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl tar libstdc++6 zlib1g \
    && rm -rf /var/lib/apt/lists/* \
    && JXE_INSTALL_DIR=/opt/jxe-glory JXE_BIN_DIR=/usr/local/bin JXE_NO_AUTOSTART=1 \
       curl -fsSL https://raw.githubusercontent.com/Itz-Jahid-X/JXE-GLORY-RELEASES/main/install.sh | \
       JXE_INSTALL_DIR=/opt/jxe-glory JXE_BIN_DIR=/usr/local/bin JXE_NO_AUTOSTART=1 bash \
    && mkdir -p /data

EXPOSE 20000
VOLUME ["/data"]

CMD ["JXEGLORY"]
