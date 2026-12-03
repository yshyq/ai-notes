---
title: "ceph"
date: 2024-02-18
description: "<!-- 手动分片 --"
tags: [运维, 命令]
---


#### 查看桶的object、shared等信息：
```
radosgw-admin bucket limit check | sed 's/^\[//' | sed '$s/\]//' | sed '/^$/d'
radosgw-admin bucket stats --bucket {bucket_name}
```

#### 查看pool信息
```
ceph osd pool ls detail
```

#### ceph健康情况
```
ceph health
ceph -s
```

#### 查看pg信息
```
ceph pg stat
```

#### 查看pool使用情况
```
ceph df
```

<!-- 手动分片 -->
#### 将变量 rgw dynamic resharding 设置为 false（默认为 true），关闭自动分片；每个分片可存储的对象数量由该变量控制，rgw max objs per shard，默认是十万；自动分片线程扫描的间隔可以通过 rgw reshard thread interval 选项配置，默认为十分钟。
```
cat /etc/ceph/ceph.conf 
rgw_dynamic_resharding = false
rgw_max_objs_per_shard = ****

systemctl restart ceph-radosgw
```

#### 重要：RGW 动态 bucket 分片, 自动分片建议关闭，因为buket存储对象过多时，自动分片时候会导致bucket写操作阻塞。
#### 重要： 单分片默认超过10w会禁止写入
<!-- 0 block_while_resharding ERROR: bucket is still resharding, please retry
0 NOTICE: resharding operation on bucket index detected, blocking -->

#### 手动进行分片
```
radosgw-admin reshard add --bucket=<bucket> --num-shards=<num_shards>

### 
```

#### 查看全部规划中的分片操作
```
radosgw-admin reshard list
```

#### 手动执行规划的分片操作
```
radosgw-admin reshard process
```

#### 取消规划中且未开始的分片操作
```
radosgw-admin reshard cancel --bucket=<bucket>
```

#### 查看resharding
```
radosgw-admin reshard status --bucket <bucket_name>
```

参考官网：
 https://ceph.com/community/new-luminous-rgw-dynamic-bucket-sharding/
 https://docs.ceph.com/en/latest/radosgw/dynamicresharding/#configuration
