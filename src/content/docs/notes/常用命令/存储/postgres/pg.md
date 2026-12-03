---
title: "pg"
date: 2026-12-03
description: "进入超级用户："
tags: [运维, 命令]
---
进入超级用户：
sudo -i -u postgres

psql


\l 查看有哪些数据库

切换库：psql -d nacos  或者psql进入后， \c nacos

\q 退出
\d 数据库 ——得到所有表的名字
\d 表名 —— 得到表结构

\pset  后面再查询可以格式化输出内容

\pset border 2 : 输出带表格内容

\x : 把按行展示的数据变成按照列展示

-- 语法：ALTER USER 用户名 WITH SUPERUSER;

管理员

 ALTER USER your_username WITH SUPERUSER;

ALTER USER postgres WITH PASSWORD '<your-password>';

paasadmin/GctGG@dgg*hgk567



查看所有用户： SELECT * FROM pg_user;

create user nacos with password '<your-password>';
CREATE DATABASE nacos OWNER nacos;
GRANT ALL PRIVILEGES ON DATABASE nacos TO nacos;

创建可连接用户：
 create user developer with password '<your-password>';
GRANT CONNECT ON DATABASE  gct_apaas_designer_new  to developer;

修改owner:

ALTER DATABASE database_name OWNER TO new_owner;



切换数据库：
\c 数据库

其他用户登录
useradd otheruser
su - otheruser
pgsql 

切换到具体库
赋权所有表的读权限：
GRANT SELECT ON ALL TABLES IN SCHEMA public TO developer;



 create user devtest with password '<your-password>';
 GRANT CONNECT ON DATABASE  gct_apaas_designer to devtest;
 GRANT SELECT ON ALL TABLES IN SCHEMA public TO devtest;

回收权限：

REVOKE SELECT ON ALL TABLES IN SCHEMA public FROM dku_view;

CREATE USER ofbiz WITH PASSWORD '<your-password>';
CREATE DATABASE ofbiz OWNER ofbiz ENCODING 'UTF8';
GRANT ALL PRIVILEGES ON DATABASE ofbiz to ofbiz;

创建只有查询用户：

```
create user biconn with password '<your-password>';

--- 选择某库
\l --列出库
GRANT connect ON DATABASE dev_ith47xt TO  biconn;
---授予 USAGE 权限给所有 schema
GRANT USAGE ON SCHEMA public TO biconn;

---连接具体库
GRANT SELECT ON ALL TABLES IN SCHEMA public TO biconn;
--- 未来创建的表，设置默认权限
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT ON TABLES TO biconn;

```

创建可以增删改查权限用户

```
-- 创建用户
CREATE USER lcadmin WITH PASSWORD '<your-password>';

-- 授权连接数据库
GRANT CONNECT ON DATABASE app_db TO lcadmin;

-- 切换到目标数据库
\c app_db

GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO lcadmin;
未来表自动授权：
ALTER DEFAULT PRIVILEGES IN SCHEMA public
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO your_user;
```

赋予所有权限：

GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO tyadmin;

GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public  TO tyadmin;

ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO tyadmin;



```
修改库里所有表拥有者：
\c 目标库
DO $$
DECLARE
    r RECORD;
BEGIN
    FOR r IN SELECT tablename FROM pg_tables WHERE schemaname = 'public'
    LOOP
        EXECUTE 'ALTER TABLE public.' || quote_ident(r.tablename) || ' OWNER TO tyadmin';
    END LOOP;
END
$$;
```

```
#查看库的拥有者
SELECT datname AS database_name, 
       pg_catalog.pg_get_userbyid(datdba) AS owner 
FROM pg_database 
WHERE datistemplate = false;
#查看表的拥有者
SELECT schemaname AS schema_name,
       tablename AS table_name,
       tableowner AS owner
FROM pg_tables
WHERE schemaname NOT IN ('pg_catalog', 'information_schema')
ORDER BY schemaname, tablename;
```

创建索引权限（做不到）

```
GRANT INDEX ON ALL TABLES IN SCHEMA schema_name TO username;
ALTER DEFAULT PRIVILEGES IN SCHEMA schema_name GRANT INDEX ON TABLES TO username;
```



查询数据库大小

```
SELECT 
    datname AS "数据库名",
    pg_size_pretty(pg_database_size(datname)) AS "大小"
FROM 
    pg_database
ORDER BY 
    pg_database_size(datname) DESC;

```

查看库里的表大小

```
SELECT 
    table_name AS "表名",
    pg_size_pretty(pg_total_relation_size('"' || table_schema || '"."' || table_name || '"')) AS "总大小"
FROM 
    information_schema.tables
WHERE 
    table_schema NOT IN ('information_schema', 'pg_catalog')
    AND table_type = 'BASE TABLE'
ORDER BY 
    pg_total_relation_size('"' || table_schema || '"."' || table_name || '"') DESC;

```





 备份单库数据和schema
 pg_dump   -d  gct_apaas_designer_new -f gct_apaas_designer_new.sql

 备份所有库数据，包括角色和表空间定义：
 pg_dumpall -h 127.0.0.1 -U postgres  -f 11.sql
 参考：https://blog.csdn.net/ma286388309/article/details/112676354





查看主备服务器列表：

**SELECT \* FROM pg_stat_replication**

查看当前所有连接信息：
SELECT count(1) FROM pg_stat_activity;



查看所有当前锁：

