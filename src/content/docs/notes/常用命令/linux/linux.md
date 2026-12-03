---
title: "linux"
date: 2026-12-03
description: "硬链接(只支持文件， 两个文件名指向一个数据（多个文件名指向同一个inode），且删除一个文件不影响数据本身)"
tags: [运维, 命令]
---
#### 链接
硬链接(只支持文件， 两个文件名指向一个数据（多个文件名指向同一个inode），且删除一个文件不影响数据本身)
软连接 ln -s 源文件 模板文件
ln -s /test  /test1
删除软链接： rm /test1

<!-- 磁盘格式化挂载相关 -->
#### 查看磁盘分区类型（常用：MBR和GPT,GPT支持2TB以上）
parted /dev/sda  print


#### MBR分区表试用fdisk， GPT分区表用gdisk（gdisk默认一般没有安装）
## 注意： 可以选择用parted替代fdisk和gdisk
#### fdisk /dev/sda


#### 创建分区之后，此时磁盘还在使用， 担心系统出问题， 分区表并没有更新。需要重启系统或者partprobe [-s]


##### 文件系统格式化mkfs.ext4 ,mkfs.xfs
mkfs.xfs /dev/sda1

#### parted 进行分区操作
parted [设备] [命令] [参数]
新增分区： mkpart [primary | logical | Extended]  [ext4 | vfat | xfs] 开始 结束
显示：print
删除分区： rm [partition]
#### 举例：
parted /dev/vdb "mklabel gpt"     yes
echo "Ignore" | parted /dev/vdb "mkpart primary xfs 0% 100%"   



<!-- 文件系统检测 -->

#### xfs_repair [-fnd] 设备名称  注意：修复时该文件系统不能被挂载
-f: 后面的设备其实是个文件而不是实体设备
-n：单纯检查并不修改文件系统的任何数据（检查而已）
-d: 通常用在担任维护模式下面， 针对根目录(/)进行检查和修复操作，很危险， 谨慎操作

#### fsck.ext4  [-pf] [-b 超级区块] 设备名称
-p: 当文件系统在修复时，若需要回复y操作时，自动回复y来进行修复
-f：强制检测
-D：针对文件系统下目录进行最佳配置

#### xfs_admin 修改xfs文件系统的UUID和Label name
xfs_admin [-lu] [-L label ] [-U uuid] 设备文件名
-l: 列出这个设备的label name
-u：列出这个设备的uuid
-L: 设置这个设备的label name
-U： 设置这个设备的UUID

<!-- 交换分区 -->
#### 物理分区创建内存交换分区
gdisk /dev/sdb
## 注意Hex code or GUID: 8200
partprobe
lsblk
mkswap /deb/sdb1
blkid /dev/sdb1
free 
swapon /dev/sdb1
free 
swapon -s
#### 文件创建内存交换文件（如果物理分区无法支持的环境）
## [root@localhost ~]# dd if=/dev/zero of=/tmp/swap bs=1M count=128
128+0 records in
128+0 records out
134217728 bytes (134 MB) copied, 0.291362 s, 461 MB/s

## [root@localhost ~]# mkswap /tmp/swap 
Setting up swapspace version 1, size = 131068 KiB
no label, UUID=6fdc0665-aa4f-4e4f-83c0-efaa375ec9e4
[root@localhost ~]# swopon /tmp/swap 
-bash: swopon: command not found
## [root@localhost ~]# swapon /tmp/swap 
swapon: /tmp/swap: insecure permissions 0644, 0600 suggested.
## [root@localhost ~]# swapon -s
Filename				Type		Size	Used	Priority
/dev/dm-1                              	partition	2097148	0	-2
/dev/sdb1                              	partition	524284	0	-3
/tmp/swap                              	file	131068	0	-4
[root@localhost ~]# free -m
              total        used        free      shared  buff/cache   available
Mem:            972         130         299          25         542         678
Swap:          2687           0        2687


