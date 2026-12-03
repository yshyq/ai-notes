---
title: "mysql"
date: 2026-12-03
description: "主库master服务器创建一个binlog转储线程，将二进制日志内容发送到从服务器"
tags: [运维, 命令]
---




#### 1. 主库

主库master服务器创建一个**binlog转储线程**，**将二进制日志内容发送到从服务器**

#### 2. 从库

- 从库里面专门有一个**I/O线程**专门读取接收主库发送的内容，它会把主库里面发过来的binlog内容接收并写到一个`relay log`里面，**中继日志相当于做了一个缓冲，这样 master 就不必等待 slave 执行完成才发送下一个事件**。并不是把主库里面的binlog内容读过来直接就执行，这样直接执行不好的地方就是主库的binlog内容可能会很多，而从库接收到binlog内容执行起来可能会很慢，导致从库更新数据和主库差距会越来越大。数据的复制可能比较落后。
- 从库还会启一个**SQL线程**，专门从**中继日志读取**相应的操作，**所有的SQL都执行一遍**，这样就实现了**从库内容和主库内容的同步**



### 主从复制的流程

**主从复制的流程：**两个日志（binlog二进制日志和relay log日志）和三个线程（master的一个线程和slave的两个线程）。

- 主库的更新操作写入**binlog二进制日志**中（主库需要打开binlog开关）
- master服务器创建一个**binlog转储线程**，将二进制日志内容发送到从服务器
- slave机器执行`START SLAVE`命令会在从服务器创建一个**IO线程**，接收master的binary log复制到其中继日志（处于内存中，读写快）。 首先slave开始一个工作线程（I/O线程），I/O线程会主动连接master ，然后主库会开启**dump线程**，dump线程从master的binlog中读取事件并发送给slave的I/O线程，如果dump线程已经跟上master（主库上的dump线程已经把binlog的内容发完了，而且主库上binlog没有产生更多的内容），dump线程会睡眠并等待binlog产生新的事件，slave的I/O线程接收的事件写入中继日志
- slave的**SQL线程**处理该过程的最后一步，SQL线程从relay log中读取事件，并执行其中的事件更新slave的数据，使其与master的数据同步。只要SQL线程与I/O线程保持一致，中继日志通常会位于os缓存中，所以中继日志的开销很小





# 备份

mysqldump -uroot -p<your-password> --single-transaction --master-data=2   --flush-logs --flush-privileges --routines --events --all-databases  >  /backup/db_bak01.sql