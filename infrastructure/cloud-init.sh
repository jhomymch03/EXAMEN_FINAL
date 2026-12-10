#!/usr/bin/env bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
exec > >(tee -a /var/log/tdc13-bootstrap.log) 2>&1

retry() {
  local attempt
  for attempt in 1 2 3 4 5; do
    if "$@"; then return 0; fi
    sleep 10
  done
  return 1
}

retry apt-get update
retry apt-get install -y ca-certificates curl iptables
install -m 0755 -d /etc/apt/keyrings
retry curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc
printf 'deb [arch=%s signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu noble stable\n'   "$(dpkg --print-architecture)" > /etc/apt/sources.list.d/docker.list
retry apt-get update
retry apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
systemctl enable --now docker
usermod -aG docker ubuntu
install -d -o ubuntu -g ubuntu -m 0755 /opt/tdc13
iptables -C INPUT -p tcp --dport 80 -j ACCEPT 2>/dev/null ||
  iptables -I INPUT 1 -p tcp --dport 80 -j ACCEPT

cat > /etc/systemd/system/tdc13-http.service <<'UNIT'
[Unit]
Description=Allow HTTP for the TDC13 demo
After=netfilter-persistent.service
Before=docker.service
[Service]
Type=oneshot
ExecStart=/usr/sbin/iptables -I INPUT 1 -p tcp --dport 80 -j ACCEPT
RemainAfterExit=yes
[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload
systemctl enable tdc13-http.service
touch /opt/tdc13/bootstrap-ready
docker --version
docker compose version
