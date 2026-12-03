---
title: "docker"
date: 2026-12-03
description: "通过linux进程查找docker里的服务："
tags: [运维, 命令]
---
通过linux进程查找docker里的服务：

```
ps aux | grep 123432

cat /proc/[PID]/cgroup
```

找到1:name=systemd:/docker/[CONTAINER_ID]，前12个

k8s pod的话： 

<img src="D:\常用命令\image-20231202220924939.png" alt="image-20231202220924939" style="zoom:50%;" />

![](/images/notes/docker-net.png)

docker ps | grep CONTAINER_ID



docker stats  查看docker容器运行状态

查看镜像构建的历史和步骤：

```
docker history image_name

docker history --no-trunc image_name(结果更全)
```

删除桥接：

```
sudo ip link set dev br0 down
sudo ip link delete br0 type bridge
```

如果有brctl

如果有brctl

```
sudo brctl delbr br0
```

docker清理空间

```
# 删除所有悬空镜像（推荐）
docker image prune -f

# 或使用组合命令
docker rmi $(docker images -f "dangling=true" -q)

# 删除所有悬空镜像（推荐）
docker image prune -f

# 或使用组合命令
docker rmi $(docker images -f "dangling=true" -q)

# 仅删除未使用的镜像、容器、网络（保留 volumes）
docker system prune -f

# 彻底清理（包括未被引用的镜像和 volumes，需谨慎！）
docker system prune -a --volumes -f

# 删除 1 周前创建的镜像
docker image prune -a --filter "until=168h"

# 删除名称含 "none" 的镜像（通常为悬空镜像）
docker images | grep '<none>' | awk '{print $3}' | xargs docker rmi
```





修改网段daemon.json

```
{
  "bip": "192.0.2.11/24",
  "default-address-pools": [
    {"base": "172.10.0.0/16", "size": 24}
  ]
}
```





docker创建固定网段的网络

```
docker network create \
  --driver overlay \
  --subnet 192.0.2.6/24 \
  --gateway 192.0.2.7 \
  my_swarm_net
  
  
docker network create \
  --driver bridge \
  --subnet 192.0.2.20/16 \
  --gateway 192.0.2.21 \
  my_fixed_net
```

```
networks:
  my_swarm_net:
    external: true  # 引用预先创建好的 Swarm overlay 网络
```





完整stack日志：

docker service ps <你的服务名> --no-trunc





\# 给节点打上标签 docker node update --label-add env=prod <节点ID或主机名> # 验证标签是否生效 docker node inspect <节点ID> | grep -A 5 Labels