<!-- 文件解压缩,针对单一文件 -->
#### 文件解压缩
## gzip [-cdtv#] 文件名
-c: 将压缩数据输出到屏幕上，可通过数据流重定向来处理
-d： 解压缩参数
-t： 可以用了检验一个压缩文件的一致性，看看文件的有无错误
-v： 可以显示出原文件/压缩文件的压缩比等信息
-#： #为数字的意思， 代表压缩等级， -1最快，但是压缩比最差，-9最慢，压缩比最好， 默认-6
## zcat **.gz 查看压缩文件内容

## bzip2 [-cdkzv#] 文件名   
### 优于gzip
-c: 将压缩数据输出到屏幕上，可通过数据流重定向来处理
-d： 解压缩参数
-k：保留原始文件，而不会删除原始文件
-z：压缩参数， 默认参数
-v：压缩比信息
-#： 与gzip同理
### bzcat 文件名.bz2 查看压缩文件内容

## xz [-dtlkc#] 文件名
-d： 解压参数
-t： 测试压缩文件的完整性，看有没有错误
-l：列出压缩文件的相关信息
-k： 保留原文件不删除
-c：将压缩数据输出到屏幕上，可通过数据流重定向来处理
### xcat 文件名.xz

## tar 
tar [-z|-j|-J] [cv] [-f 带创建的新文件名] filename <==>打包与压缩
tar [-z|-j-J] [tv] [-f 既有的tar文件名] <==> 查看文件名
tar [-z|-j|-J] [xv] [-f 既有的tar文件名] [-C 目录] <==> 解压缩
参数：
-c: 建立打包文件，可搭配-v来查看过程中被打包的文件名(filename);
-t：查看打包文件的内容含有哪些文件名，重点查看文件名;
-x：解压缩，可以与-C在特定目录解压，特别留意的是，-c -t -x不可同事出现在一串命令行中;
-z：通过gzip的执行进行压缩/解压缩： 此时文件名最好为*.tar.gz;
-j: 通过bzip2的支持进行压缩/解压缩： 此时文件名最好为*.tar.bz2
-J: 通过xz的执行进行压缩/解压缩： 此时文件名最好为: *.tar.xz ，特别留意，-z -j -J不可以同事出现在一串命令行中
-v：在压缩/解压缩的过程中，将正在处理的文件名显示出来
-f filename： -f后面要立刻接要被处理的文件名，建议-f单独写一个选项
-C 目录：这个选项用在特定目录解压缩
-p：保留备份数据的原本权限和属性，常用在重要的配置文件压缩
-P：保留绝对路径，亦及允许备份数据中含有根目录存在之意
举例：
压缩： tar -jcz -f filename.tar.bz2 要被压缩的文件或目录
查询： tar -jtv -f filename.tar.bz2
解压缩： tar -jxv -f filename.tar.bz2 -C 欲解压缩的目录

