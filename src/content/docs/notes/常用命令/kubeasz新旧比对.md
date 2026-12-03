---
title: "kubeasz新旧比对"
date: 2024-10-30
description: "1.calico 旧的配置brid写错了，需要改正"
tags: [运维, 命令]
---
1.calico 旧的配置brid写错了，需要改正





2.旧的打label有问题（没什么影响）



3.containers旧的多了配置：roles/containerd/templates/config.toml.j2

 /etc/containerd/config.toml

```
  [plugins."io.containerd.runtime.v2.task"]
    platforms = ["linux/amd64"]
```



4.flannel模板有区别（没使用此网络， 暂时不管）



5.roles/kube-master/tasks/main.yml，

kube-node也没有

新的少了ctr文件的分发



6.新的kube-node多了

ubuntu有/run/systemd/resolve/resolv.conf ， 会替换默认的

功能： kubelet 使用 systemd-resolved 提供的 DNS 解析服务

```
- name: 检查文件/run/systemd/resolve/resolv.conf
  stat: path="/run/systemd/resolve/resolv.conf"
  register: resolv
  tags: upgrade_k8s, restart_node

- name: 替换resolvConf 配置
  lineinfile:
    dest: /var/lib/kubelet/config.yaml
    state: present
    regexp: 'resolvConf'
    line: 'resolvConf: /run/systemd/resolve/resolv.conf'
  when: "resolv.stat.isreg is defined"
  tags: upgrade_k8s, restart_node
```



7.新kube-node kube-proxy-config.yaml.j2多了

```
{% if PROXY_MODE == "ipvs" %}
ipvs:
  excludeCIDRs: null   ---这个参数用于指定一组 CIDR（无类别域间路由）地址范围
  minSyncPeriod: 0s  --个参数设置了 IPVS 规则同步的最小周期
  scheduler: ""  ---这个参数用于指定 IPVS 使用的调度算法。调度算法决定了如何将请求分发到后端 Pod。在您的配置中，此参数被设置为空字符串 ""，这通常意味着将使用 IPVS 的默认调度算法（可能是 rr 轮询或 wrr 加权轮询，具体取决于 IPVS 的版本和配置）
  strictARP: {{ ENABLE_IPVS_STRICT_ARP }}  -- 个参数用于控制 IPVS 是否启用严格 ARP（地址解析协议）模式。严格 ARP 模式可以防止 IPVS 在后端 Pod 发生迁移时向错误的 MAC 地址发送流量。
  syncPeriod: 30s  --这个参数设置了 IPVS 规则同步的周期
  tcpFinTimeout: 0s  --这个参数设置了 TCP FIN 包的超时时间。0s 表示没有设置特定的超时时间，将使用 IPVS 的默认设置。
  tcpTimeout: 0s  --这个参数设置了 TCP 连接的超时时间。同样，0s 表示使用 IPVS 的默认设置
  udpTimeout: 0s  --这个参数设置了 UDP 数据包的超时时间。0s 也表示使用 IPVS 的默认设置
{% endif %}
```



8.roles/kube-node/templates/kubelet-config.yaml.j2 有区别， 影响不大



9.kube-node  kubelet.service.j2有区别，问题待定

与cgroup有关系



10.roles/kube-node/vars/main.yml



11.roles/kube-ovn/tasks/main.yml 网络，不管



12.roles/kube-ovn/templates/coredns.yaml.j2 网络，不管





13.roles/kube-ovn/templates/crd.yaml.j2网络，不管   。。。。



14.roles/prepare/tasks/common.yml

新的多的内容

解释：当 `fs.may_detach_mounts` 设置为 1 时，它允许在文件系统挂载点仍然被某些进程使用的情况下卸载该挂载点。这在某些情况下对于容器化应用的资源管理可能是有用的，尤其是在处理一些由于文件系统繁忙而无法正常卸载的挂载点时

`net.ipv4.tcp_tw_recycle` 设置为 1（启用）时，Linux 内核会尝试更快地回收处于 TIME-WAIT 状态的连接，不建议开启

```
- name: 查看是否需要设置 fs.may_detach_mounts
  stat:
    path: /proc/sys/fs/may_detach_mounts
    get_attributes: no
    get_checksum: no
    get_mime: no
  register: fs_may_detach_mounts
  ignore_errors: true

- name: 当需要时，设置 fs.may_detach_mounts 为 1
  sysctl:
    sysctl_file: "/etc/sysctl.d/95-k8s-sysctl.conf"
    name: fs.may_detach_mounts
    value: 1
    state: present
    reload: yes
  when: fs_may_detach_mounts.stat.exists|bool

- name: 查看是否需要设置 net.ipv4.tcp_tw_recycle
  stat:
    path: /proc/sys/net/ipv4/tcp_tw_recycle
  register: tcp_tw_recycle
  ignore_errors: true

- name: 设置tcp_tw_recycle
  sysctl:
    sysctl_file: "/etc/sysctl.d/95-k8s-sysctl.conf"
    name: net.ipv4.tcp_tw_recycle
    value: 0
    state: present
    reload: yes
  when: tcp_tw_recycle.stat.exists|bool
```



15.roles/prepare/tasks/main.yml  影响不大



16.roles/prepare/tasks/offline.yml



17.roles/prepare/tasks/suse.yml 暂时不管



18.roles/prepare/tasks/ubuntu.yml  不影响



19.roles/prepare/templates/95-k8s-sysctl.conf.j2



20.roles/prepare/vars/main.yml

新版本少了配置，不过roles/prepare/tasks/common.yml ，新版本有加，不影响

```
{% if KERNEL_VER|float < 4.12 %}
net.ipv4.tcp_tw_recycle = 0
{% endif %}
```



22.tools/kubectl-node_shell

新版本新增

23.tools/yc-ssh-key-copy.sh