# Pembagian Subnet

| Segmen       | Kebutuhan Host | Prefix | Net Address   | Broadcast Address | Pool DHCP                                                      |
| ------------ | -------------- | ------ | ------------- | ----------------- | -------------------------------------------------------------- |
| Yan          | 20             | /27    | 192.190.2.128 | 192.190.2.159     | 192.190.2.135 (static lease) dan 192.190.2.136 - 192.190.2.158 |
| Laterano     | 75             | /25    | 192.190.2.0   | 192.190.2.127     | 192.190.2.6 – 192.190.2.126                                    |
| RhodesIsland | 220            | /24    | 192.190.0.0   | 192.190.0.255     | 192.190.0.6 – 192.190.0.254                                    |
| Ursus        | 150            | /24    | 192.190.1.0   | 192.190.1.255     | 192.190.1.6 – 192.190.1.254                                    |
| R1-R3        | 2              | /30    | 192.190.2.192 | 192.190.2.195     | -                                                              |
| R2-R3        | 2              | /30    | 192.190.2.196 | 192.190.2.199     | -                                                              |
| R1-R2        | 2              | /30    | 192.190.2.200 | 192.190.2.203     | -                                                              |
| Backbone     | 16             | /27    | 192.190.2.160 | 192.190.2.191     | -                                                              |

# Setup Router Interface

## R1

```bash
/ip address
add address=192.190.0.1/24 interface=ether1 comment="LAN RhodesIsland"
add address=192.190.2.193/30 interface=ether3 comment="Link R1-R3"
add address=192.190.2.201/30 interface=ether2 comment="Link R1-R2"
add address=192.190.2.161/27 interface=ether5 comment="SW-Backbone"

# nat setup
/ip dhcp-client
add interface=ether4 disabled=no comment="uplink ke Node NAT"
/ip firewall nat
add chain=srcnat out-interface=ether4 action=masquerade comment="NAT internet via ether4"
```

## R2

```bash
/ip address
add address=192.190.1.1/24 interface=ether4 comment="LAN Ursus"
add address=192.190.2.202/30 interface=ether2 comment="Link R1-R2"
add address=192.190.2.197/30 interface=ether3 comment="Link R2-R3"
add address=192.190.2.162/27 interface=ether5 comment="SW-Backbone"
```

## R3

```bash
/ip address
add address=192.190.2.129/27 interface=ether1 comment="LAN Yan"
add address=192.190.2.198/30 interface=ether2 comment="Link R2-R3"
add address=192.190.2.194/30 interface=ether3 comment="Link R1-R3"
add address=192.190.2.1/25 interface=ether4 comment="LAN Laterano"
add address=192.190.2.163/27 interface=ether5 comment="SW-Backbone"
```

# Setup Router DHCP Server

## R1

```bash
/ip pool add name=pool-lan ranges=192.190.0.6-192.190.0.254
/ip dhcp-server add name=dhcp-lan interface=ether1 address-pool=pool-lan lease-time=1h disabled=no
/ip dhcp-server network add address=192.190.0.0/24 gateway=192.190.0.1 comment="LAN RhodesIsland"
```

## R2

```bash
/ip pool add name=pool-lan ranges=192.190.1.6-192.190.1.254
/ip dhcp-server add name=dhcp-lan interface=ether4 address-pool=pool-lan lease-time=1h disabled=no
/ip dhcp-server network add address=192.190.1.0/24 gateway=192.190.1.1 comment="LAN Ursus"
```

## R3

```bash
/ip pool add name=pool-lan ranges=192.190.2.136-192.190.2.158
/ip dhcp-server add name=dhcp-lan interface=ether1 address-pool=pool-lan lease-time=1h disabled=no
/ip dhcp-server network add address=192.190.2.128/27 gateway=192.190.2.129 comment="LAN Yan"
/ip pool add name=pool-laterano ranges=192.190.2.6-192.190.2.126
/ip dhcp-server add name=dhcp-laterano interface=ether4 address-pool=pool-laterano lease-time=1h disabled=no
/ip dhcp-server network add address=192.190.2.0/25 gateway=192.190.2.1 comment="LAN Laterano"

# static yan
/ip dhcp-server lease add address=192.190.2.135 mac-address=<MAC-Static-Yan> server=dhcp-lan comment="Static Yan"

# misal
/ip dhcp-server lease add address=192.190.2.135 mac-address=02:42:29:3d:24:00 server=dhcp-lan comment="Static Yan"
```

