FROM node:22-slim

ARG TARGETARCH

RUN apt-get update && \
    apt-get install -y --no-install-recommends curl ca-certificates git python3 make g++ unzip && \
    curl -fsSL -o /usr/local/bin/kubectl \
      "https://dl.k8s.io/release/$(curl -fsSL https://dl.k8s.io/release/stable.txt)/bin/linux/${TARGETARCH}/kubectl" && \
    chmod +x /usr/local/bin/kubectl && \
    npm install -g imapflow@2.15.2 mailparser@3.15.12 @actual-app/api@26.12.0 --allow-build=better-sqlite3 && \
    apt-get purge -y make g++ && apt-get autoremove -y && apt-get clean && \
    rm -rf /var/lib/apt/lists/*

USER node
WORKDIR /home/node

# Pinned so the build cache can't serve a stale install; bump to upgrade.
ARG CLAUDE_VERSION=2.1.312
RUN curl -fsSL https://claude.ai/install.sh | bash -s "${CLAUDE_VERSION}"
ENV PATH="/home/node/.local/bin:${PATH}"
ENV NODE_PATH="/usr/local/lib/node_modules"

CMD ["claude", "remote-control", "--name", "Home Cluster Agent"]
