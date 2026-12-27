#!/usr/bin/env bash
set -euo pipefail

install -d -m 0755 /run/sshd /run/dot
id dot >/dev/null 2>&1 || useradd --system --home-dir /run/dot --shell /bin/sh --password '*' dot
key=/workspaces/memora/ssh_keys/dot_ed25519.pub
gateway=$(python3 - <<'PY_GATEWAY'
import ipaddress
from pathlib import Path

for route in Path('/proc/net/route').read_text().splitlines()[1:]:
    _, destination, gateway, flags, *_ = route.split()
    if destination == '00000000' and int(flags, 16) & 2:
        print(ipaddress.IPv4Address(bytes.fromhex(gateway)[::-1]))
        break
PY_GATEWAY
)
install -m 0644 /dev/null /run/dot/authorized_keys
if [[ -f "$key" ]]; then
  if ssh-keygen -lf "$key" >/dev/null && entry=$(
    awk -v sources="127.0.0.1${gateway:+,$gateway}"       'NR == 1 && $1 == "ssh-ed25519" { print "from=\"" sources "\",restrict " $1 " " $2; valid = 1 }
       END { if (NR != 1 || !valid) exit 1 }' "$key"
  ); then
    printf '%s\n' "$entry" > /run/dot/authorized_keys
  else
    printf '%s\n' 'Dot専用の公開鍵を登録できませんでした。' >&2
  fi
fi

/usr/sbin/sshd -t -f /usr/local/etc/memora/sshd_dot.conf
/usr/sbin/sshd -E /run/dot/sshd.log -f /usr/local/etc/memora/sshd_dot.conf
/usr/bin/python3 -I /usr/local/libexec/memora/dot_export.py publish &
printf '%s\n' "$!" > /run/dot/publisher.pid
