#!/bin/bash
# Instala o coturn (servidor TURN) no Ubuntu. Uso: sudo bash setup_turn.sh USUARIO SENHA
set -e
U="${1:-langu}"; P="${2:?Informe a senha: sudo bash setup_turn.sh USUARIO SENHA}"
IP=$(curl -s https://api.ipify.org)
apt-get update -y && DEBIAN_FRONTEND=noninteractive apt-get install -y coturn
sed -i 's/^#\?TURNSERVER_ENABLED=.*/TURNSERVER_ENABLED=1/' /etc/default/coturn
cat > /etc/turnserver.conf <<EOF
listening-port=3478
listening-ip=0.0.0.0
external-ip=$IP
min-port=49152
max-port=49252
fingerprint
lt-cred-mech
user=$U:$P
realm=langu
total-quota=100
bps-capacity=0
no-multicast-peers
no-cli
no-tls
no-dtls
denied-peer-ip=10.0.0.0-10.255.255.255
denied-peer-ip=172.16.0.0-172.31.255.255
denied-peer-ip=192.168.0.0-192.168.255.255
log-file=/var/log/turn.log
simple-log
EOF
# Ubuntu da Oracle vem com iptables bloqueando tudo: libera as portas
iptables -I INPUT 1 -p udp --dport 3478 -j ACCEPT
iptables -I INPUT 1 -p tcp --dport 3478 -j ACCEPT
iptables -I INPUT 1 -p udp --dport 49152:49252 -j ACCEPT
(command -v netfilter-persistent >/dev/null && netfilter-persistent save) || true
systemctl enable coturn && systemctl restart coturn
sleep 1; systemctl is-active coturn
echo "PRONTO. IP do servidor: $IP  usuário: $U"
