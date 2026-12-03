---
title: "主备切换验证-test"
date: 2026-12-03
description: "1. 安装 PostgreSQL 14 & repmgr"
tags: [运维, 命令]
---
### 准备工作 (在所有三台服务器上执行)

1. **安装 PostgreSQL 14 & repmgr**

   - 根据你的操作系统，安装相同版本的 PostgreSQL 14 和 repmgr。

   - **RHEL/CentOS**:

     bash

     ```
     yum install -y https://download.postgresql.org/pub/repos/yum/reporpms/EL-7-x86_64/pgdg-redhat-repo-latest.noarch.rpm
     yum install -y postgresql14 postgresql14-server postgresql14-contrib repmgr14
     ```

     

   - **Ubuntu/Debian**:

     bash

     ```
     sudo sh -c 'echo "deb http://apt.postgresql.org/pub/repos/apt $(lsb_release -cs)-pgdg main" > /etc/apt/sources.list.d/pgdg.list'
     wget --quiet -O - https://www.postgresql.org/media/keys/ACCC4CF8.asc | sudo apt-key add -
      apt-key adv --keyserver keyserver.ubuntu.com --recv-keys 7FCC7D46ACCC4CF8
     apt-get update
     #apt-get install -y postgresql-14 repmgr14
   apt install postgresql-14 postgresql-client-14 postgresql-14-repmgr
     ```
     
     

2. **初始化主库数据库**

   - **仅在 `pg-primary` 上执行**：

     bash

     ```
      /usr/lib/postgresql/14/bin/initdb  -D /data/pg/
     systemctl start postgresql-14
     systemctl enable postgresql-14
     ```

     

3. **创建复制和 repmgr 用户**（witness节点也需要）

   - **在 `pg-primary` 上执行**：
     连接到 PostgreSQL：

     bash

     ```
     sudo -u postgres psql
     ```

     

     执行 SQL：

     sql

     ```
     CREATE USER repmgr WITH SUPERUSER REPLICATION LOGIN ENCRYPTED PASSWORD '<your-password>';
     CREATE DATABASE repmgr OWNER repmgr;
     ```

     

     **记录下密码 `<your-password>`**，后续配置会用到。

4. **配置系统认证 (SSH 互信)**

   - 为 `postgres` 系统用户配置 SSH 密钥互信，方便 repmgr 在节点间执行管理命令。在三台机器上执行：

     bash

     ```
     sudo -u postgres ssh-keygen -t rsa # 一路回车
     sudo -u postgres ssh-copy-id postgres@pg-primary
     sudo -u postgres ssh-copy-id postgres@pg-standby
     sudo -u postgres ssh-copy-id postgres@pg-witness
     ```

     

     测试是否成功：`sudo -u postgres ssh postgres@pg-standby date`。

5. **配置防火墙**

   - 开放端口 `5432` (PostgreSQL) 和 `22` (SSH)。

------

### ⚙️ 配置主库 (`pg-primary`)

1. **修改 `postgresql.conf`**:

   bash

   ```
   vim /var/lib/pgsql/14/data/postgresql.conf
   ```

   

   ini

   ```
   listen_addresses = '*'          # 监听所有IP
   wal_level = replica             # 启用流复制
   max_wal_senders = 10            # 允许最多10个流复制连接
   max_replication_slots = 10      # 设置复制槽数量
   hot_standby = on                # 允许备库进行读操作
   shared_preload_libraries = 'repmgr' # 关键！加载repmgr扩展
   ```

   

   **重启 PostgreSQL** 使配置生效：

   bash

   ```
   systemctl restart postgresql-14
   ```

   

