---
title: "WAL归档恢复数据"
date: 2025-02-14
description: "1.确认wal归档已启用"
tags: [运维, 命令]
---
1.确认wal归档已启用

```
wal_level = replica
archive_mode = on
archive_command = 'cp %p /path/to/wal_archive/%f'
```



2.创建基础备份

```
pg_basebackup -D /path/to/backup -Ft -z -Xs -P
```

#!/bin/bash
sudo -u postgres pg_basebackup -D /data/basebackup/`date +"%Y-%m-%d"` -Ft -Xs -Z 6 -P

3.停止数据库



4.清空数据库数据目录

rm -rf data

5.还原基础备份

```
tar -xzf /path/to/backup/base.tar.gz -C /path/to/pgdata
```



6.配置恢复参数

```
restore_command = 'cp /path/to/wal_archive/%f %p'
recovery_target_time = 'YYYY-MM-DD HH:MI:SS'  # 可选，指定恢复时间点
```

注意：时间可以通过log内容，判断恢复时间点

7.创建恢复标志文件

```
touch /path/to/pgdata/recovery.signal
```

8.启动数据库



9.查看日志

```
root@paas-test-ubuntu:/data/pgdata1/log# tail -f postgresql-2025-02-08_171623.log 
cp: cannot stat '/data1/pgbak/wal_archive1/00000002.history': No such file or directory
2025-02-08 17:16:23.392 CST [29] LOG:  starting point-in-time recovery to 2025-02-08 17:05:00+08
2025-02-08 17:16:23.421 CST [29] LOG:  restored log file "000000010000000000000002" from archive
2025-02-08 17:16:23.588 CST [29] LOG:  redo starts at 0/2000028
2025-02-08 17:16:23.588 CST [29] LOG:  consistent recovery state reached at 0/2000138
2025-02-08 17:16:23.590 CST [1] LOG:  database system is ready to accept read-only connections
2025-02-08 17:16:23.622 CST [29] LOG:  restored log file "000000010000000000000003" from archive
2025-02-08 17:16:23.640 CST [29] LOG:  recovery stopping before commit of transaction 742, time 2025-02-08 17:05:22.550082+08
2025-02-08 17:16:23.640 CST [29] LOG:  pausing at the end of recovery
2025-02-08 17:16:23.640 CST [29] HINT:  Execute pg_wal_replay_resume() to promote.

```



补充：

查看归档日志文件内容：

可以结合日志文件， 通过时间大概判断位置；

tx:  

recovery_target_xid = '754'     # the transaction ID up to which recovery will proceed

时间：

recovery_target_time = 'YYYY-MM-DD HH:MI:SS'

```
root@998c7eaedf51:/var/lib/postgresql/data/pg_wal# pg_waldump 000000010000000000000005
rmgr: XLOG        len (rec/tot):    114/   114, tx:          0, lsn: 0/05000028, prev 0/0400C160, desc: CHECKPOINT_SHUTDOWN redo 0/5000028; tli 1; prev tli 1; fpw true; xid 0:754; oid 32768; multi 1; offset 0; oldest xid 727 in DB 1; oldest multi 1 in DB 1; oldest/newest commit timestamp xid: 0/0; oldest running xid 0; shutdown
rmgr: XLOG        len (rec/tot):     30/    30, tx:          0, lsn: 0/050000A0, prev 0/05000028, desc: NEXTOID 40960
rmgr: Heap        len (rec/tot):     54/  3114, tx:        754, lsn: 0/050000C0, prev 0/050000A0, desc: INSERT off 13 flags 0x00, blkref #0: rel 1664/0/1262 blk 0 FPW
rmgr: Btree       len (rec/tot):     53/   361, tx:        754, lsn: 0/05000CF0, prev 0/050000C0, desc: INSERT_LEAF off 4, blkref #0: rel 1664/0/2671 blk 1 FPW
rmgr: Btree       len (rec/tot):     53/   313, tx:        754, lsn: 0/05000E60, prev 0/05000CF0, desc: INSERT_LEAF off 11, blkref #0: rel 1664/0/2672 blk 1 FPW
rmgr: Standby     len (rec/tot):     54/    54, tx:          0, lsn: 0/05000FA0, prev 0/05000E60, desc: RUNNING_XACTS nextXid 755 latestCompletedXid 753 oldestRunningXid 754; 1 xacts: 754
rmgr: XLOG        len (rec/tot):    114/   114, tx:          0, lsn: 0/05000FD8, prev 0/05000FA0, desc: CHECKPOINT_ONLINE redo 0/5000FA0; tli 1; prev tli 1; fpw true; xid 0:755; oid 40960; multi 1; offset 0; oldest xid 727 in DB 1; oldest multi 1 in DB 1; oldest/newest commit timestamp xid: 0/0; oldest running xid 754; online
rmgr: Database    len (rec/tot):     42/    42, tx:        754, lsn: 0/05001050, prev 0/05000FD8, desc: CREATE copy dir 1663/1 to 1663/32768
rmgr: Standby     len (rec/tot):     54/    54, tx:          0, lsn: 0/05001080, prev 0/05001050, desc: RUNNING_XACTS nextXid 755 latestCompletedXid 753 oldestRunningXid 754; 1 xacts: 754
rmgr: XLOG        len (rec/tot):    114/   114, tx:          0, lsn: 0/050010B8, prev 0/05001080, desc: CHECKPOINT_ONLINE redo 0/5001080; tli 1; prev tli 1; fpw true; xid 0:755; oid 40960; multi 1; offset 0; oldest xid 727 in DB 1; oldest multi 1 in DB 1; oldest/newest commit timestamp xid: 0/0; oldest running xid 754; online
rmgr: Transaction len (rec/tot):     66/    66, tx:        754, lsn: 0/05001130, prev 0/050010B8, desc: COMMIT 2025-02-08 09:59:19.565942 UTC; inval msgs: catcache 21; sync
rmgr: Standby     len (rec/tot):     50/    50, tx:          0, lsn: 0/05001178, prev 0/05001130, desc: RUNNING_XACTS nextXid 755 latestCompletedXid 754 oldestRunningXid 755
pg_waldump: fatal: error in WAL record at 0/5001178: invalid record length at 0/50011B0: wanted 24, got 0

```



问题：

1.不能建库建表

ERROR:  cannot execute CREATE DATABASE in a read-only transaction

解决：删除：recovery.signal

