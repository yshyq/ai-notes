---
title: "添加dns"
date: 2024-05-30
description: "<!-- 说明：针对ubuntu22.04版本 --"
tags: [运维, 命令]
---
<!-- 说明：针对ubuntu22.04版本 -->

## 方法一：
 ### vi /etc/netplan/00-installer-config.yaml
root@ubuntu:~# cat /etc/netplan/00-installer-config.yaml
 ```
 # This is the network config written by 'subiquity'
network:
  ethernets:
    ens160:
      dhcp4: true
      nameservers: 
        addresses: [8.8.8.8,114.114.114.114]
  version: 2
 ```


 ### root@ubuntu:~# netplan apply
```
** (generate:27955): WARNING **: 08:23:03.971: Permissions for /etc/netplan/00-installer-config.yaml are too open. Netplan configuration should NOT be accessible by others.
WARNING:root:Cannot call Open vSwitch: ovsdb-server.service is not running.

** (process:27953): WARNING **: 08:23:04.414: Permissions for /etc/netplan/00-installer-config.yaml are too open. Netplan configuration should NOT be accessible by others.

** (process:27953): WARNING **: 08:23:04.858: Permissions for /etc/netplan/00-installer-config.yaml are too open. Netplan configuration should NOT be accessible by others.

** (process:27953): WARNING **: 08:23:04.858: Permissions for /etc/netplan/00-installer-config.yaml are too open. Netplan configuration should NOT be accessible by others.
```

## 方法二:
### 编辑etc/systemd/resolved.conf
添加
` DNS=8.8.8.8 8.8.4.4 `
重启服务
` systemctl restart systemd-resolved`





