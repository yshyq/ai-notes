---
title: "dblink"
date: 2026-12-03
description: "1. 数据同步："
tags: [运维, 命令]
---
```
#安装模块\c 数据库  ，切换到要安装此插件的数据库
CREATE EXTENSION IF NOT EXISTS dblink;

#查询已安装的
SELECT * FROM pg_extension WHERE extname = 'dblink';

#建立连接
SELECT dblink_connect('my_dblink', 'dbname=mydb user=myuser password=<your-password> host=192.0.2.28 port=5432');

'dbname=remote_db user=remote_user host=remote_host port=remote_port password=<your-password>'

#查询已经建立的连接
SELECT * FROM dblink_get_connections();

#执行查询
SELECT * FROM dblink('my_dblink', 'SELECT * FROM mytable') AS t(col1 int, col2 text);

#断开连接
SELECT dblink_disconnect('my_dblink');
```



举例：

```
SELECT dblink_connect('my_dblink', 'dbname=gct_platform user=postgres password=<your-password> host=192.0.2.43 port=5432');

select * from dblink('my_dblink','select id from databasechangeloglock') as remote_date(id INT);

```



说明：

1. **数据同步**：

   dblink可以用于在不同的数据库之间同步数据，实现数据的集中管理和共享。

2. **分布式查询**：

   通过dblink，可以在多个数据库之间执行分布式查询，提高查询性能和扩展性。

3. **跨数据库操作**：

   dblink允许在一个数据库中操作另一个数据库的数据，方便数据的处理和操作