## Semua Node

lakukan:

```bash
ip addr flush dev eth0
udhcpc -i eth0

# cek
ip -br addr
ip route
```

# Setup OSPF

## R1

```bash
/routing ospf
instance add name=ospf1 version=2 router-id=1.1.1.1
area add name=backbone area-id=0.0.0.0 instance=ospf1

/routing ospf interface-template
add area=backbone interfaces=ether1 passive comment="LAN RhodesIsland"
add area=backbone interfaces=ether5 passive comment="SW-Backbone"
add area=backbone interfaces=ether2 type=ptp comment="Link R1-R2"
add area=backbone interfaces=ether3 type=ptp comment="Link R1-R3"

/routing ospf instance
set [find name=ospf1] originate-default=if-installed
```

## R2

```bash
/routing ospf
instance add name=ospf1 version=2 router-id=2.2.2.2
area add name=backbone area-id=0.0.0.0 instance=ospf1

/routing ospf interface-template
add area=backbone interfaces=ether4 passive comment="LAN Ursus"
add area=backbone interfaces=ether5 passive comment="SW-Backbone"
add area=backbone interfaces=ether2 type=ptp comment="Link R1-R2"
add area=backbone interfaces=ether3 type=ptp comment="Link R2-R3"
```

## R3

```bash
/routing ospf
instance add name=ospf1 version=2 router-id=3.3.3.3
area add name=backbone area-id=0.0.0.0 instance=ospf1

/routing ospf interface-template
add area=backbone interfaces=ether4 passive comment="LAN Laterano"
add area=backbone interfaces=ether1 passive comment="LAN Yan"
add area=backbone interfaces=ether5 passive comment="SW-Backbone"
add area=backbone interfaces=ether2 type=ptp comment="Link R2-R3"
add area=backbone interfaces=ether3 type=ptp comment="Link R1-R3"
```

# Setup DNS, Nginx, dan SSH pada SRV-Yan

Seharusnya bagian ini hanya berbeda di instalasi servernya. Kalo di alpine menggunakan apk, kalau ubuntu pakai apt

```bash
# ping google dulu
ping -c 3 google.com

# kalo belum bisa tambah dns google
echo "nameserver 8.8.8.8" >> /etc/resolv.conf

# ubuntu, kalo gak ada bind coba bind9
sudo apt update && sudo apt install bind nginx openssh-server

# alpine
apk update && apk add bind nginx
apk update
apk upgrade
apk add --no-cache openssh-server
```

## DNS

### /etc/bind/named.conf

```bash
# menulis file named.conf
cat <<'EOF' > /etc/bind/named.conf
include "/etc/bind/named.conf.options";
include "/etc/bind/named.conf.local";
EOF
```

### /etc/bind/named.conf.options

```bash
# menulis named.conf.options
cat <<'EOF' > /etc/bind/named.conf.options
options {
    directory "/var/bind";
    listen-on { any; };
    listen-on-v6 { none; };
    allow-query { any; };
    recursion yes;
    allow-recursion {
        localhost;
        192.190.0.0/22;
    };
    allow-query-cache {
        localhost;
        192.190.0.0/22;
    };
    forwarders {
        1.1.1.1;
        8.8.8.8;
    };
    forward only;
    allow-transfer { none; };
    pid-file "/run/named/named.pid";
};
EOF
```

### /etc/bind/named.conf.local

```bash
cat <<'EOF' > /etc/bind/named.conf.local
zone "netics.org" {
    type master;
    file "/var/bind/pri/db.netics.org";
    allow-transfer { none; };
    allow-update { none; };
};
EOF
```

### /var/bind/pri/db.netics.org

```bash
mkdir -p /var/bind/pri

cat <<'EOF' > /var/bind/pri/db.netics.org
$TTL 86400

@ IN SOA ns1.netics.org. admin.netics.org. (
    2026121201
    3600
    1800
    604800
    86400
)

@   IN NS ns1.netics.org.

ns1 IN A 192.190.2.135
www IN A 192.190.2.135
EOF
```

