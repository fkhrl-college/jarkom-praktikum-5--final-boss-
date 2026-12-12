# 2026-12-12 04:47:09 by RouterOS 7.24.6
# system id = NC4IRwC6hpJ
#
/interface ethernet
set [ find default-name=ether1 ] disable-running-check=no
set [ find default-name=ether2 ] disable-running-check=no
set [ find default-name=ether3 ] disable-running-check=no
set [ find default-name=ether4 ] disable-running-check=no
set [ find default-name=ether5 ] disable-running-check=no
/ip pool
add name=pool-lan ranges=192.190.0.6-192.190.0.254
/ip dhcp-server
add address-pool=pool-lan interface=ether1 lease-time=1h name=dhcp-lan
/routing ospf instance
add name=ospf1 originate-default=if-installed router-id=1.1.1.1
/routing ospf area
add instance=ospf1 name=backbone
/ip address
add address=192.190.0.1/24 comment="LAN RhodesIsland" interface=ether1 \
    network=192.190.0.0
add address=192.190.2.193/30 comment="Link R1-R3" interface=ether3 network=\
    192.190.2.192
add address=192.190.2.201/30 comment="Link R1-R2" interface=ether2 network=\
    192.190.2.200
add address=192.190.2.161/27 comment=SW-Backbone interface=ether5 network=\
    192.190.2.160
/ip dhcp-client
add interface=ether1 name=client1
add comment="uplink ke Node NAT" interface=ether4 name=client2
/ip dhcp-server network
add address=192.190.0.0/24 comment="LAN RhodesIsland" dns-server=\
    192.190.2.135 gateway=192.190.0.1
/ip firewall address-list
add address=192.190.0.0/24 comment=RhodesIsland list=LAN-ROOMS
add address=192.190.1.0/24 comment=Ursus list=LAN-ROOMS
add address=192.190.2.0/25 comment=Laterano list=LAN-ROOMS
add address=192.190.2.128/27 comment=Yan list=LAN-ROOMS
/ip firewall filter
add action=accept chain=forward comment="Allow Established Related" \
    connection-state=established,related
add action=drop chain=forward comment="Drop Invalid" connection-state=invalid
add action=accept chain=forward comment="Allow DNS UDP to SRV-Yan" \
    dst-address=192.190.2.135 dst-port=53 protocol=udp src-address-list=\
    LAN-ROOMS
add action=accept chain=forward comment="Allow DNS TCP and HTTP to SRV-Yan" \
    dst-address=192.190.2.135 dst-port=53,80 protocol=tcp src-address-list=\
    LAN-ROOMS
add action=accept chain=forward comment="Allow ICMP to SRV-Yan" dst-address=\
    192.190.2.135 protocol=icmp src-address-list=LAN-ROOMS
add action=accept chain=forward comment="Allow SSH RhodesIsland to SRV-Yan" \
    dst-address=192.190.2.135 dst-port=22 protocol=tcp src-address=\
    192.190.0.0/24
add action=drop chain=forward comment="Drop Other Services to SRV-Yan" \
    dst-address=192.190.2.135 src-address-list=LAN-ROOMS
add action=drop chain=forward comment="Block Ursus to All Except SRV-Yan" \
    dst-address=!192.190.2.135 src-address=192.190.1.0/24
add action=accept chain=forward comment="Allow RhodesIsland to Ursus" \
    dst-address=192.190.1.0/24 src-address=192.190.0.0/24
add action=accept chain=forward comment="Allow Laterano to Ursus" \
    dst-address=192.190.1.0/24 src-address=192.190.2.0/25
/ip firewall nat
add action=masquerade chain=srcnat comment="NAT internet via ether4" \
    out-interface=ether4
/routing ospf interface-template
add area=backbone comment="LAN RhodesIsland" interfaces=ether1 passive
add area=backbone comment=SW-Backbone interfaces=ether5 passive
add area=backbone comment="Link R1-R2" interfaces=ether2 type=ptp
add area=backbone comment="Link R1-R3" interfaces=ether3 type=ptp
/system identity
set name=R1
