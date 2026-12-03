export gateway=`route -n | awk '{print $2}' | grep 10.252`
export yw_ip=`ifconfig|grep 10.252|awk '{print $2}'`

#config the bond1's ip.need login the bm
sed -i "/IPADDR/c\IPADDR=$yw_ip" /etc/sysconfig/network-scripts/ifcfg-bond1
sed -i "/GATEWAY/c\GATEWAY=$gateway" /etc/sysconfig/network-scripts/ifcfg-bond1
sed -i "/NETMASK/c\NETMASK=255.255.255.0" /etc/sysconfig/network-scripts/ifcfg-bond1
sed -i '/BOOTPROTO/c\BOOTPROTO=static' /etc/sysconfig/network-scripts/ifcfg-bond1
systemctl restart network