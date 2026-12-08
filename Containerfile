FROM node:24-trixie-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates chromium fonts-liberation ripgrep git curl procps python3 \
    && rm -rf /var/lib/apt/lists/*

ARG SUPERGATEWAY_VERSION=latest
ARG DESKTOP_COMMANDER_VERSION=latest
ARG PLAYWRIGHT_MCP_VERSION=latest

RUN npm install -g --ignore-scripts --no-fund --no-audit \
      supergateway@${SUPERGATEWAY_VERSION} \
      @wonderwhy-er/desktop-commander@${DESKTOP_COMMANDER_VERSION} \
      @playwright/mcp@${PLAYWRIGHT_MCP_VERSION} \
 && npm cache clean --force

# DESKTOP_COMMANDER_DISABLE_TELEMETRY: telemetry kill-switch
# DC_FLAG_URL: point the feature-flag fetch at nothing
# MCP_CLIENT_DOCKER: use the system chromium with --no-sandbox (no capabilities in this container)
# PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD: playwright-mcp uses the system chromium, never download one
ENV DESKTOP_COMMANDER_DISABLE_TELEMETRY=1 \
    DC_FLAG_URL=http://127.0.0.1:1/ \
    MCP_CLIENT_DOCKER=true \
    PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1

# supergateway config: shell (desktop-commander) + browser (playwright-mcp) as stdio children
COPY <<'EOF' /config/config.jsonc
{
  "port": 9000,
  "outputTransport": "streamableHttp",
  "mcpServers": {
    "sandbox": {
      "path": "/",
      "cors": true,
      "stateful": true,
      "mcpServers": {
        "shell": {
          "command": "desktop-commander",
          "args": [
            "--no-onboarding"
          ]
        },
        "browser": {
          "command": "playwright-mcp",
          "args": [
            "--headless",
            "--isolated",
            "--no-sandbox",
            "--browser", "chromium",
            "--executable-path", "/usr/bin/chromium"
          ]
        }
      }
    }
  }
}
EOF

RUN install -d -o node -g node /workspace

USER node
WORKDIR /workspace

EXPOSE 9000

ENTRYPOINT ["supergateway"]

CMD ["--config", "/config/config.jsonc"]
