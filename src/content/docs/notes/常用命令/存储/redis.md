---
title: "redis"
date: 2024-06-12
description: "客户端连接："
tags: [运维, 命令]
---
客户端连接：
redis-cli
redis-cli -h host -p port -a password

格式化查询: redis-cli -h host -p port -a password --raw

登陆认证 ：auth 密码
监控： monitor
查看服务是否运行: PING
退出： quit
切换到指定数据库： select index 比如select 1



查找key: keys *   ; key pattern
检查key是否存在： exists key
获取key的值: get key
修改key名称： RENAME key newkey
序列化指定key: DUMP key
key移动到指定db: MOVE key db
删除key: del key值

设置key过期时间,以秒计： EXPIRE key seconds
设置 key 的过期时间以毫秒计: PEXPIRE key milliseconds



查看key类型： type keyname

查看list内容： LRANGE runoobkey 0 10


# 备份
save  注意：会阻塞redis服务器进程，知道rdb创建完毕文件
bgsave： 会派出一个子进程，由子进程创建rdb

参考：https://www.runoob.com/redis/redis-hashes.html



#### 持久化

### rdb： 快照

#### 优势：

①适合大规模的数据恢复、②按照业务定时备份、③对数据完整性和一致性要求不高、④RDB文件在内存中的加载速度比AOF快。

#### 劣势：

①在一定间隔时间做一次备份，如果redis意外宕机，就丢失从当前至最近一次快照期间的数据，快照之间的数据会丢失；

②内存数据的全量同步，如果数据量太大会导致I/O严重影响服务性能

③RDB依赖于主进程的fork，在更大数据集上，可能导致服务请求的瞬间延迟。fork的时候内存中的数据被克隆了一份，大致膨胀两倍。需要考虑。



### AOF：

日志的形式来记录每个写操作，将Redis执行过的所有写指令记录下来(读操作不记录)，只许追加文件，但不可以改写文件

缓冲区写回操作：

Always：同步写回，每个写命令执行完立刻同步的将日志写回磁盘。可靠性高，数据基本不丢失

everysec：每秒写回，每个写命令执行完，只是先把日志写到AOF文件的内存缓冲区，每隔一秒把缓冲区中的内容写入磁盘。性能较好

no：操作系统控制的写回，每个写命令执行完，只是先把日志写到AOF文件的内存缓冲区，由操作系统决定何时将缓冲区内容写回磁盘。性能好

#### AOF优势

更好的保护数据不丢失、性能高、可做紧急回复。

#### 劣势：

相同数据集的数据而言aof文件要远大于rdb文件，恢复速度慢于rdb。

aof运行效率要慢于rdb，每秒同步策略较好，不同步效率和rdb相同。

AOF重写机制
启动AOF文件的内容压缩，只保留可以恢复数据的最小指令集。

①触发机制之手动触发：客户端向服务器发送bgrewriteaof命令。

②触发机制之自动触发：满足配置文件中的选项后，Redis会记录上次重写的AOF大小，默认配置是当AOF文件大小是上次rewrite后大小的一倍且文件大于64M时。







RDB和AOF混合持久化
1、两种方式同时开启
redis重启的时候会优先加载AOF文件来恢复原始的数据，因为在通常情况下AOF文件保存的数据集要比RDB文件保存的数据集要完整。

RDB数据不实时，同时使用两者时服务器重启也只会找AOF文件，因为RDB更适合用于备份数据库，可以保留RDB作为保障。

2、RDB和AOF混合方式
①开启混合方式设置-->aof-use-rdb-preamble  yes    yes是开启，no是关闭。

②RDB+AOF的混合方式-->RDB镜像做全量持久化，AOF做增量持久化。

先使用RDB进行快照存储，然后使用AOF持久化记录所有的写操作，当重写策略满足或手动触发重写的时候，将最新的数据存储为新的RDB记录。这样的话，重启服务的时候会从RDB和AOF两部分恢复数据，既保证了数据完整性，又提高了恢复数据的性能。


> 禁止rdb——save ""        禁止aof——appendonly no