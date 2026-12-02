---
name: mizbancloud-cloud-server
description: Use for MizbanCloud cloud servers (VPS, «سرور ابری») — creating, powering, rebuilding, resizing and deleting servers, snapshots and backups, volumes (disks), SSH keys, cloud firewall groups, private networks, rescue mode and VNC, and explaining hourly billing.
---

# MizbanCloud cloud servers

Docs: https://docs.mizbancloud.com/server/create · API: https://docs.mizbancloud.com/api/cloud (base `/v1/cloud`).

## Facts that change decisions

- Data centres: **Saba and Shahin, both in Tehran.** Up to 32 vCore and 128 GB RAM; disks NVMe, SSD or SAS.
- **Hourly billing from the prepaid wallet while the server exists. A powered-off server is still billed until it is
  deleted.** Internet traffic is billed per GB; each extra IP monthly. No setup fee, no contract, no free trial.
- **Changing CPU or RAM reboots the server** — ask the user and pick a quiet hour. Disks can be enlarged; do not promise
  that a disk can be shrunk.
- **HA Autopilot** is on by default: if the physical host fails, the server is started on another host.
- Snapshots and backups (weekly automatic backup) **stay until the user deletes them** and are billed while they exist.
  A snapshot is not a backup of the data you care about if both live with the same provider — recommend an off-site copy
  (e.g. restic or rclone to Object Storage in the other data centre).
- OS images: Ubuntu, Debian, AlmaLinux, Rocky, Fedora, Windows Server, MikroTik, or your own snapshot. cloud-init is supported.
- Licences that can be ordered with a server (billed monthly): cPanel, Plesk, LiteSpeed, Imunify360, CloudLinux.
- All servers sit behind **MC-Firewall** (layer 3/4 DDoS protection). For a website, put it behind the CDN for layer 7.

## Commands

| Task | MCP tool | CLI |
|---|---|---|
| List / inspect | `list_servers`, `get_server` | `mizban server list -o json`, `mizban server get <id>` |
| Power | `server_power` (`off`/`reboot` need `confirm: true`) | `mizban server power <id> on|off|reboot|restart --yes` |
| Create | — (ask first: it costs money) | `mizban server create --help` |
| Rebuild (wipes the disk) | — | `mizban server rebuild <id> --yes` |
| Rescue mode / console | — | `mizban server rescue …`, `mizban server vnc <id>` |
| Snapshots | `list_snapshots`, `create_snapshot` | `mizban snapshot list|create|get|delete` |
| Volumes | `list_volumes` | `mizban volume list|create|attach|detach|resize|delete` |
| SSH keys | `list_ssh_keys` | `mizban ssh-key list|add|generate|delete` |
| Firewall groups | `list_firewalls` | `mizban firewall list|create|rule|attach|detach|delete` |
| Private network | — | `mizban network list|create|attach|detach|delete` |
| Graphs / logs | `api_get` | `mizban server reports <id>`, `mizban server logs <id>` |

Destructive or costly actions — delete, rebuild, power off/reboot, resize, volume detach/delete, snapshot delete,
creating servers — need the user's explicit approval first, then `--yes` / `confirm: true`.

## Good practice to suggest

- Before a risky change (OS upgrade, resize, config migration): `create_snapshot` first, then change.
- SSH: keys only, no password login; restrict port 22 with a firewall group; fail2ban for brute force.
- A server behind the CDN should accept ports 80/443 only from the CDN edge IPs (see the CDN skill, `mc-Real-IP`).
- Sizing rule of thumb (label it as such): a small WordPress or company site starts at 2 vCPU / 4 GB; measure with
  `htop`, `vmstat 1`, `iostat -x 1` and steal time (`st`) before upgrading.
- If the wallet balance goes negative the server is blocked immediately and deleted after 7 days — remind users running
  production workloads to keep a balance alert.
