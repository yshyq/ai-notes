---
title: "ubuntu主备部署"
date: 2026-12-03
description: "------"
tags: [运维, 命令]
---
### 步骤 1：在两台服务器上安装 PostgreSQL 14

下载

```
# 添加 PostgreSQL 官方仓库
sudo sh -c 'echo "deb http://apt.postgresql.org/pub/repos/apt $(lsb_release -cs)-pgdg main" > /etc/apt/sources.list.d/pgdg.list'
wget --quiet -O - https://www.postgresql.org/media/keys/ACCC4CF8.asc | sudo apt-key add -
sudo apt update


 apt-key adv --keyserver keyserver.ubuntu.com --recv-keys 7FCC7D46ACCC4CF8
# 安装 PostgreSQL 14
sudo apt install postgresql-14 postgresql-client-14
```

------

### 步骤 2：配置主节点 (Master)

#### 1. 修改配置文件

```
sudo nano /etc/postgresql/14/main/postgresql.conf
```

修改以下参数：

```
listen_addresses = '*'          # 允许所有IP连接
wal_level = replica             # WAL日志级别
max_wal_senders = 10            # 最大从节点连接数
wal_keep_size = 1GB             # 保留的WAL日志大小
```

#### 2. 配置访问权限

```
sudo nano /etc/postgresql/14/main/pg_hba.conf
```

```
# 允许从节点复制
host    replication     replicator     192.0.2.2801/32    scram-sha-256
```

#### 3. 重启 PostgreSQL

如果重新初始化数据目录：  /usr/lib/postgresql/14/bin/initdb  -D /data/pg/

```
sudo systemctl restart postgresql@14-main
```

#### 4. 创建复制用户

```
sudo -u postgres psql
```

```
CREATE ROLE replicator WITH LOGIN REPLICATION PASSWORD '<your-password>';
\q
```

------

### 步骤 3：配置从节点 (Slave)

#### 1. 停止 PostgreSQL 服务

```
sudo systemctl stop postgresql@14-main
```

#### 2. 清空数据目录

```
sudo -u postgres rm -rf /var/lib/postgresql/14/main/*
```

#### 3. 从主节点克隆数据

```
sudo -u postgres pg_basebackup -h 192.0.2.2800 -U replicator -p 5432 -D /var/lib/postgresql/14/main -Fp -Xs -P -R
```

输入密码：`<your-password>`

#### 4. 配置恢复模式

检查生成的配置：

```
sudo cat /var/lib/postgresql/14/main/standby.signal
```

自动生成内容：

```
standby_mode = 'on'
```

#### 5. 调整配置 (可选)

```
sudo nano /etc/postgresql/14/main/postgresql.conf
```

确保：

```
hot_standby = on
max_standby_streaming_delay = 30s
```

#### 6. 启动从节点

```
sudo systemctl start postgresql@14-main
```

------

### 步骤 4：验证主从复制

#### 在主节点检查复制状态：

```
sudo -u postgres psql -c "SELECT client_addr, state, sent_lsn, write_lsn FROM pg_stat_replication;"
```

正常输出示例：

```
   client_addr   |   state   |  sent_lsn  | write_lsn  
-----------------+-----------+------------+------------
 192.0.2.2801   | streaming | 0/5000060 | 0/5000060
```

#### 在从节点检查复制状态：

```
sudo -u postgres psql -c "SELECT pg_is_in_recovery(), pg_last_wal_receive_lsn(), pg_last_wal_replay_lsn();"
```

正常输出：

```
 pg_is_in_recovery | pg_last_wal_receive_lsn | pg_last_wal_replay_lsn 
-------------------+-------------------------+------------------------
 t                 | 0/5000060               | 0/5000060
```

------

### 步骤 5：测试主从同步

1. **在主节点创建测试数据**：

   ```
   CREATE DATABASE sync_test;
   \c sync_test
   CREATE TABLE test_table (id SERIAL PRIMARY KEY, data TEXT);
   INSERT INTO test_table (data) VALUES ('Master-Slave Sync');
   ```

2. **在从节点查询**：

   ```
   \c sync_test
   SELECT * FROM test_table;
   ```

   应能看到插入的数据（注意：从节点是只读的）

------

### 故障排查

1. **连接问题**：
   - 检查防火墙：`sudo ufw status`
   - 开放端口：`sudo ufw allow 5432`
2. **认证失败**：
   - 检查 `pg_hba.conf` 中的 IP 和密码
   - 验证复制用户密码：`ALTER ROLE replicator PASSWORD '<your-password>';`
3. **WAL 日志问题**：
   - 主节点增加 `wal_keep_size`
   - 从节点重新克隆：`pg_basebackup -X stream -R -h master_ip -U replicator -D /var/lib/postgresql/14/main`

------

### 关键配置文件位置

| 文件           | 路径                                         |
| :------------- | :------------------------------------------- |
| 主配置         | `/etc/postgresql/14/main/postgresql.conf`    |
| 访问控制       | `/etc/postgresql/14/main/pg_hba.conf`        |
| 数据目录       | `/var/lib/postgresql/14/main/`               |
| 从节点信号文件 | `/var/lib/postgresql/14/main/standby.signal` |





主备切换：

```
mv /data/pg  /data/pg202509252
mkdir /data/pg  
chown postgres:postgres /data/pg
chmod 0700 /data/pg
sudo -u postgres pg_basebackup -h 192.0.2.36 -U replicator -p 5432 -D /data/pg -Fp -Xs -P -R

<your-password>

cat /data/pg/standby.signal

主查看：
sudo -u postgres psql -c "SELECT client_addr, state, sent_lsn, write_lsn FROM pg_stat_replication;"
备查看：

```

