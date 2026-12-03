---
title: "harbor"
date: 2026-12-03
description: "docker login ip:port 报错："
tags: [运维, 命令]
---


docker login ip:port 报错：

Error response from daemon: Get https://: http: server gave HTTP response to HTTPS client

解决：

vi /etc/docker/daemon.json

```
{
  "insecure-registries": ["ip:8000"]
}

```



#### 对接k8s

```
kubectl create secret docker-registry harbor-login-registry --docker-email=dd@example --docker-username=admin --docker-password=<your-password> --docker-server=192.0.2.37:8000	

```

```
imagePullSecrets: # 使用密码登录
      - name: harbor-login-registry

```

