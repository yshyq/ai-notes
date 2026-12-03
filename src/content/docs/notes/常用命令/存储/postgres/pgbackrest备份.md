---
title: "pgbackrest备份"
date: 2026-03-31
description: "1.查看备份信息"
tags: [运维, 命令]
---
1.查看备份信息

```
pgbackrest --stanza=demo info
```

2.备份前准备

```
#创建备份目录
pgbackrest --stanza=demo  stanza-create
#check
pgbackrest --stanza=demo check
```



3.备份

```
#差异备份
pgbackrest --stanza=demo backup --type=diff
#全量备份
pgbackrest --stanza=demo backup --type=full
#增量备份
pgbackrest --stanza=demo backup --type=incr
```

4.数据恢复

```
建议先停服
#时间点恢复
pgbackrest --stanza=demo restore \
  --type=time \
  --target="2026-03-31 15:40:00" \
  --target-action=promote
#恢复指定新目录
pgbackrest --stanza=demo restore \
  --type=time \
  --target="2026-03-31 15:40:00" \
  --pg1-path=/var/lib/postgresql/data_restored
  
#恢复最新可用状态
pgbackrest --stanza=demo restore \
  --type=immediate \
  --target-action=promote
  
#通过事务id恢复（通过pg_waldump 分析日志）
pgbackrest --stanza=demo restore \
  --type=lsn \
  --target="0/1234567" \
  --target-action=promote
```

**参数解释：**

- `--type=time`：指定恢复类型为时间点恢复。
- `--target="..."`：指定具体的恢复时间点（格式通常为 `YYYY-MM-DD HH:MM:SS`）。
- `--target-action=promote`：告诉 pgBackRest 在恢复到指定时间点后，将数据库提升为**可读写模式**（而不是保持只读或暂停）





推送一个wal文件

````
pgbackrest --stanza=demo archive-push /var/lib/postgresql/data/pg_wal/000000010000000000000037
````





其他查看

```
#归档命令
SHOW archive_command;
#查看归档是否开启
SHOW archive_mode;
#强制切换 WAL（触发新的归档）：
SELECT pg_switch_wal();
```

