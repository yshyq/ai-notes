---
title: "kingbase"
date: 2024-05-30
description: "<!-- 人大金仓数据库 --"
tags: [运维, 命令]
---
<!-- 人大金仓数据库 -->

#### 大金重启：

```su - bsafe
sys_ctl stop/start -D /home/s/db/kingbase/ES/v8/     --这个目录可能不对
```

#### 连接数据库

`ksql -U system -W 123456 TEST`

#### 大金可能一个数据库有多个不同schema，Schema从逻辑上区分一个数据库中的对象和数据

#### 创建用户

`create role 用户名 with login password '密码';`

#### 蓝信lx用户要求执行

`alter role lx set ora_input_emptystr_isnull=off;`
`alter role lx set exclude_reserved_words='uid,year';`

#### 创建数据库

`create database 数据库名 with owner lx;`

#### 赋权

`grant all on database 数据库名 to lx;`

#### 导入初始化库表

ksql -U system -d 数据库名 -f sql文件

#### 列出数据库

`\l `

#### 列出索引:

`\di`

列出表

`\dt`

#### 列出表结构

`\d 表 `

#### 查询数据大小写敏感： 

`show case_sensitive`

#### 切换数据库

`\c dbname`

#### 显示字符集

`\encoding`

#### 退出

`\q`

#### 查看所有存储过程（函数）

`\df`