2. **修改 `pg_hba.conf`**:

   bash

   ```
   vim /var/lib/pgsql/14/data/pg_hba.conf
   ```

   

   在文件末尾添加以下规则，允许备库和见证服务器连接：

   text

   ```
   # TYPE  DATABASE        USER            ADDRESS                 METHOD
   host    replication     repmgr          192.0.2.281/32         scram-sha-256
   host    replication     repmgr          192.0.2.282/32         scram-sha-256
   host    repmgr          repmgr          192.0.2.281/32         scram-sha-256
   host    repmgr          repmgr          192.0.2.282/32         scram-sha-256
   ```

   

   **Reload** 配置使其生效：

   bash

   ```
   systemctl reload postgresql-14
   ```

   

3. **创建 repmgr 配置文件**:

   bash

   ```
   mkdir -p /etc/repmgr/14/
   vim /etc/repmgr/14/repmgr.conf
   ```

   

   ini

   ```
   node_id=1
   node_name='pg-primary'
   conninfo='host=pg-primary user=repmgr dbname=repmgr password=<your-password> connect_timeout=2'
   data_directory='/var/lib/pgsql/14/data'
   
   # 自动故障转移配置
   failover=automatic
   promote_command='repmgr standby promote -f /etc/repmgr/14/repmgr.conf --log-to-file'
   follow_command='repmgr standby follow -f /etc/repmgr/14/repmgr.conf --log-to-file --upstream-node-id=%n'
   
   # 日志设置
   log_file='/var/log/repmgr/repmgr.log'
   log_level=INFO
   
   # 重试策略，避免网络抖动误切换
   reconnect_attempts=6
   reconnect_interval=10
   
   # 可选：监控设置
   monitor_interval_secs=2
   ```

   

   创建日志目录：

   bash

   ```
   mkdir -p /var/log/repmgr
   chown postgres:postgres /var/log/repmgr
   ```

   

4. **注册主节点**:

   bash

   ```
   sudo -u postgres repmgr -f /etc/repmgr/14/repmgr.conf primary register
   ```

   

   输出 `INFO: primary node registration complete` 表示成功。

------

### ⚙️ 配置备库 (`pg-standby`)

1. **停止 PostgreSQL，清空数据目录**:

   bash

   ```
   systemctl stop postgresql-14
   rm -rf /var/lib/pgsql/14/data/*
   ```

   

2. **从主库克隆数据**:

   bash

   ```
   sudo -u postgres repmgr -h pg-primary -U repmgr -d repmgr -f /etc/repmgr/14/repmgr.conf standby clone --force
   ```

   

   成功后输出 `INFO: cloning complete`。

3. **启动 PostgreSQL**:

   bash

   ```
   systemctl start postgresql-14
   ```

   

4. **创建 repmgr 配置文件**:
   (内容与主库类似，主要修改 `node_id` 和 `node_name`)

   bash

   ```
   vim /etc/repmgr/14/repmgr.conf
   ```

   

   ini

   ```
   node_id=2
   node_name='pg-standby' # 修改节点名
   conninfo='host=pg-standby user=repmgr dbname=repmgr password=<your-password> connect_timeout=2' # 修改host
   data_directory='/var/lib/pgsql/14/data'
   
   failover=automatic
   promote_command='repmgr standby promote -f /etc/repmgr/14/repmgr.conf --log-to-file'
   follow_command='repmgr standby follow -f /etc/repmgr/14/repmgr.conf --log-to-file --upstream-node-id=%n'
   log_file='/var/log/repmgr/repmgr.log'
   # ... 其他参数与主库保持一致
   ```

   

5. **注册备节点**:

   bash

   ```
   sudo -u postgres repmgr -f /etc/repmgr/14/repmgr.conf standby register
   ```

   

   输出 `INFO: standby registration complete` 表示成功。

------

### ⚙️ 配置见证服务器 (`pg-witness`)

见证服务器不需要存储主库的业务数据，但需要安装 PostgreSQL 和 repmgr。

1. **初始化数据库 (可选)**:

   bash

   ```
   /usr/pgsql-14/bin/postgresql-14-setup initdb
   systemctl start postgresql-14
   ```

   

