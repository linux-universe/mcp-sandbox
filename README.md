# mcp-sandbox

podman quadlet / compose file for an MCP sandbox: shell (desktop-commander) + headless Chromium (playwright-mcp) in a single container

> [!WARNING]
> The container runs as root so the AI can install packages.
> That's fine with rootless podman, since root inside is just your user.
>
> With docker or rootful podman, setting `user: node` (compose) or `User=node` (quadlet) is highly recommended.

## quadlet

`printf '%s' 'secret' | podman secret create sandbox_key -`

Copy everything into `~/.config/containers/systemd/`,
then `systemctl --user daemon-reload && systemctl --user restart sandbox`.

## compose

`printf '%s' 'secret' > sandbox_key && docker compose up -d --build` (or `podman compose`)

## client

Add the mcp server in your client:

- Server URL: <http://127.0.0.1:9000/mcp>
- Authorization Bearer: _your_sandbox_key_
