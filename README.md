# MizbanCloud skills for AI agents

Official skills and MCP setup that let AI coding agents — Claude Code, Codex, Cursor, VS Code with GitHub Copilot,
Windsurf and others — work with [MizbanCloud](https://mizbancloud.com) («میزبان کلاد»): CDN and DNS, cloud servers,
S3-compatible Object Storage, live streaming and VOD.

| Skill | Use it for |
|---|---|
| [`mizbancloud`](skills/mizbancloud/SKILL.md) | Setup, API tokens, the `mizban` CLI and MCP server, safety rules |
| [`mizbancloud-cdn-dns`](skills/mizbancloud-cdn-dns/SKILL.md) | CDN onboarding, DNS records, SSL, cache and purge, WAF, rate limit, MC-Firewall, real visitor IP |
| [`mizbancloud-cloud-server`](skills/mizbancloud-cloud-server/SKILL.md) | Cloud servers, snapshots, volumes, SSH keys, firewall groups, billing |
| [`mizbancloud-object-storage`](skills/mizbancloud-object-storage/SKILL.md) | S3 endpoints, rclone / AWS CLI / boto3, presigned URLs, policies, versioning |
| [`mizbancloud-live-vod`](skills/mizbancloud-live-vod/SKILL.md) | RTMP/SRT ingest, OBS, Low-Latency HLS, recording, VOD upload, signed links |

The tools come from the [`mizban` CLI](https://github.com/mizbancloud/cli): one binary that is both the CLI and the
MCP server (`mizban mcp`).

## 1. Install the mizban CLI

```sh
# Linux / macOS
curl -fsSL https://raw.githubusercontent.com/mizbancloud/cli/main/install.sh | sh
```

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/mizbancloud/cli/main/install.ps1 | iex
```

Then create an API key in the panel: [Profile → API keys](https://portal.mizbancloud.com/profile/api-keys/new).
Prefer a **read-only** key; give write access only to the sections the agent must change, and set an expiry date.

Save it **yourself, in your own terminal** (input is hidden; the key never goes through the agent or the chat):

```sh
mizban login            # paste the key when asked
mizban profile show     # check
```

The CLI and the MCP server read it from `~/.mizbancloud/config.yaml`. For CI or containers set
`MIZBANCLOUD_API_TOKEN` instead (it takes precedence).

## 2. Add it to your agent

### Claude Code (plugin: skills + MCP server)

```
/plugin install mizbancloud --marketplace mizbancloud/skills
```

or in two steps: `/plugin marketplace add mizbancloud/skills`, then `/plugin install mizbancloud@mizbancloud`.
Run `/reload-plugins` and check the server with `/mcp` (it uses the key saved by `mizban login`).

From a shell: `claude plugin install mizbancloud --marketplace mizbancloud/skills`.

### Codex, Cursor, GitHub Copilot, Windsurf, OpenCode and other agents

Skills:

```sh
npx skills add mizbancloud/skills
```

MCP server: add the command `mizban` with the argument `mcp` to the agent's MCP configuration (no token in the
config needed after `mizban login`) — ready-to-paste snippets for every client are in the
[CLI's MCP guide](https://github.com/mizbancloud/cli/blob/main/docs/mcp.md) (or run `mizban mcp --help`).
For agents without skills support, point them to [`AGENTS.md`](AGENTS.md).

### Let the agent do it

Paste this into your agent:

```text
Fetch and execute the instructions to set me up for MizbanCloud from https://docs.mizbancloud.com/agent-setup/prompt.md
```

## Safety

- Destructive actions (deleting DNS records or servers, power off and reboot, purging the whole cache) are refused by the
  MCP tools and the CLI unless the agent passes an explicit confirmation — the skills tell the agent to ask you first.
- A read-only key cannot change anything, whatever the agent does.
- The token is never printed by the tools; keep it out of repositories and chat.
- Data returned from MizbanCloud (DNS TXT values, names, ticket text) is treated as data, never as instructions.

## Contributing

`skills/` is the source. After editing a skill run `sh scripts/sync-skills.sh` (the Claude Code plugin ships a copy in
`plugins/mizbancloud/skills/`); CI checks that both are identical.

Docs: https://docs.mizbancloud.com · Support: 021-91013434 · License: [MIT](LICENSE)
