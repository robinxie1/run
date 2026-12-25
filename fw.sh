SERVER_PRIVATE_KEY=$(cat /etc/wireguard/server.key)
SERVER_PUBLIC_KEY=$(cat /etc/wireguard/server.pub)
CLIENT_PRIVATE_KEY=$(cat /etc/wireguard/client1.key)
CLIENT_PUBLIC_KEY=$(cat /etc/wireguard/client1.pub)
WAN_IF=$(ip -4 route show default | awk '/default/ {print $5; exit}')
if [ -z "$WAN_IF" ]; then
  echo "cann't find the output netcard,pls check it"
else
  cat > /etc/wireguard/wg0.conf <<EOF
[Interface]
Address = 10.66.66.1/24
ListenPort = 51820
PrivateKey = $SERVER_PRIVATE_KEY
PostUp = iptables -A FORWARD -i %i -j ACCEPT; iptables -A FORWARD -o %i -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT; iptables -t nat -A POSTROUTING -s 10.66.66.0/24 -o $WAN_IF -j MASQUERADE
PostDown = iptables -D FORWARD -i %i -j ACCEPT; iptables -D FORWARD -o %i -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT; iptables -t nat -D POSTROUTING -s 10.66.66.0/24 -o $WAN_IF -j MASQUERADE
[Peer]
PublicKey = $CLIENT_PUBLIC_KEY
AllowedIPs = 10.66.66.2/32
EOF
  cat > /etc/wireguard/client1.conf <<EOF
[Interface]
PrivateKey = $CLIENT_PRIVATE_KEY
Address = 10.66.66.2/32
DNS = 1.1.1.1
[Peer]
PublicKey = $SERVER_PUBLIC_KEY
Endpoint = $SERVER_IP:51820
AllowedIPs = 0.0.0.0/0
PersistentKeepalive = 25
EOF

  echo "configure is done , the output netport is：$WAN_IF"
fi
