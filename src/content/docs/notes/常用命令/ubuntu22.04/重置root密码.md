---
title: "重置root密码"
date: 2024-09-14
description: "忘记root密码解决办法："
tags: [运维, 命令]
---
忘记root密码解决办法：



重启电脑，并在GRUB菜单出现时选择Ubuntu的启动项。

按下 e 键来编辑启动项。

找到以 linux 开头的行，通常包含 quiet splash。

在这一行的末尾添加 rw init=/bin/bash。

按下 Ctrl + X 或 F10 来启动系统。

系统启动后，你将进入一个bash shell。

挂载根文件系统为可写：mount -o remount,rw /。

重置密码：passwd username（将username替换为实际的用户名）。

输入新密码并确认。

重新启动系统：exec /sbin/init。