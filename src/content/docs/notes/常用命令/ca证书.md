---
title: "ca证书"
date: 2026-12-03
description: "<!--"
tags: [运维, 命令]
---
<!-- 
openssl用途：
创建和管理私钥，公钥和参数
公钥加密操作
创建 X.509 证书，CSR 和 CRL
消息摘要的计算
使用密码进行加密和解密
SSL/TLS 客户端和服务器测试
处理 S/MIME 签名或加密的邮件
时间戳请求，生成和验证

CSR是英文Certificate Signing Request的缩写，即证书签名请求
CSR是一个base64格式的一串字符串，并且以-----BEGIN CERTIFICATE REQUEST-----开头，并以-----END CERTIFICATE REQUEST-----为结尾
 -->

#### pfx文件， 包含公钥和私钥的加密文件
#### 提取私钥
```
openssl pkcs12 -in filename.pfx -nocerts -out privatekey.pem
```

#### 提取公钥
```
openssl pkcs12 -in filename.pfx -clcerts -nokeys -out publickey.pem 
```

#### 查看key信息（私钥）
```
openssl rsa -text -in **.key
```


#### 查看公钥明细
```
openssl rsa -pubin -in rsa_public_key.pem -noout -text

```

#### 查看证书信息
```
openssl x509 -text -noout -in  *.crt
```



#### 获取完整证书链
<!-- 使用客户提供的ssl证书时，出现如题故障现象，需要检查ssl证书链完整性，一般公钥证书文件只有一段必定有问题 -->
https://myssl.com/chain_download.html

#### 创建私钥
```
openssl genrsa [-out filename] [-passout arg] [-des] [-des3] [-idea] [-f4] [-3] [-rand   file(s)] [-engine id] [numbits]
参数：
-out fiename: 指定输出文件。如果没有设定此选项，将会输出到标准输出。
-passout arg: 指定密码来源。
-des|-des3|-idea：用来加密私钥文件的三种对称加密算法。
-F4|-3：指定指数。-f4为0x1001  
-rand file(s)：指定随机种子。
-engine id：硬件引擎。
numbits:  生成的密钥位数。必须是本指令的最后一个参数。默认为512bits。
```


#### 举例
```
openssl genrsa -des3 -out prikey.pem -f4 1024
openssl genrsa -out ca.key 2048
openssl genrsa -out rsa.pem -passout pass:<your-password> -des3 1024
```



#### 根据私钥生成公钥
```
openssl rsa -in rsa_private_key.pem -pubout -out rsa_public_key.pem

```

#### 生成证书
openssl req -x509 -new -nodes -key ca.key -subj "/CN=192.0.2.35" -days 34000 -out ca.crt

#### 私钥PEM转DER
```
openssl rsa -in rsa_private.key -outform der -out rsa_aes_private.der
-inform和-outform 参数制定输入输出格式，由der转pem格式同理
```

<!-- 生成csr文件 -->
#### 同时生成私钥和csr
```
openssl req -newkey rsa:2048 -nodes -keyout domain.key -out domain.csr

## 
```

#### 先生成私钥再生成csr
```
openssl genrsa -out domain.key 2048
openssl req -new -key domain.key -out domain.csr
```


#### 从现有的私钥和证书生成csr（如果你想更新现有的证书，但由于某些原因，你或你的 CA 没有原始的 CSR，请使用这个方法）
```
openssl x509 -in domain.crt -signkey domain.key -x509toreq -out domain.csr
说明： 选项 -x509toreq 指定你使用一个 X509 证书来制作 CSR。
```

<!-- 自签证书是用自己的私钥签署的证书 -->

<!-- 参考： https://blog.csdn.net/liuxiao723846/article/details/127623841 -->

<!-- 提供csr文件给客户 -->
#### 用OpenSSL生成私钥
```
openssl genrsa -out domain.key 2048
```


#### 然后，使用私钥生成CSR文件（CSR文件中的信息，包括域名，公司名称，地址，城市，省份/州和国家等信息）
```
openssl req -new -key domain.key -out domain.csr
```

<!-- 客户提供p7b文件 -->
<!-- p7b证书转化为pem -->
windows打开证书， 右击--所有任务--导出--选择base64或者der编码
#### cer转化为pem
```
openssl x509 -inform der/base64 -in testa.cer -out testa.pem
```



#### 添加根证书

centos：把根证书**.crt 复制到： /etc/pki/ca-trust/source/anchors/

执行：update-ca-trust

windows：

![](/images/notes/ca-cert-arch.png)



