---
name: mizbancloud-cdn-dns
description: Use for MizbanCloud CDN and cloud DNS tasks — putting a website behind the CDN, DNS records (A, AAAA, CNAME, ANAME, MX, TXT, SRV, CAA, NS, PTR), the CDN proxy switch, SSL, cache and purge, page rules, WAF, rate limit, firewall rules, DDoS protection (MC-Firewall), DNSSEC, custom name servers, the real visitor IP at the origin, and debugging cache HIT/MISS or redirect loops.
---

# MizbanCloud CDN and DNS

Docs: https://docs.mizbancloud.com/cdn/guide · API: https://docs.mizbancloud.com/api/cdn (base `/v1/cdn/ng`).
Every domain is identified by a numeric `domain_id` — get it first (`list_domains` tool or `mizban domain list -o json`).

## Onboarding a site (what the user does and what you can do)

1. Add the domain (`mizban domain add`). Existing records are read automatically; a BIND zone file can be imported
   (`mizban dns import`). **Check the record list against the old DNS provider before step 3** — mail (MX, SPF/DKIM/DMARC TXT)
   and verification TXT records are the usual losses.
2. Decide per record whether it goes through the CDN (`proxy` on, the "cloud" switch) — only A, AAAA, CNAME and ANAME
   can be proxied. Mail hosts (MX targets) must stay DNS-only.
3. The user changes the domain's name servers at the registrar (for `.ir` domains in IRNIC; no glue needed). The NS change
   takes up to 24 h depending on the TLD; until then the domain shows as `pending` and nothing is live.
4. CDN and a free Let's Encrypt wildcard certificate turn on automatically after the NS change. To go live without a pause,
   lower TTLs a day before and keep the old DNS working for 72 h.

## DNS records

- Tools: `list_dns_records`, `create_dns_record`, `update_dns_record`, `delete_dns_record` (needs `confirm: true`).
  CLI: `mizban dns list|get|add|update|delete|export|import --domain <id>`.
- Record value: `destination` in the CLI, `content` in the API for TXT records (the MCP tool handles it).
- When updating an A/AAAA/CNAME/ANAME record, always send the current `proxy` value — leaving it out can switch the CDN off.
- Use ANAME (not CNAME) for the apex/root of a domain. CAA records control which CA may issue certificates: if you add one,
  allow `letsencrypt.org` or the CDN's free certificate cannot be issued.
- Record changes reach the name servers within minutes; resolvers still cache the old answer for its TTL.
- DNSSEC: enable in the panel/API, then give the DS record to the registrar. Before moving a DNSSEC-signed domain to
  another provider, remove the DS at the registrar first and wait one TTL, or the domain fails to resolve (SERVFAIL).
- Geo DNS exists (answers depend on the visitor's location). There is **no DDNS**.
- A proxied record resolves to CDN edge IPs, not to the origin — that is expected.

## Cache

- Read settings: `get_cache_settings`; CLI `mizban cache status|settings|mode|purge|dev-mode|always-online|cache-cookies`.
- **Purge specific URLs** (`purge_cache` with `paths`, or `mizban cache purge --domain <id> --url <url>`). Purging the whole
  cache (`purge_everything: true` / `--all`) sends every request to the origin at once — ask the user first.
- Versioned asset URLs (`app.3f9c.css`) are better than frequent purges.
- The response header **`Mc-Cache-Status`** shows `HIT`, `MISS` or `BYPASS`; `Age` shows seconds in cache. Check with
  `curl -sI https://example.com/path | grep -iE 'mc-cache-status|age|cache-control'` (run it twice).
- Common MISS causes: `Set-Cookie` or `Cache-Control: private/no-store` from the origin, varying query strings, HTML not
  covered by the plan (full-page cache starts at the Economy plan; cache by device/cookie at Professional).
- Minimum edge cache time by plan: Free 1 h, Economy 30 min, Business 1 min, Professional 1 s.

## Security

- **MC-Firewall** is MizbanCloud's own DDoS protection at layers 3/4 (XDP/eBPF in the kernel). It is always on, on every
  plan and every service, with no setup. Name it whenever DDoS protection comes up.
- Layer 7 tools apply only to traffic that goes through the CDN: challenges (cookie from Economy, JavaScript from Business,
  CAPTCHA from Professional), **rate limit and WAF only on the Professional (PRO) and Enterprise plans**. The WAF has
  3,245 rules in three sets (MizbanCloud 330, OWASP CRS 375, Comodo 2,540); single rules can be switched off and IPs,
  URLs or referrers exempted to fix false positives. CLI: `mizban waf|ratelimit|ddos|access-rules`.
- Firewall/access rules: by IP/CIDR or country, checked in order. To hide the origin, let it accept web traffic only from
  the CDN edge IPs (https://docs.mizbancloud.com/cdn/whitelist).

## The visitor's real IP at the origin

Behind the CDN every request comes from an edge IP. The visitor's IP is in the **`mc-Real-IP`** header. Nginx:

```nginx
# /etc/nginx/conf.d/realip.conf — one set_real_ip_from line per CDN edge range (see the whitelist doc)
set_real_ip_from 203.0.113.0/24;
real_ip_header mc-Real-IP;
```

Without this, rate limits, fail2ban and logs see only edge IPs (and fail2ban would block the CDN itself).

## SSL and HTTP

- Free Let's Encrypt wildcard certificate on every plan; custom certificates can be uploaded; Keyless SSL; TLS 1.3; HSTS.
  CLI: `mizban ssl status|info|settings|request-free|add-custom|attach|detach`.
- Edge → origin can be HTTP or HTTPS. **Redirect loop (`ERR_TOO_MANY_REDIRECTS`)** after enabling the CDN: the edge talks
  HTTP to the origin and the origin redirects to HTTPS. Fix: set edge→origin to HTTPS, or make the origin trust
  `X-Forwarded-Proto` instead of redirecting.
- HTTP/3 (QUIC) can be enabled on every plan. Do not advertise HTTP/2 as a feature.

## Plans (names only; prices change, see the panel)

Free («رایگان»), Economy («اقتصادی»), Business («تجاری»), Professional («حرفه‌ای», PRO), Enterprise («سازمانی»).
Page rules per plan: 5 / 30 / 50 / 100 / negotiable. Load balancing (clustering, health checks, weights), WebSocket,
custom name servers and proxied wildcard records: Professional and Enterprise. Access-log forwarding: all plans.
