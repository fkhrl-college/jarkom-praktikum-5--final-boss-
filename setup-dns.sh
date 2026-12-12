#!/bin/sh

set -eu 

# install
sudo apt update && sudo apt install bind9 

# menulis file named.conf
cat <<'EOF' > /etc/bind/named.conf
include "/etc/bind/named.conf.options";
include "/etc/bind/named.conf.local";
EOF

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

# menulis named.conf.local
cat <<'EOF' > /etc/bind/named.conf.local
zone "netics.org" {
    type master;
    file "/var/bind/pri/db.netics.org";
    allow-transfer { none; };
    allow-update { none; };
};
EOF

# menulis db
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