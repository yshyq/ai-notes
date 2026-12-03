---
title: "mysql备份"
date: 2026-12-03
description: "1. 备份脚本："
tags: [运维, 命令]
---
1. 备份脚本：

```
@echo off
set dbname=kle_test
set dbuser=root
set dbpass=<your-password>
set backupdir=C:\backup
 
if not exist %backupdir% mkdir %backupdir%
forfiles /p %backupdir% /m *.sql -d -30 /c "cmd /c del /f @path"


set "timestamp=%date:~0,4%%date:~5,2%%date:~8,2%%time:~0,2%%time:~3,2%%time:~6,2%"

set bkfile=%backupdir%\%dbname%_%timestamp%.sql
 
"C:\Program Files\MySQL\MySQL Server 8.0\bin\mysqldump.exe" -u %dbuser% -p%dbpass% %dbname% > %bkfile%
 
echo Backup completed: %bkfile%
```



2. 定时任务：

   ```
   #每天定时执行
   
   schtasks /create /tn backsql /tr C:\backup\bak.bat /sc DAILY /st 15:16
   
   #每几分钟执行：
   
   schtasks /create /tn backsql1 /tr C:\backup\bak.bat /sc MINUTE /mo 2
   ```

参数说明：
schtasks /create 创建任务
/tn 任务名称
/tr 脚本或exe路径
/sc 计划频率
/mo 频率间隔
/st 开始时间

关闭定时任务：

SCHTASKS /Delete /TN "backsql"

3. 恢复数据库

   mysql -uroot -p<your-password> kle_test -e "create database if not exists mytest"

   mysql -uroot -p<your-password> mytest  < "C:/backup/kle_test_20240618150944.sql"