<!-- 文件系统的备份还原 -->
## xfsdump 备份文件系统（需要安装yum install xfsdump）
xfsdump [-L S_label] [-M M_label] [-l #] [-f 备份文件] 待备份数据
选项和参数：
-L：xfsdump会记录每次备份的session标头，这里可以填写针对此文件系统的简易说明
-M： xfsdump可以记录存储媒介的标头，这里可以填写此媒介的简易说明
-l：是L的小写，就是执行等级，有0~9共10个等级（默认0，即完整备份）
-f： 有点类似tar，后面接产生的文件， 亦可接例如/dev/sto社保文件名或其他一般文件文件名等
-I：从/var/lib/xfsdump/inventory 列出目前备份的信息状态

举例： xfsdump -l 0 -L boot_all -M boot_all -f /srv/boot.dump /boot
## xfsrestore 还原
xfsrestore [-f 备份文件] [-L S_label] [-s] 待恢复目录  <==> 单一文件全系统恢复
xfsrestore [-f 备份文件] -r 待恢复目录  <==> 通过增量备份文件来恢复系统


## dd  制作文件， 备份 ， dd可以读取磁盘社保的内容，然后将整个设备备份成一个文件
dd if="input-file" of="ooutput-file" bs="block-size" count="number"
bs: block默认大小512 Bytes
举例：
1.备份文件
dd if=/etc/passwd of=/tmp/pass.bak
2.光盘文件备份成镜像文件
dd if=/dev/sr0 of=/tmp/system.iso
3.镜像文件刻录到U盘
dd if=/tmp/system.iso of=/dev/usb
4.备份文件系统
dd if=/dev/vda1 of=/tmp/vda1.img
5.复制一个硬盘分区内容到新分区里
dd if=/dev/old of=/dev/new
xfs_repair -L /dev/new 清除log
uuidgen  #生成一个新的uuid
xfs_admin -U uuid /dev/new # 因为xfs文件系统主要使用uuid来识别文件系统， 但我们使用dd复制， 连uuid也都复制成相同的
mount /dev/new /mnt
xfs_growfs /mnt # 文件系统放大



<!-- vim编辑 -->
## 常用按键
ctrl+f: 屏幕向下移动一页
ctl+b: 屏幕向上移动一页
0或者home： 移动到行最前面
$或End: 移动到行末尾
G: 移动到文件最后一行
gg： 移动到文件第一行
n+Enter： n为数字， 光标向下移动n行
:n1,n2s/word1/word2/g : n1和n2为数字，在第n1和n2行之间寻找word1这个字符串，并将该字符串替换为word2
:1,$s/word1/word2/g: 从第一行到最后一行，寻找word1这个字符串，并将该字符串替换为word2
x : x为向后删除一个字符 X为向前删除一个字符
nx ： 向后删除n个字符
dd: 删除（剪切）光标所在整行
yy： 复制光标哪一行
u： 恢复前一个操作
ctrl+r： 重做上一个操
### 举例，处理ansible hosts类似规正文档：
ctrl+v :字符选择， 会将光标经过的地方标记白  
y： 把白色地方复制起来
p： 把刚刚复制的区块，在光标所在粘贴
### 多窗口功能
vi filename
:sp {filenaemnew}
ctrl+w切换两个文件窗口

## DOS与linux的换行符（中文字符）
cat -A 可以查看DOS建立的文件特殊格式换行符^M$
安装：  yum install dos2unix -y
dos2unix [-kn] file [newfile]
unix2dos [-kn] file [newfile]
参数：
-k：保留文件原本的mtime时间格式
-n：保留原本的旧文件
<!-- 
unix2dos -n host hostdos
[root@localhost ~]# cat -A hostdos 
jihost1 191^I^M$
host2 192 host2^M$
host3 193 host3^M$
 -->

 ## 语系编码转换
 查看编码： file filename
 iconv --list
 icon -f 原本编码 -t 新编码 filename [-o newfiel]
 参数：
 --list：列出iconv支持语系数据
 -f：from，亦即来源之意，后接原本的编码格式
 -t：to，亦即后来的新编码要是什么格式
 -o file：如果要保留原本的文件， 那么使用-o新文件名，可以建立新编码文件


<!-- bash -->
##
[ctrl]+u/[ctrl]+k: 从光标向前删除及向后删除
[ctrl]+a/[ctrl]+e: 让光标移动到整个命令串的最前面、最后面

## 变量
注意： 
1.=两边不可有空格
2.双引号内的特殊字符如$等，可以保有原本的特性
3.单引号内的特殊字符则仅为一般字符（纯文本）
4.转义符\将特殊符号变成一般字符（如enter、$、\、空格、'）
### 查看所有环境变量 env（默认环境变量）  set(包含自定义变量等) 
### 取消变量功能 unset
### 提示字符的设置  $:本shell的pid ?：关于上个执行命令的返回值
### read 读取来自键盘输入的变量，用户交互
read [-pt]  variable
参数：
-p：后面可以接提示符
-t：后面可以接等待的秒数
### declare 声明变量的类型
declare [-aixr] variable
参数：
-a： 将后面名为variable的变量定义成为数组(array)类型
-i：将后面名为variable的变老了定义为整数类型
-x：与export一样，就是将后面的variable变成环境变量
-r：将变量设置成为readonly类型， 该变量不可被更改内容， 也不能unset
### ulimit 文件系统及程序限制
ulimit -a 查看
### alias、unalias 命令别名设置
alias [别名]='命令 选项'
举例： alias kube='kubectl'
### history 历史命令
参数：
n：数字， 列出最近n条命令
-c： 清除目前shell所有history内容
-a：将目前新增的history命令新增入histfiles中， 如果没有加histfiles，则默认写入~/.bash_history
-r: 将histfiles的内容读到目前这个shell的history记录中
-w： 将目前的history记录内容写入history记录

### cat /etc/issue   终端登陆界面
### cat /etc/motd 登陆后显示的信息






<!-- 网络 -->
## 查看网卡、修改网卡的uuid信息
 nmcli con show （需要systemctl start NetworkManager启动情况）
 修改网卡uuid
 uuidgen获取新的uuid
 修改网卡/etc/sysconfig/network-scripts/ifcfg-ens36的uuid 
 这时候重启network可能会导致启动失败
 重启：  systemctl restart NetworkManager
 重启： systemctl restart network
查看uuid的变化： nmcli con show


<!-- 查看系统 -->
#### 查看各种linux系统
Debian 系镜像: cat /etc/issue
Redhat 系镜像: cat /etc/redhat-release
Alpine 系镜像: cat /etc/os-release



curl使用

测试网络

curl -o /dev/null -s -w time_namelookup:"\t"%{time_namelookup}"\n"time_connect:"\t\t"%{time_connect}"\n"time_appconnect:"\t"%{time_appconnect}"\n"time_pretransfer:"\t"%{time_pretransfer}"\n"time_starttransfer:"\t"%{time_starttransfer}"\n"time_total:"\t\t"%{time_total}"\n"time_redirect:"\t\t"%{time_redirect}"\n" "https://devau.cnooc.com.cn/idp/restful/assemble/IDPAuthenticate"



访问https，通过ssl证书访问

注意：--insecure需要添加，因为是自签名证书

 curl --cert /etc/kubernetes/pki/apiserver-kubelet-client.crt --key /etc/kubernetes/pki/apiserver-kubelet-client.key  --insecure https://11.0.1.134:6443/metrics



正向代理验证， 且加了用户密码

 curl -I http://lanxinplus.shj.tl:1180/lanxin/ --proxy-basic --proxy-user tlga:xObfkwkOBsb8t06O  -v -x 192.0.2.44:20000



获取时间范围内的日志：

sed -n '/2023-11-01 00:00:00/,/2023-11-01 10:00:00/p' ***.log

awk '/2023-06-01 00:00:00/,/2023-06-01 01:00:00/' ***.log



列出大于100M的文件

find / -size +100M -type f    

小大排序： ls -lhSr

大--小： ls -lhS



### pstree安装   yum install psmisc



共享文件：

```
方法一：
源文件所在机器执行命令：nc -l 10017 < abc.sh``
目标机器执行命令：nc 1.1.1.1 10017 > abc.sh

方法二：
源文件所在机器执行命令：python -m SimpleHTTPServer 10010目标机器执行命令：wget http://1.1.1.1:10010/abc.sh如果目标机器为办公网本地机器，也可通过浏览器访问上述链接（http://1.1.1.1:10010/abc.sh）进行文件下载

```



整理碎片：

```
sudo yum install xfsprogs
sudo xfs_fsr -v /mount/point
```





```
#有可能损坏数据
badblocks -sv /dev/sdx

#fsck（文件系统检查）主要用于检查和修复文件系统中的错误
sudo fsck /dev/sdxn
```



rsync

```
rsync [选项] 源路径 目标路径
```

| `-a`       | 归档模式（保留权限、递归同步等，等同于 `-rlptgoD`）     |
| ---------- | ------------------------------------------------------- |
| `-v`       | 显示详细输出（可叠加 `-vv` 或 `-vvv` 更详细）           |
| `-z`       | 压缩传输（适合带宽受限场景）                            |
| `-P`       | 显示进度，支持断点续传（等同于 `--progress --partial`） |
| `--delete` | 删除目标端多余文件（保持严格同步）                      |
| `-n`       | 模拟运行（不实际传输，用于测试命令）                    |

```
# 添加递归
rsync -r --delete  --dry-run /data/bak/ /nfsbak/
```




