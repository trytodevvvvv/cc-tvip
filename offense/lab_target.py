#!/usr/bin/env python3
"""
lab_target.py - local target used to verify the flood tools end to end.

Serves on two ports:
  UDP  <host>:9100   counts datagrams + bytes, prints pps once a second
  HTTP <host>:9101   threaded HTTP/1.1 server that sleeps `--latency` ms and
                     counts requests / concurrent sockets

Run:  python lab_target.py --latency 50
Then: python udpflood.py -t 127.0.0.1 -p 9100 --threads 4 --pps 20000 --duration 5
      python httpflood.py -u http://127.0.0.1:9101/ --conns 50 --duration 5
      python slowloris.py -t 127.0.0.1 -p 9101 --sockets 40 --interval 2 --duration 10

Everything stays on loopback; nothing leaves the box.
"""

import argparse
import socket
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

running = True
udp_pkts = 0
udp_bytes = 0
lock = threading.Lock()


def udp_server(host, port):
    global udp_pkts, udp_bytes
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    s.bind((host, port))
    s.settimeout(0.5)
    print(f"[udp] listening {host}:{port}")
    while running:
        try:
            data, _ = s.recvfrom(65535)
        except socket.timeout:
            continue
        except OSError:
            break
        with lock:
            udp_pkts += 1
            udp_bytes += len(data)


def udp_reporter():
    last_p = last_b = 0
    while running:
        time.sleep(1)
        with lock:
            p, b = udp_pkts, udp_bytes
        print(f"[udp] {p - last_p:8d} pps  {(b - last_b) * 8 / 1e6:8.2f} Mbps  total={p}")
        last_p, last_b = p, b


class QuietServer(ThreadingHTTPServer):
    """ThreadingHTTPServer that does not dump a traceback per aborted socket.

    Under an L7 flood the client closes mid-response constantly; the stock
    handler prints a 20-line traceback for every one and the real counters
    scroll off screen. Broken pipe / reset / abort are expected, not bugs.
    """

    daemon_threads = True

    def handle_error(self, request, client_address):
        import sys
        et = sys.exc_info()[0]
        if et in (ConnectionAbortedError, ConnectionResetError, BrokenPipeError):
            return
        super().handle_error(request, client_address)


class H(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"
    latency = 0.0
    count = 0
    clk = threading.Lock()

    def _handle(self):
        if self.path.startswith("/reset"):
            with H.clk:
                H.count = 0
            body = b"reset"
        else:
            if H.latency:
                time.sleep(H.latency)
            with H.clk:
                H.count += 1
            body = b"x" * 128
        self.send_response(200)
        self.send_header("Content-Type", "text/plain")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        try:
            if self.command != "HEAD":
                self.wfile.write(body)
        except (ConnectionError, OSError):
            # client vanished mid-response (normal under flood)
            self.close_connection = True

    do_GET = _handle
    do_POST = _handle
    do_HEAD = _handle

    def log_message(self, *a):
        pass


def http_reporter(server):
    last = 0
    while running:
        time.sleep(1)
        with H.clk:
            c = H.count
        print(f"[http] {c - last:6d} rps  total={c}")
        last = c


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--host", default="127.0.0.1")
    ap.add_argument("--udp-port", type=int, default=9100)
    ap.add_argument("--http-port", type=int, default=9101)
    ap.add_argument("--latency", type=int, default=50, help="ms per HTTP request")
    args = ap.parse_args()

    H.latency = args.latency / 1000.0
    threading.Thread(target=udp_server, args=(args.host, args.udp_port), daemon=True).start()
    threading.Thread(target=udp_reporter, daemon=True).start()

    srv = QuietServer((args.host, args.http_port), H)
    srv.daemon_threads = True
    print(f"[http] listening {args.host}:{args.http_port} (latency {args.latency}ms)")
    threading.Thread(target=http_reporter, args=(srv,), daemon=True).start()
    try:
        srv.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        global running
        running = False
        srv.shutdown()


if __name__ == "__main__":
    main()