2. **创建 repmgr 配置文件**:

   bash

   ```
   mkdir -p /etc/repmgr/14/
   vim /etc/repmgr/14/repmgr.conf
   ```

   

   ini

   ```
   node_id=3
   node_name='pg-witness'
   conninfo='host=pg-witness user=repmgr dbname=repmgr password=<your-password> connect_timeout=2'
   data_directory='/var/lib/pgsql/14/data' # 指向其自己的数据目录
   
   # 关键：声明本节点为见证服务器
   witness_repo=./
   
   # 日志设置
   log_file='/var/log/repmgr/repmgr.log'
   ```

   

   创建日志目录：

   bash

   ```
   mkdir -p /var/log/repmgr
   chown postgres:postgres /var/log/repmgr
   ```

   

3. **注册见证节点**:

   bash

   ```
   sudo -u postgres repmgr -f /etc/repmgr/14/repmgr.conf witness register -h pg-primary
   ```

   

   输出 `INFO: witness registration complete` 表示成功。

   **注意**：见证服务器**不需要**从主库克隆数据 (`repmgr standby clone`)。

------

### 🚀 启动守护进程并验证

1. **在所有三个节点上启动 repmgrd**:

   bash

   ```
   systemctl enable repmgrd # 设置开机自启
   systemctl start repmgrd  # 启动服务
   systemctl status repmgrd # 检查状态
   ```

   

   (`repmgrd@14` 服务会读取 `/etc/repmgr/14/repmgr.conf` 配置)

2. **查看集群状态**:
   在任意节点执行：

   bash

   ```
   sudo -u postgres repmgr -f /etc/repmgr/14/repmgr.conf cluster show
   ```

   

   **预期输出**：

   text

   ```
   ID | Name        | Role    | Status    | Upstream | Location | Priority | Timeline | Connection string
   ----+-------------+---------+-----------+----------+----------+----------+----------+---------------------------------------
   1  | pg-primary  | primary | * running |          | default  | 100      | 1        | host=pg-primary user=repmgr...
   2  | pg-standby  | standby |   running | 1        | default  | 100      | 1        | host=pg-standby user=repmgr...
   3  | pg-witness  | witness | * running | 1        | default  | 100      | 1        | host=pg-witness user=repmgr...
   ```

   

   看到三个节点，角色正确，状态为 `running`，即表示集群部署成功。

------

### 🧪 测试自动故障转移

1. **模拟主库宕机**:
   在 `pg-primary` 上：

   bash

   ```
   systemctl stop postgresql-14 # 或 systemctl kill -s SIGKILL postgresql-14 模拟暴力宕机
   ```

   

2. **观察切换**:

   - 等待约 `(reconnect_attempts * reconnect_interval)` 秒后（示例配置中是 60 秒），在 `pg-standby` 或 `pg-witness` 上再次执行 `repmgr cluster show`。
   - 你应该会看到 `pg-standby` 的角色变为 `primary`，状态为 `running`，而原来的 `pg-primary` 状态为 `failed`。
   - 查看备库的 repmgr 日志 `/var/log/repmgr/repmgr.log`，可以看到详细的故障判定和提升过程。

3. **恢复旧主**:
   当 `pg-primary` 修复后，可以将其作为新的备库重新加入集群。**强烈建议使用 `pg_rewind` 来同步数据**，而不是完全重新克隆。

   bash

   ```
   # 在旧主库 (pg-primary) 上执行
   systemctl start postgresql-14 # 先以普通模式启动
   sudo -u postgres repmgr -f /etc/repmgr/14/repmgr.conf node rejoin --force-rewind
   # 成功后，重新注册节点
   sudo -u postgres repmgr -f /etc/repmgr/14/repmgr.conf standby register -F
   systemctl start repmgrd@14
   ```





补充： 

```
sudo -u postgres bash -c 'echo "kspg1:5432:repmgr:repmgr:<your-password>" > ~/.pgpass'
chmod 600 ~/.pgpass
```

