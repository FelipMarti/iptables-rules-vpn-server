#!/bin/bash

echo "[+] Disabling and resetting UFW..."
sudo ufw --force disable
sudo ufw reset

echo "[+] Flushing existing iptables rules..."
sudo iptables -F
sudo iptables -X
sudo iptables -t nat -F
sudo iptables -t nat -X
sudo iptables -t mangle -F
sudo iptables -t mangle -X

echo "[+] Setting default policies..."
sudo iptables -P INPUT DROP
sudo iptables -P FORWARD DROP
sudo iptables -P OUTPUT ACCEPT

echo "[+] Allowing loopback interface..."
sudo iptables -A INPUT -i lo -j ACCEPT

echo "[+] Allowing established and related connections..."
sudo iptables -A INPUT -m state --state ESTABLISHED,RELATED -j ACCEPT
sudo iptables -A FORWARD -m state --state ESTABLISHED,RELATED -j ACCEPT

echo "[+] Allowing OpenVPN (1194/udp)..."
sudo iptables -A INPUT -p udp --dport 1194 -j ACCEPT

echo "[+] Allowing ICMP echo-request (ping) to VPN server..."
sudo iptables -A INPUT -p icmp --icmp-type echo-request -j ACCEPT

echo "[+] Allowing SSH from external sources and VPN clients in 172.16.1.0/24..."
sudo iptables -A INPUT -i tun0 -p tcp --dport 22 -s 172.16.0.0/16 ! -s 172.16.1.0/24 -j DROP
sudo iptables -A INPUT -p tcp --dport 22 -s 172.16.1.0/24 -j ACCEPT
sudo iptables -A INPUT -i eth0 -p tcp --dport 22 -j ACCEPT

echo "[+] Allowing 1883/tcp to 172.16.0.1 from 172.16.0.0/16..."
sudo iptables -A INPUT -p tcp -d 172.16.0.1 --dport 1883 -s 172.16.0.0/16 -j ACCEPT

echo "[+] Allowing 172.16.1.0/24 full access to VPN network..."
sudo iptables -A FORWARD -i tun0 -s 172.16.1.0/24 -o tun0 -d 172.16.0.0/16 -j ACCEPT

echo "[+] Allowing SSH and ICMP from 172.16.52.0/24 to 172.16.52.0/24..."
sudo iptables -A FORWARD -i tun0 -o tun0 -p tcp --dport 22 -s 172.16.52.0/24 -d 172.16.52.0/24 -j ACCEPT
sudo iptables -A FORWARD -i tun0 -o tun0 -p icmp -s 172.16.52.0/24 -d 172.16.52.0/24 -j ACCEPT

echo "[+] Disabling IPv6 traffic completely..."
sudo ip6tables -F
sudo ip6tables -P INPUT DROP
sudo ip6tables -P FORWARD DROP
sudo ip6tables -P OUTPUT DROP

echo "[+] Saving iptables rules..."
sudo apt-get install -y iptables-persistent
sudo netfilter-persistent save
sudo netfilter-persistent reload

echo "[✓] Firewall configured with iptables."

sudo iptables -L

