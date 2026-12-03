---
title: "java"
date: 2026-07-21
description: "-XX:+HeapDumpOnOutOfMemoryError 设置当首次遭遇内存溢出时导出此时堆中相关信息"
tags: [运维, 命令]
---
-XX:+HeapDumpOnOutOfMemoryError 设置当首次遭遇内存溢出时导出此时堆中相关信息
-XX:HeapDumpPath=/tmp/heapdump.hprof 指定导出堆信息时的路径或文件名





-Xlog:gc*:file=/logs/gc_%p_%t.log:time,pid:filecount=5,filesize=20M

