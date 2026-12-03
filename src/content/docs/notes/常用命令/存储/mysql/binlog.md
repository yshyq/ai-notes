---
title: "binlog"
date: 2026-12-03
description: "mysqlbinlog --no-defaults --base64-output=decode-rows -v --database=gctncdp   binlog.000003 | grep -B 5 -A 10 'DELETE FR…"
tags: [运维, 命令]
---
 mysqlbinlog --no-defaults --base64-output=decode-rows -v --database=gct_ncdp   binlog.000003 | grep -B 5 -A 10 'DELETE FROM'





mysqlbinlog --start-position=440 --stop-position=1037   --database=gct_ncdp  binlog.000003 | mysql -uroot -h192.0.2.43 -P13306 -p123456

```
root@paas-test-ubuntu:/var/lib/docker/volumes/mysql_mysql_server_db/_data# mysqlbinlog --start-position=440 --stop-position=1037   --database=gct_ncdp  binlog.000003 | mysql -uroot -h192.0.2.43 -P13306 -p123456
mysql: [Warning] Using a password on the command line interface can be insecure.
mysqlbinlog: Character set '#255' is not a compiled character set and is not specified in the '/usr/share/mysql/charsets/Index.xml' file
WARNING: The range of printed events ends with a row event or a table map event that does not have the STMT_END_F flag set. This might be because the last statement was not fully written to the log, or because you are using a --stop-position or --stop-datetime that refers to an event in the middle of a statement. The event(s) from the partial statement have not been written to output.

```

