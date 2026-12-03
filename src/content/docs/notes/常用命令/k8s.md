---
title: "k8s"
date: 2026-09-26
description: "kubectl set image deploy nginx nginx=nginx:1.9.1"
tags: [运维, 命令]
---

## 更新镜像
`kubectl set image deploy nginx nginx=nginx:1.9.1`

#### 导入镜像：

` ctr -n k8s.io image import /tmp/gra.tar.gz `

#### 导出镜像：

`ctr  -n k8s.io images  export rocketmq.tar.gz ccr.ccs.tencentyun.com/gct_dev/rocketmq:5.1.3`

#### 直接拉取镜像（带上账号密码）：
`ctr -n k8s.io image pull --user 100016814034:gct??2020 ccr.ccs.tencentyun.com/gct_dev/graalvm-ce-js:libreoffice1`

#### 设置默认存储

` kubectl patch storageclass storage-nfs -p '{"metadata": {"annotations":{"storageclass.kubernetes.io/is-default-class":"true"}}}'`

#### 查看具体时间的日志：
`journalctl  -u kubelet --since "2024-04-01  10:00:00"`



#### 配置pause镜像地址：配置Containerd



```
vim /etc/containerd/config.toml

sandbox_image = "gctchina.local:5000/easzlab/pause:3.9"

[plugins."io.containerd.grpc.v1.cri".registry.configs."test.registry.com".tls] # test.registry.com harbor地址
  insecure_skip_verify = true # 跳过tls认证
```



删除无用镜像：

 crictl rmi --prune

####  **清理构建缓存 (Build Cache)**，这是最安全且能释放最多空间的操作

docker builder prune -a -f



### 将 Secret 绑定到 default ServiceAccount（推荐）

```
kubectl patch serviceaccount default -n gct-edhr -p '{"imagePullSecrets": [{"name": "docker-registry"}]}'
```





解决java服务内存无限增长：

```
      - env:
        - name: MALLOC_ARENA_MAX
          value: "4"

```





```
查看容器使用资源情况： crictl stats --all
```