SELECT * FROM pg_locks;

```
SELECT 
    pg_stat_activity.pid,
    pg_stat_activity.usename,
    pg_stat_activity.application_name,
    pg_stat_activity.client_addr,
    pg_stat_activity.state,
    pg_stat_activity.query,
    pg_stat_activity.query_start,
    age(now(), pg_stat_activity.query_start) AS running_time,
    pg_locks.mode,
    pg_locks.locktype,
    pg_locks.granted
FROM pg_locks
JOIN pg_stat_activity ON pg_locks.pid = pg_stat_activity.pid
WHERE  pg_stat_activity.query IS NOT NULL
    AND pg_locks.granted = true  -- 只显示已获得的锁
ORDER BY running_time DESC;
```







修改用户密码：

```
ALTER USER postgres WITH PASSWORD '<your-password>';
```



查看数据库表id：  select oid from pg_class where relname='test';

查看表的数据目录：  select pg_relation_filepath('ta')

查看数据库id：select oid,datname from pg_database;



查看wal偏移量：  select  pg_current_wal_lsn();

查看数据库配置：select name , setting from pg_settings ;

select name , setting from pg_settings where name like '%wal%';

查看一些函数： select proname from pg_proc where proname like '%wal%';



查看每个库的连接数： SELECT datname, numbackends FROM pg_stat_database;

**查询所有数据库的连接数及其连接限制：**

```
SELECT
    datname,
    numbackends,
    (SELECT setting FROM pg_settings WHERE name = 'max_connections') AS max_conn
FROM pg_stat_database;
```

查看所有连接：sELECT * FROM pg_stat_activity;

sELECT count(*) FROM pg_stat_activity;

命令修改连接数： ALTER SYSTEM SET max_connections TO  1024；

查看最大连接数： SELECT name, setting FROM pg_settings WHERE name = 'max_connections';

```
-- 阻止新连接
ALTER DATABASE 你的数据库名 CONNECTION LIMIT 0;

-- 终止现有连接
SELECT pg_terminate_backend(pg_stat_activity.pid)
FROM pg_stat_activity
WHERE datname = '你的数据库名' 
  AND pid <> pg_backend_pid(); -- 排除当前连接
```



数据迁移：

```
数据迁移： 
数据备份
pg_dump -d prod_gkwsz0w  -f /tmp/prod_gkwsz0w20250812.sql

连接数据库
-- 阻止新连接
ALTER DATABASE test_gkwsz0w CONNECTION LIMIT 0;

-- 终止现有连接
SELECT pg_terminate_backend(pg_stat_activity.pid)
FROM pg_stat_activity
WHERE datname = 'test_gkwsz0w' 
  AND pid <> pg_backend_pid(); -- 排除当前连接

修改库名称
ALTER DATABASE test_gkwsz0w RENAME TO test_gkwsz0w20250812;
创建库：
create database test_gkwsz0w;
数据还原：
psql -d test_gkwsz0w -f /tmp/prod_gkwsz0w20250812.sql
```



```
-- 终止所有空闲连接（保留当前连接）
SELECT pg_terminate_backend(pid)
FROM pg_stat_activity
WHERE state = 'idle'
  AND pid <> pg_backend_pid();

-- 终止超过 10 分钟的空闲连接
SELECT pg_terminate_backend(pid)
FROM pg_stat_activity
WHERE state = 'idle'
  AND (now() - state_change) > interval '10 min'
  AND pid <> pg_backend_pid();
```

修改库名： ALTER DATABASE old_database_name RENAME TO new_database_name;

查看所有用户： SELECT rolname FROM pg_roles;

查看权限： SELECT rolname, rolsuper, rolinherit, rolcreaterole, rolcreatedb, rolcanlogin, rolreplication, rolconnlimit, rolvaliduntil  FROM pg_roles;

查看用户对某个表权限： 

```
SELECT grantor, grantee, privilege_type
FROM information_schema.table_privileges
WHERE table_schema = 'public'
  AND table_name = 'employees'
  AND grantee = 'alice';
```











```
CREATE USER paas_u WITH PASSWORD '<your-password>';
  
  
  GRANT CONNECT ON DATABASE prod_9obczw9 TO paas_u;
  
  GRANT USAGE ON SCHEMA public TO paas_u;
  
  GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE em_product TO paas_u;
  
  
  
  GRANT CONNECT ON DATABASE prod_9obczw9 TO paas_u;
  
  GRANT USAGE ON SCHEMA public TO paas_u;
  
  GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE em_uom TO paas_u;
  
em_prooduct em_product_type em_uom




 create user lcpaasbi with password '<your-password>';
  GRANT CONNECT ON DATABASE test_foydofi TO lcpaasbi;
 GRANT SELECT ON ALL TABLES IN SCHEMA public TO lcpaasbi;
 
 
 
 create user lcpaasbi with password '<your-password>';
 GRANT CONNECT ON DATABASE gct_platform TO lcpaasbi;
 GRANT SELECT ON ALL TABLES IN SCHEMA public TO lcpaasbi;
```



免密登录

```
1.创建~/.pgpass
localhost:5432:*:postgres:mysecretpassword
2.chmod 600 ~/.pgpass
3.验证
psql -h  ** -U ** 

```





pg执行delete from table where id="" 删除数据， 存储空间不释放

```
释放空间
vacuum full tablename ;
```





查看数据库数量： SELECT COUNT(*) FROM pg_database;