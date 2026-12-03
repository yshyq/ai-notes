---
title: "etcd"
date: 2026-12-03
description: "<!-- 启停--"
tags: [运维, 命令]
---
<!-- 启停-->

```
systemctl start/stop etcd
kubectl delete pod -n kube-system etcd*
```

<!-- 常用命令 -->
#### 设置环境变量
```
export ETCDCTL_API=3
export etc="etcdctl --endpoints=** --cacert=** --cert=** --key=**" 
```

#### 健康情况
```
etcdctl --endpoints=** --cacert=** --cert=** --key=**  endpoint health 
/home/s/bin/etcdctl --endpoints=https://170.100.136.206:2381 --cacert=/home/s/cert/etcd/ca.pem --cert=/home/s/cert/etcd/client.pem --key=/home/s/cert/etcd/client-key.pem endpoint health
```

#### 查询etc里信息
```
$etc get / --prefix
```

#### 只查看key
```
$etc get lx.p --prefix  --keys-only
```

#### 查看member
```
$etc member list
```

%   查看k8s configmap相关信息（其他类似推）

```
$etc get /registry/configmaps/kube-system/kube-proxy --prefix  -w json | python -m json.tool
```

#### watch实时监控值变化

```
 /home/s/bin/etcdctl  --endpoints=https://192.0.2.41:2381,https://192.0.2.40:2381,https://192.0.2.42:2381  --cacert=ca.pem --cert=client.pem --key=client-key.pem watch lanxin --prefix
```

####  <!-- 蓝信查看注册信息(工作环境，无需关注) -->

```
$etc --key=etcd-key --prefix=true get lanxin.naming 
```

##

<!-- 处理etcd异常节点办法，数据大小差别很大情况 ，也可能数据大小一样的-->
export ETCDCTL_API=3

#### 备份
```
etcdctl --endpoints=** --cacert=** --cert=** --key=** snapshot save /home/s/backup/etcdsnapshot.db;
```

#### 查询节点
```
etcdctl --endpoints=** --cacert=** --cert=** --key=**  member list
```

#### 查看主etcd
```
etcdctl --endpoints=** --cacert=** --cert=** --key=**  endpoint status
```

#### move leader ：
```
etcdctl --endpoints=** --cacert=** --cert=** --key=**  move-leader  name
```

#### 备份数据目录：
`cp -a /var/lib/etcd /var/lib/etcd.2023.bak`

#### 停异常服务节点
`systemctl stop etcd`

#### etcd删除节点：
`etcdctl --endpoints=** --cacert=** --cert=** --key=**   member remove name`

#### 删除目录：
`rm -rf /var/lib/etcd/member/`

#### 加入集群：
###### 注意配置：
```initial-cluster: "11.0.1.149=https://11.0.1.149:2380,11.0.1.150=https://11.0.1.150:2380,11.0.1.151=https://11.0.1.151:2380"
initial-cluster-state: 'existing' 
etcdctl --endpoints=** --cacert=** --cert=** --key=**  member add name --peer-urls=https://ip:2380```
```

#### 启动节点：
`systemctl start etcd`

 ## 备份

```export ETCDCTL_API=3
etcdctl --endpoints=** --cacert=** --cert=** --key=** snapshot save /home/s/backup/etcdsnapshot.db;```
```



