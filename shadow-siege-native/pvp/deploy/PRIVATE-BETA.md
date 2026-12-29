# Shadow Siege private ranked beta (not a public deployment yet)

The Godot backend is authoritative, with fixed simulation ticks, rate limits,
server-only scoring, idempotent persistent Elo, and reconnect grace. It binds
**only to 127.0.0.1**. Keep that restriction. Do not forward port 9080 directly.

## Deployment prerequisites

- A user-approved host (Linux with the pinned Godot 4.8 headless binary) and a
  domain/subdomain the owner has authorized for the game.
- A valid publicly trusted TLS certificate for that domain. Configure a
  reverse proxy with a /pvp WebSocket endpoint and TLS; the Android client
  rejects plain remote WS addresses and never disables certificate checks.
- A dedicated service user and private persistent Godot user data directory
  (separate from campaign data and any other app), with backups of both the
  identity/solo ladder JSON and its separate `*.teams` ladder JSON. Stop the
  service before a consistent restore of the paired files; never overwrite a
  healthy live store with an unverified backup.
- Set SHADOW_SIEGE_PVP_INVITE to a randomly generated 32–128-character
  secret in the service's private environment, not source control, logs,
  the APK or public documentation. Share only with intended beta testers.
- Restrict registration to invite holders; restrict inbound connections
  at the proxy and monitor connection counts/logs. Local dev runner and public
  private beta have separate ladder stores. No production SDK or payment.

Start only after these prerequisites are met:

    godot --headless --path shadow-siege-native --script res://pvp/beta_server.gd -- 9080

For a pre-existing HTTPS Nginx virtual host with owner-approved domain and
certificate, the relevant location is below; put the limit zones in the
server's existing http context and check configuration before activation.

    # http context
    limit_req_zone $binary_remote_addr zone=shadow_siege_join:10m rate=6r/m;
    limit_conn_zone $binary_remote_addr zone=shadow_siege_conn:10m;

    # Inside the existing TLS server for the approved game hostname:
    location = /pvp {
        limit_req zone=shadow_siege_join burst=4 nodelay;
        limit_conn shadow_siege_conn 4;
        proxy_pass http://127.0.0.1:9080;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_read_timeout 360s;
    }

Do not install packages, request certificates, edit existing servers, expose
ports, or deploy this configuration without the owner's approval of the
actual host/domain. Use the in-game Private Beta option and enter the approved
WSS endpoint. New testers need the invite; previously enrolled
test identities reconnect using a server-specific bearer token.

Acceptance before opening the beta: verify certificate/name, reject incorrect
invites, test phones on different networks and actual 1v1, 2v2 and 4v4, including
private invited squads, verify separate Elo and reconnect/forfeit persistence
after restart, observe latency and resource
usage, and exercise limits/abuse. This is an invite-only beta, not yet a
globally scalable production service. Public launch needs stronger account
recovery, privacy controls, moderation, anti-abuse and operations review.

## Aggregate operational metrics
The private beta process emits one aggregate metrics line per minute: active
peers, queued/room/match counts, cumulative active/slow simulation ticks, maximum
active tick duration, and successful real snapshot message/byte counts. The
metrics are internal process logs only, not a public endpoint, and contain no
player names, tokens, invites or room codes. A slow active simulation tick means
over the 33.3 ms 30 Hz budget. Compare separate intervals when sizing the host;
the local accelerated load tests are not internet-latency or production-scale
claims. The configured 16-peer cap remains unchanged. Separate aggregate
2v2/4v4 queue and active-match counts, private squad/queued/active counts, and
team-only snapshot counters make it possible to size the beta without logging
player identities or codes. Two simultaneous 4v4 matches use the entire cap;
reserve headroom for reconnections and avoid promising more concurrent games.
The illustrative proxy per-IP cap of four can intentionally limit people behind
one shared IP; review the actual household/LAN test population with the owner
before changing proxy limits. No public endpoint has been enabled.

### Capacity lab option

The default remains 16 connected peers. A trusted operator may explicitly set `SHADOW_SIEGE_PVP_PEER_LIMIT=32` (integer 16–32) for an isolated, invite-gated capacity lab only. The process must be restarted to change it; the loopback binding, invitation, rate/packet limits and TLS proxy requirements remain unchanged. The previous per-IP reverse-proxy cap still applies. Connection acceptance is not a 30 Hz or internet-latency capacity certification, and a public deployment is not performed by this option. Measure active simulation ticks before considering a larger private beta.