Jalankan foreground:

```bash
named -g -c /etc/bind/named.conf
```

## Nginx

```bash
cat <<'EOF' > /root/nginx.conf
user root;
worker_processes 1;
pid /root/nginx.pid;
error_log /root/error.log;

events {
    worker_connections 1024;
}

http {
    default_type text/html;
    access_log /root/access.log;
    server {
        listen 80;
        server_name www.netics.org;
        root /root/html;
        index index.html;
    }
}
EOF
```

## HTML

```bash
cat <<'EOF' > /root/html/index.html
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>www.netics.org</title>

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            font-family: Arial, sans-serif;
            background: #f1f5f9;
            color: #1e293b;
        }

        .container {
            max-width: 600px;
            margin: 20px;
            padding: 45px 35px;
            text-align: center;
            background: white;
            border-radius: 12px;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.08);
        }

        h1 {
            margin-bottom: 15px;
            color: #2563eb;
            font-size: 2rem;
        }

        p {
            color: #64748b;
            line-height: 1.7;
        }

        .message {
            margin: 25px 0;
            font-size: 1.1rem;
            color: #334155;
        }

        .footer {
            margin-top: 30px;
            padding-top: 20px;
            border-top: 1px solid #e2e8f0;
            font-size: 0.9rem;
        }

        .highlight {
            font-weight: bold;
            color: #2563eb;
        }
    </style>
</head>

<body>
    <div class="container">
        <h1>Selamat! 🎉🎉</h1>

        <p class="message">
            Sudah berhasil menamatkan
            <span class="highlight">Praktikum Jarkom</span>!
        </p>

        <div class="footer">
            <p>
                Hosted on <span class="highlight">SRV-Yan</span><br>
                <span class="highlight">[Kasih kode kelompok kalian disini]</span>
            </p>
        </div>
    </div>
</body>
</html>

EOF
```

Jalankan foreground:

```bash
nginx -c /root/nginx.conf -g 'daemon off;'
```

## SSH

```bash


ssh-keygen -A
cp /etc/ssh/ssh_host_*_key /etc/ssh/ssh_host_*_key.pub /root/
cat > /root/sshd_config << 'EOF'
Port 22
ListenAddress 0.0.0.0
HostKey /root/ssh_host_rsa_key
HostKey /root/ssh_host_ed25519_key
PidFile /root/sshd.pid
PermitRootLogin yes
PasswordAuthentication yes
EOF
```

Lalu ganti password root sesuai device. Dan jalankan:

```bash
/usr/sbin/sshd -D -f /root/sshd_config
```

## Set Router DNS Nameserver

### R1

```bash
/ip dhcp-server network
set [find] dns-server=192.190.2.135
```

### R2

```bash
/ip dhcp-server network
set [find] dns-server=192.190.2.135
```

### R3

```bash
/ip dhcp-server network
set [find] dns-server=192.190.2.135
set [find] dns-server=192.190.2.135
```

# Setup Firewall

## Address List Semua router

```bash
/ip firewall address-list
add list=LAN-ROOMS address=192.190.0.0/24 comment="RhodesIsland"
add list=LAN-ROOMS address=192.190.1.0/24 comment="Ursus"
add list=LAN-ROOMS address=192.190.2.0/25 comment="Laterano"
add list=LAN-ROOMS address=192.190.2.128/27 comment="Yan"
```

## Filter

