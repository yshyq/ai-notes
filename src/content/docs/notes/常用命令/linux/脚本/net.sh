#!/bin/sh
echo 'ETHTOOL_OPTS="-G ${DEVICE} rx 4096 tx 4096"' >> /etc/sysconfig/network-scripts/ifcfg-enp129s0f0
echo 'ETHTOOL_OPTS="-G ${DEVICE} rx 4096 tx 4096"' >> /etc/sysconfig/network-scripts/ifcfg-enp130s0f0
systemctl restart network
ethtool -g enp130s0f0
ethtool -g enp129s0f0
