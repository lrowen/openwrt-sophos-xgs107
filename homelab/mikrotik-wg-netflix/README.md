# MikroTik: Netflix via WireGuard to Casa1, with watchdog

**Site-specific to the owner's homelab** (MikroTik RB2011 `192.168.88.1`, VRRP VIP
`192.168.88.4`, RouterOS 7.25.1). No credentials are stored here.

## How it works

LAN traffic to the `netflix-ips` address list (280 ASN prefixes, e.g. `45.57.0.0/17`,
`207.45.72.0/22`) is marked `to_VPN` (mangle `netflix-via-vpn`) and routed through the
WireGuard interface `wg-netflix` to the RPi at Casa1 (peer comment `RPi Casa1`,
endpoint `nicologiulianibo.duckdns.org:51820`). Everything else goes out directly.
Consequence: **if the tunnel is down, only Netflix times out** (DNS and other sites
keep working), which looks like a broken app.

## Incident 2026-11-20

Symptom: Netflix home empty on the tablet. From the PC, HTTPS to Netflix timed out
(DNS fine, other sites fine). Cause: `last-handshake` was 11h old; Casa1's public IP
had changed (`212.171.178.136` → `79.19.62.57`), DuckDNS was correct, but the peer
kept the old resolved IP. Disable/enable of the peer fixed it; the first plain
`peers set endpoint-address=...` did **not** re-resolve. The router had been upgraded
to 7.25.1 a few days earlier; older versions had recovered from IP changes by
themselves, so a regression (or a stale RouterOS DNS cache, `cache-max-ttl=1w`) is
suspected. Not proven which.

## Fix: `wg-watchdog.rsc`

Every minute: if the handshake is older than 4 min (or never happened), flush the DNS
cache and restart the peer. Verified by forcing the peer onto the old IP via a static
DNS entry: the watchdog fired and the peer came back on the new IP with a fresh
handshake. Not exercised: the "time older than 4m" branch (only the "never
handshook" one); the logic is the same comparison.

Gotchas found while testing:
- `last-handshake` is type `nil` when empty, not `nothing`: testing for `nothing`
  never fires.
- A manual `ip dns static` test entry must be removed AND the cache flushed, or you
  are not testing the real failure.

## Quick diagnosis next time

```
/interface wireguard peers print detail where comment="RPi Casa1"   # last-handshake, current-endpoint-address
/log print where message~"wg-watchdog"
```
`dig +short nicologiulianibo.duckdns.org` should equal `current-endpoint-address`.
