#!/bin/sh

set -eu 

sudo apt update && sudo apt install openssh-server

ssh-keygen -A
cp /etc/ssh/ssh_host_*_key /etc/ssh/ssh_host_*_key.pub /root/
cat <<'EOF' > /root/sshd_config 
Port 22
ListenAddress 0.0.0.0
HostKey /root/ssh_host_rsa_key
HostKey /root/ssh_host_ed25519_key
PidFile /root/sshd.pid
PermitRootLogin yes
PasswordAuthentication yes
EOF