```bash
/ip firewall filter

add chain=forward action=accept connection-state=established,related comment="Allow Established Related"

add chain=forward action=drop connection-state=invalid comment="Drop Invalid"


# 1. Semua ruang -> SRV-Yan: DNS UDP 53
add chain=forward action=accept src-address-list=LAN-ROOMS dst-address=192.190.2.135 protocol=udp dst-port=53 comment="Allow DNS UDP to SRV-Yan"

# 1. Semua ruang -> SRV-Yan: DNS TCP 53 dan HTTP TCP 80
add chain=forward action=accept src-address-list=LAN-ROOMS dst-address=192.190.2.135 protocol=tcp dst-port=53,80 comment="Allow DNS TCP and HTTP to SRV-Yan"

# 1. Semua ruang -> SRV-Yan: ICMP
add chain=forward action=accept src-address-list=LAN-ROOMS dst-address=192.190.2.135 protocol=icmp comment="Allow ICMP to SRV-Yan"

# 2. SSH hanya dari RhodesIsland
add chain=forward action=accept src-address=192.190.0.0/24 dst-address=192.190.2.135 protocol=tcp dst-port=22 comment="Allow SSH RhodesIsland to SRV-Yan"


# 3. Drop semua layanan lain menuju SRV-Yan
add chain=forward action=drop src-address-list=LAN-ROOMS dst-address=192.190.2.135 comment="Drop Other Services to SRV-Yan"

# 4. Ursus -> seluruh tujuan selain SRV-Yan: drop
add chain=forward action=drop src-address=192.190.1.0/24 dst-address=!192.190.2.135 comment="Block Ursus to All Except SRV-Yan"

# 5. RhodesIsland -> Ursus: semua layanan diizinkan
add chain=forward action=accept src-address=192.190.0.0/24 dst-address=192.190.1.0/24 comment="Allow RhodesIsland to Ursus"

# 5. Laterano -> Ursus: semua layanan diizinkan
add chain=forward action=accept src-address=192.190.2.0/25 dst-address=192.190.1.0/24 comment="Allow Laterano to Ursus"
```

# Test

## RhodesIsland ke Yan (no. 1 + no. 2)

```bash
# ICMP
ping -c 3 192.190.2.135

# DNS UDP
nslookup www.netics.org 192.190.2.135

# DNS TCP
dig +tcp @192.190.2.135 www.netics.org

# HTTP
curl -v http://192.190.2.135/

# SSH
nc -zvw 3 192.190.2.135 22
```

Semuanya berhasil

## Selain RhodesIsland ke Yan (no. 1)

```bash
# ICMP
ping -c 3 192.190.2.135

# DNS UDP
nslookup www.netics.org 192.190.2.135

# DNS TCP
dig +tcp @192.190.2.135 www.netics.org

# HTTP
curl -v http://192.190.2.135/

# SSH
nc -zvw 3 192.190.2.135 22
```

Hanya SSH yang gagal

## Laterano dan RhodesIsland full access ke Ursus

di ursus

```bash
nc -l -p 8080
```

Lalu di Laterano dan RhodesIsland

```bash
nc -zvw 3 192.190<ip_eth0_ursus> 8080
```

## Ursus selain ke SRV-Yan

```bash
ping -c 3 192.190<ip_eth0_rhodesisland>

ping -c 3 192.190<ip_eth0_laterano>

ping -c 3 1.1.1.1
```

Semuanya gagal

# Cara Export RSC File ke device kita

1. Export File Router

```bash
/export file=R1 # menjadi R1.rsc
```

2. Hubungkan salah satu router ke NAT, misal di sini adalah R1.
3. Transfer semua file konfig ke R1 dengan cara:

```bash
/tool fetch address=<ip_R1_ether_selain_lan_sembarang> mode=sftp upload=yes user=admin password=<password_R1> src-path=R3.rsc dst-path=R3.rsc
```

Pada router lain. <br>

Contoh: R1 ether2 (Link R1-R2) untuk transfer dari R2, no password, jalankan ini pada R2:

```bash
/tool fetch address=192.190.2.201 mode=sftp upload=yes user=admin password="" src-path=R2.rsc dst-path=R2.rsc
```

Lalu cek pada R1, pastikan R2.rsc sudah ada:

```bash
/file print
```

4. Setelah semua config file pada R1, transfer ke GNS3 VM dengan menjalankan script ini pada GNS3 VM:

```bash
# test 1 file misal R1.rsc
scp admin@<ip_ether_R1_ke_Nat>:R1.rsc /home/gns3
```

Contoh: di sini ether4 R1 terhubung ke NAT mendapat IP `192.168.122.16` maka di GNS3 VM:

```bash
scp admin@192.168.122.16:R1.rsc /home/gns3
```

5. Transfer ke host dengan scp:

```bash
scp "gns3@<ip_vm>:/home/gns3/*.rsc" /path/to/folder
```

Misal IP GNS3 VM aku `192.168.17.129` dan aku simpan di current working dir, maka:

```bash
scp "gns3@192.168.17.129:/home/gns3/*.rsc" .
```

Selesai.
