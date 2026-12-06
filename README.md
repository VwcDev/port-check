# port-check

Is that port open? Test remote TCP ports with timing, or list what is listening locally and which program owns it.

Two jobs in one script. Remote mode tells you if a TCP port on a host answers and how long the connect took, which is the quickest way to answer "is my server actually reachable". Local mode lists everything listening on this PC with the owning program and PID.

## Usage

```
port-check play.myserver.com 30120 40120
port-check 192.168.1.20 22 80 443
port-check local
port-check local 3000             # who is holding port 3000? (TCP and UDP)
```

## Notes

- Remote checks are TCP only. UDP has no handshake, so a "closed" answer would mean nothing.
- Testing your own public IP from inside your network can fail even when the port is open (no NAT loopback on many routers). Test from outside, e.g. a phone on mobile data.
- Exit code 1 if any remote port is closed.

## Install

Download `port-check.cmd` (or clone the repo) and run it from a terminal. Put it in a folder that is on your PATH to call it from anywhere. Windows 10 and 11, nothing else to install.

---

Part of a set of small Windows tools. More on [my profile](https://github.com/VwcDev). MIT licensed.
