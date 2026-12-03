---
title: "TCP和UDP代理"
date: 2026-03-04
description: "说明：tcp代理在stream指令块进行声明，位于main内和http指令块同级"
tags: [运维, 命令]
---
```
stream{
	upstream backend {
		hash $remote_addr consistent;
		server 192.12.2.2:8080 weight=5 max_fails=3 fail_timeout=30s;
		server .....
	}
	server {
		listen 12345;
		proxy_connect_timeout 1s;
		proxy_timeout 3s;
		proxy_paas backend;
	}
}

```

说明：tcp代理在stream指令块进行声明，位于main内和http指令块同级

反向代理的upstream支持DNS域名（如ip_hash\socket）配置、故障转移配置

当proxy_pass代理TCP时，没有http://前缀



其他指令：

| 指令                | 语法                                 | 含义                                                         |
| ------------------- | ------------------------------------ | ------------------------------------------------------------ |
| proxy_bind          | proxy_bind address [transparent] off | off表示请求将会使用系统自动分配的本地ip地址，即后端服务看不到用户真实的ip |
| proxy_next_upstream | on \| off                            | 当前后端服务器建立不了连接时，该指令用来确认是否将客户端连接传递给下一个后端 |
| proxy_download_rate |                                      | 限速， 默认0 ，不限制                                        |
|                     |                                      |                                                              |
|                     |                                      |                                                              |

