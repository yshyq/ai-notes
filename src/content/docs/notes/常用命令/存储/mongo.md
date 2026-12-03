---
title: "mongo"
date: 2024-02-18
description: "<!-- 启停 --"
tags: [运维, 命令]
---
<!-- 启停 -->

<!-- 连接 -->
mongo -u lanxin -p*** --authenticationDatabase admin



mongo查询可以是否存在：
use 库名
show tables查询表
db.im_msg.find({key:"o#3064064.a#13451264|o#3064064.u#9855232-69487"}).pretty()


mongo连接数：db.serverStatus().connections;  redis连接数：info


mongod分片启动顺序：
1.mongo_config
2.mongo_shard
3.mongo_mongos