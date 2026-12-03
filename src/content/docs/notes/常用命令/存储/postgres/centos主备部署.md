---
title: "centos主备部署"
date: 2026-12-03
description: "1. 系统要求：CentOS 7.9"
tags: [运维, 命令]
---
1. **系统要求**：CentOS 7.9

2. **确保**：

   - 网络互通（相互 ping 通）

   - 关闭防火墙或开放 5432 端口：

     ```
     sudo firewall-cmd --permanent --add-port=5432/tcp
     sudo firewall-cmd --reload
     ```

   - 禁用 SELinux（或配置策略）：

     ```
     sudo setenforce 0
     sudo sed -i 's/^SELINUX=.*/SELINUX=disabled/' /etc/selinux/config
     ```

------

### 步骤 1：在两台服务器上安装 PostgreSQL 14

#### 1.1 添加 PostgreSQL 官方仓库

```
# 安装基础依赖
sudo yum install -y epel-release

# 添加 PostgreSQL 14 仓库
sudo yum install -y https://download.postgresql.org/pub/repos/yum/reporpms/EL-7-x86_64/pgdg-redhat-repo-latest.noarch.rpm
```

#### 1.2 安装 PostgreSQL 14

```
sudo yum install -y postgresql14-server postgresql14-contrib
```

#### 1.3 初始化数据库（仅在主节点执行）

```
# 初始化数据库
sudo /usr/pgsql-14/bin/postgresql-14-setup initdb

# 启动服务并设置开机启动
sudo systemctl enable postgresql-14
sudo systemctl start postgresql-14
```

------

### 步骤 2：配置主节点 (Master)

#### 2.1 修改配置文件

```
sudo vi /var/lib/pgsql/14/data/postgresql.conf
```

修改以下参数：

```
listen_addresses = '*'          # 允许所有IP连接
wal_level = replica             # WAL日志级别
max_wal_senders = 10            # 最大从节点连接数
wal_keep_segments = 64          # 保留的WAL日志段数（约1GB）
```

#### 2.2 配置访问权限

```
sudo vi /var/lib/pgsql/14/data/pg_hba.conf
```

在文件末尾添加：

```
# 允许从节点复制
host    replication     replicator     192.0.2.2801/32    scram-sha-256
```

#### 2.3 重启 PostgreSQL

```
sudo systemctl restart postgresql-14
```

#### 2.4 创建复制用户

```
sudo -u postgres psql -c "CREATE USER replicator WITH REPLICATION ENCRYPTED PASSWORD '<your-password>';"
```

------

### 步骤 3：配置从节点 (Slave)

#### 3.1 停止 PostgreSQL 服务

```
sudo systemctl stop postgresql-14
```

#### 3.2 清空数据目录

```
sudo rm -rf /var/lib/pgsql/14/data/*
```

#### 3.3 从主节点克隆数据

```
sudo -u postgres pg_basebackup -h 192.0.2.2800 -U replicator -p 5432 -D /var/lib/pgsql/14/data -Fp -Xs -P -R
```

输入密码：`<your-password>`

#### 3.4 调整配置文件

```
sudo vi /var/lib/pgsql/14/data/postgresql.conf
```

确保包含：

```
hot_standby = on
```

#### 3.5 修改恢复配置（自动生成但需验证）

```
sudo vi /var/lib/pgsql/14/data/standby.signal
```

内容应为：

```
standby_mode = 'on'
```

#### 3.6 设置目录权限并启动服务

```
sudo chown -R postgres:postgres /var/lib/pgsql/14/data
sudo systemctl start postgresql-14
```

------

### 步骤 4：验证主从复制

#### 在主节点检查状态：

```
sudo -u postgres psql -c "SELECT client_addr, state, sent_lsn, write_lsn FROM pg_stat_replication;"
```

正常输出：

```
   client_addr   |   state   |  sent_lsn  | write_lsn  
-----------------+-----------+------------+------------
 192.0.2.2801   | streaming | 0/5000060 | 0/5000060
```

#### 在从节点检查状态：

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
   sudo -u postgres psql -c "CREATE DATABASE sync_test;"
   sudo -u postgres psql -d sync_test -c "CREATE TABLE test_table (id SERIAL PRIMARY KEY, data TEXT);"
   sudo -u postgres psql -d sync_test -c "INSERT INTO test_table (data) VALUES ('CentOS Master-Slave Sync');"
   ```

2. **在从节点查询**：

   ```
   sudo -u postgres psql -d sync_test -c "SELECT * FROM test_table;"
   ```

   应输出：

   ```
    id |           data            
   ----+---------------------------
     1 | CentOS Master-Slave Sync
   ```

------

### 故障排除指南

#### 1. 连接失败：

```
# 检查网络
ping 192.0.2.2800

# 检查端口
nc -zv 192.0.2.2800 5432

# 查看日志
sudo tail -f /var/lib/pgsql/14/data/log/postgresql-*.log
```

#### 2. 认证失败：

```
# 在主节点重置复制用户密码
sudo -u postgres psql -c "ALTER USER replicator PASSWORD '<your-password>';"

# 在从节点更新密码文件
sudo vi /var/lib/pgsql/14/data/postgresql.auto.conf
```

找到并更新：

```
primary_conninfo = '... password=<your-password> ...'
```

#### 3. 重新同步从节点：

```
# 在从节点执行
sudo systemctl stop postgresql-14
sudo rm -rf /var/lib/pgsql/14/data/*
sudo -u postgres pg_basebackup -h 192.0.2.2800 -U replicator -D /var/lib/pgsql/14/data -Fp -Xs -P -R
sudo systemctl start postgresql-14
```

------

### 关键路径说明

| 项目     | 路径                                     |      |                         |
| :------- | :--------------------------------------- | ---- | ----------------------- |
| 配置文件 | `/var/lib/pgsql/14/data/postgresql.conf` |      |                         |
| 访问控制 | `/var/lib/pgsql/14/data/pg_hba.conf`     |      |                         |
| 数据目录 | `/var/lib/pgsql/14/data/`                |      |                         |
| 服务管理 | `systemctl {start                        | stop | restart} postgresql-14` |
| 日志文件 | `/var/lib/pgsql/14/data/log/`            |      |                         |