---
title: "acme生产ssl证书"
date: 2026-09-13
description: "1.部署acme"
tags: [运维, 命令]
---
1.部署acme

```
git clone https://github.com/acmesh-official/acme.sh.git
cd ./acme.sh
./acme.sh --install -m 764832687@qq.com

```

2.切换证书类型

目前支持的CA证书分别是 `Let’s Encrypt`、`Buypass`、`ZeroSSL`、`SSL.com` 和 `Google Public CA`，默认使用 ZeroSSL，如果需要更换可以使用如下命令：

```
#切换 Let’s Encrypt
acme.sh --set-default-ca --server letsencrypt
#切换 Google
acme.sh --set-default-ca --server google
以此类推！
```

3.生成证书

HTTP验证：

域名需要能解析到对应的机器，且有公网ip

```
直接签发
只需要指定域名，并指定域名所在的网站根目录. acme.sh 会全自动的生成验证文件，并放到网站的根目录，验证完成后会聪明地删除验证文件，整个过程没有任何副作用
acme.sh --issue -d mydomain.com -d www.mydomain.com --webroot /home/wwwroot/mydomain.com/

使用nginx模式
如果你用的 Nginx 服务器，或者反代，acme.sh 还可以智能地从 Nginx 的配置中自动完成验证，你不需要指定网站根目录
acme.sh --issue --nginx -d example.com -d www.example.com -d cp.example.com

使用独立服务模式
如果服务器上没有运行任何 Web 服务，80 端口是空闲的，那么 acme.sh 还能假装自己是一个 WebServer，临时监听 80 端口，完成验证:
acme.sh --issue --standalone -d example.com -d www.example.com -d cp.example.com


```

DNS验证：

```
手动验证
这需要你手动在域名上添加一条 TXT 解析记录，验证域名所有权。
注意，如果使用手动验证，acme.sh 将无法自动更新证书，每次都需要手动添加解析来验证域名所有权。如果有自动更新证书的需求，请使用自动验证（DNS API）。
acme.sh --issue --dns -d example.com -d www.example.com -d cp.example.com


自动验证（DNS API）
DNS 方式的真正强大之处在于可以使用域名解析商提供的 API 自动添加 TXT 记录，且在完成验证后删除对应的记录。
acme.sh 目前支持超过一百家的 DNS API。
以 DNSPod.cn 为例，你需要先登录到 DNSPod.cn，拿到你的 DNSPod API Key 和 ID 并设置：
export DP_Id="1234"
export DP_Key="sADDsdasdgdsf"
现在我们可以签发通配符证书了：
acme.sh --issue --dns dns_dp -d example.com -d *.example.com
```

```
阿里自动验证（DNS API）配置的account.conf文件
root@paas-test-ubuntu:~/.acme.sh# cat account.conf
LOG_FILE='/root/.acme.sh/acme.sh.log'
#LOG_LEVEL=1
#AUTO_UPGRADE="1"
#NO_TIMESTAMP=1   
ACCOUNT_EMAIL='<your-email>'
UPGRADE_HASH='<hash>'
DEFAULT_ACME_SERVER='https://acme-v02.api.letsencrypt.org/directory'
SAVED_Tencent_SecretId='<tencent-secret-id>'
SAVED_Tencent_SecretKey='<tencent-secret-key>'
#SAVED_Ali_Key='<ali-access-key-id>'
#SAVED_Ali_Secret='<ali-access-key-secret>'
SAVED_Ali_Key='<ali-access-key-id>'
SAVED_Ali_Secret='<ali-access-key-secret>'
USER_PATH='/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/games:/usr/local/games:/snap/bin'
root@paas-test-ubuntu:~/.acme.sh# pwd
/root/.acme.sh

```



官网：https://github.com/acmesh-official/acme.sh/wiki/%E8%AF%B4%E6%98%8E

```
~/.acme目录：
acme.sh --issue --dns dns_ali -d *.prod.gct-china.com -d *.gct-china.com --fullchain-file prodchina.pem --key-file prodchina.key


openssl x509 -text -noout -in prodchina.pem
```

```
查看已安装证书信息
acme.sh --info -d example.com
强制续签证书
acme.sh --renew -d example.com --force
```

