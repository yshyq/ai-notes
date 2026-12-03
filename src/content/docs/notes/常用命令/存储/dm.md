---
title: "dm"
date: 2026-12-03
description: "<!-- 达梦数据库 --"
tags: [运维, 命令]
---
<!-- 达梦数据库 -->

#### 通过提供的启动脚本来运维该达梦实例
```
./DmServiceLX start|stop|status
```



#### 连接数据库：
```
cd /home/s/apps/dmdbms/bin
./disql 用户/密码
disql user1/password@192.0.2.48:5236
```


#### 默认密码：
```
./disql sysdba/sysdba
```

<!-- 导入sql -->
#### 通过disql工具执行lx_create_user_tbs_dm.sql文件
/home/s/apps/dmdbms/disql sysdba/dm_sysdba_password \`/sql/path/lx_create_user_tbs_dm.sql
#### 上述执行为执行SQL的方式其中：
/home/s/apps/dmdbms 为达梦数据库软件的安装目录，disql工具在该目录的bin目录下;
sysdba/dm_sysdba_password 为达梦的用户名和密码,表示使用sysdba用户执行；
\` 该格式为达梦固定格式；
/sql/path/lx_create_user_tbs_dm.sql 表示SQL的绝对路径，与\`之间没有空格

#### 不登录到数据库中直接执行SQL
```
disql sysdba/dm_sysdba_password -E "select * from s3.api_access_key where user_id='11';"

# 
```

#### 导入表(也可以， 不过的进入连接数据后)
```
start userbehavior.sql
```



#### 创建用户：
```
create user test identified by "<your-password>";
```



#### 为test用户赋dba的角色（dba角色具有读写本用户下的所有表 和读写其他用户下所有表的权限）
```
grant dba to test
```



#### 回收权限
```
revoke dba from user;
```



#### 一般新建用户授予如下权限足够
```
grant PUBLIC to user;
grant RESOURCE to user;
```



#### 查询用户
```
select username,account_status from dba_users;

```

#### 查询某用户表数量
```
select count(table_name) from dba_tables where owner='lx' 
```

<!-- 创建只读用户 -->

创建只读用户（用户名可以随意起，如read_only用户）

#### 使用sysdba用户通过disql登录到数据库
```
disql sysdba/dm_sysdba_password
```

#### 创建用户名为read_only的用户，密码为<your-password>
```
create user read_only identified by "<your-password>";
```


#### 为read_only用户赋只读权限（该权限具有查询所有普通用户、所有表的权限）
```
grant select any table to read_only;
```

#### 验证，如库中存在s3用户的api_access_key表，使用read_only用户登录数据库
```
select count(*) from s3.api_access_key;
```

删除用户（慎用：类似于mysql中删库操作）

#### 使用sysdba用户或者lx用户，通过disql登录到数据库
```
disql sysdba/dm_sysdba_password

```

#### 删除用户名为test的用户(cascade 表示级联删除该用户下的所有对象信息，包括表、索引、存储过程、函数等等）
```
drop user test cascade;
```

<!-- 设置用户密码及相关修改操作 -->
#### 修改用户密码（如修改lx用户密码为<your-password>)
```
alter user lx identified by "<your-password>";
```

#### 修改用户密码过期策略(如设置lx用户的密码180天后过期）
```
alter user lx limit PASSWORD_LIFE_TIME 180;
```

#### 设置lx用户的密码永不过期
```
alter user lx limit PASSWORD_LIFE_TIME unlimited;
```

#### 数据库备份（需要加bin目录下环境变量）
```
dexp userid=sysdba/$dm_sysdba_password directory=$exp_dir file=exp_all_$backup_date.dmp log=exp_all_$backup_date.log owner=$owner_list rows=y compress=y log_write=y dummy=y nolog=y
```


#### 查看版本
```
select id_code;
```

