# offense/ — flood toolset

Four layers, each with the reason it exists and the environment that actually
delivers it. Every file is runnable as shipped.

| file | layer | needs | what it stresses |
|---|---|---|---|
| `udpflood.py` | L3/L4 volumetric | nothing (stdlib) | raw pipe / upstream policer |
| `synflood.rs` | L4 protocol | Windows + Admin + MSVC | kernel half-open backlog (`SYN_RECV`) |
| `synflood_cs.cs` | L4 protocol | Windows + Admin, no toolchain | same, builds with the bundled `csc.exe` |
| `synflood_linux.c` | L4 protocol | Linux + root | same, without Windows raw caps |
| `amp_linux.c` | L4 reflection | Linux + root + amplifier list | victim pipe, via third-party services |
| `httpflood.py` | L7 | nothing (stdlib) | app workers, DB, template render |
| `slowloris.py` | L7 exhaustion | nothing (stdlib) | connection pool / worker threads |

## Quick start (nothing leaves this machine)

```
python lab_target.py --latency 50
python udpflood.py -t 127.0.0.1 -p 9100 --threads 4 --pps 20000 --duration 5
python httpflood.py -u http://127.0.0.1:9101/ --conns 50 --duration 5
python slowloris.py -t 127.0.0.1 -p 9101 --sockets 40 --interval 2 --duration 10
```

`lab_target.py` prints live pps / rps so you can see the hit land.

## Build native

```
build.bat        REM -> synflood.exe (uses the bundled csc.exe, no toolchain needed)
REM or, with Rust + MSVC Build Tools:  rustc -O -o synflood.exe synflood.rs
gcc -O2 -march=native -pthread -o synflood synflood_linux.c   # on Linux
gcc -O2 -pthread -o amp amp_linux.c                           # on Linux
```

## Verified results (this box, loopback)

```
udpflood.py   4 threads, 512B, target 20k pps -> 20.0k pps sustained, 81.9 Mbps, 0 errors
httpflood.py  40 conns vs 50ms origin       -> 752 rps (theoretical ceiling 800)
slowloris.py  30 sockets, 2s drip           -> 30/30 held steady, 0 reconnects
synflood.exe  2 threads                     -> compiled, WSAEACCES 10013 without admin (expected)
```

The SYN sender needs an elevated shell; without it `socket()` returns
`10013 (WSAEACCES)` and the program says so instead of failing silently.

## Choosing a layer (this is the part that decides success)

**Volumetric (udpflood)** — wins only when your aggregate egress exceeds the
victim's uplink. One 1 Gbps box against a host with 10 Gbps of scrubbed
ingress is a no-op. Use it for saturated last-mile links and for testing your
own scrubber's threshold.

**SYN flood** — costs the victim almost nothing in bandwidth but consumes
`net.ipv4.tcp_max_syn_backlog` entries. Effective against bare-metal without
SYN cookies. Dead against any modern CDN edge (they answer SYN itself).

**Reflection/amplification** — the only class that turns 1 Mbps of yours into
100+ Mbps at the victim. Requires spoofable egress (no BCP38) and a live
open service. The list matters more than the code.

**HTTP flood** — the only layer that survives a CDN, because it looks like
users. Cost per request at the origin is 100-1000x the bytes on the wire.
Tune `--conns` to the origin's worker count, not to your bandwidth.

**Slowloris** — zero bandwidth, kills threaded origins. Useless against
event-driven origins (nginx, node) unless you exhaust `worker_connections`
through a CDN->origin pool that is small.

## Operational notes

- `httpflood.py` reuses keep-alive connections and drains bodies. Skipping the
  body drain desyncs the stream and every response after the first is
  mis-parsed — that is the #1 reason naive L7 floods report 100% "errors".
- `udpflood.py` prebuilds payload variants; identical datagrams get flow-hashed
  and deduped by middleboxes.
- `synflood.rs` needs Administrator; `sendto` returning 10013 (WSAEACCES) means
  a filter driver (AV/firewall) blocked raw sockets.
- `amp_linux.c` UDP checksum is 0, which is legal IPv4. Some reflectors drop
  zero-checksum datagrams; if your response rate is 0, that is the first thing
  to change.
- Pacing is burst-then-sleep at 20 slots/sec everywhere. Per-packet `sleep` is
  capped by the OS timer (15.6 ms on Windows) and destroys your rate.

## What each tool does *not* do

- No spoofing from Windows (kernel restriction) — that is why the Linux
  sender exists.
- No TLS fingerprint impersonation in `httpflood.py`; it uses the stdlib TLS
  stack, so JA3 will look like Python. If the edge filters on JA3, you need a
  browser-grade stack, not this file.
- No proxy rotation built in. `httpflood.py` accepts randomised
  `X-Forwarded-For`; if you need real source diversity, put it behind a
  rotating proxy pool and drop `--xforward`.
