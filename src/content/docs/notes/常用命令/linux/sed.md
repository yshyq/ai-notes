---
title: "sed"
date: 2024-02-18
description: "参数说明："
tags: [运维, 命令]
---
#### sed

#### 一、语法

```
sed [-hnV][-e<script>][-f<script文件>][文本文件]
```

**参数说明**：

- -e<script>或--expression=<script> 以选项中指定的script来处理输入的文本文件。
- -f<script文件>或--file=<script文件> 以选项中指定的script文件来处理输入的文本文件。
- -h或--help 显示帮助。
- -n或--quiet或--silent 仅显示script处理后的结果。
- -V或--version 显示版本信息。

**动作说明**：

- a ：新增， a 的后面可以接字串，而这些字串会在新的一行出现(目前的下一行)～
- c ：取代， c 的后面可以接字串，这些字串可以取代 n1,n2 之间的行！
- d ：删除，因为是删除啊，所以 d 后面通常不接任何东东；
- i ：插入， i 的后面可以接字串，而这些字串会在新的一行出现(目前的上一行)；
- p ：打印，亦即将某个选择的数据印出。通常 p 会与参数 sed -n 一起运行～
- s ：取代，可以直接进行取代的工作哩！通常这个 s 的动作可以搭配正则表达式！例如 1,20s/old/new/g 就是啦！

举例：

```
#删除第3行到最后一行：
nl testfile | sed '3,$d' 
#第二行前加dirnk tea 
nl testfile | sed '2i drink tea'
#增加两行以上
nl testfile | sed '2a Drink tea or ......\
drink beer ?'
#第2到5行替换为No 2-5 number
nl testfile | sed '2,5c No 2-5 number'
#搜索包含oo关键字的行
nl testfile | sed -n '/oo/p'

```

#### 二、数据查找和替换：

```
sed 's/要被取代的字串/新的字串/g'
```

-e: 修改后内容会到标准输出，不会修改原文件

-i：修改文件

```
#将 testfile 文件中每行第一次出现的 oo 用字符串 kk 替换，然后将该文件内容输出到标准输出
sed -e 's/oo/kk/' testfile
#g 标识符表示全局查找替换，使 sed 对文件中所有符合的字符串都被替换
sed -e 's/oo/kk/g' testfile
#去掉ip开头部分内容
/sbin/ifconfig eth0 | grep 'inet addr' | sed 's/^.*addr://g'
#多点编辑
 nl testfile | sed -e '3,$d' -e 's/HELLO/RUNOOB/'
#sed 将 regular_express.txt 内每一行结尾若为 . 则换成 !
 sed -i 's/\.$/\!/g' regular_express.txt
 
#搜索开头是#，并有release内容， 把#去掉
grep  '^#'  1.txt  | grep  release | sed -e 's/#//'

#搜索结果内容，在行首添加内容
grep 'http://mirrors.cloud' 1.txt  | sed 's/^/###/'
#文本某行字符串。某字符串前添加字符
sed '/op.product.ecloud.standard/ s/]/,AAAA&/' op-urls.properties
```



匹配规则：

**\1:子串匹配标记**

![image-20240123131728871](/images/notes/sed-example.png)

高级案例

```
#修改ip地址
[root@k8s ~]# cat test 
IPADDR="1.10.11.191"
[root@k8s ~]# sed -ri 's/(IPADDR=")[^"]*/\11.10.41.93/'  test
[root@k8s ~]# cat test 
IPADDR="1.10.41.93"

#文本某行字符串。某字符串前添加字符。多次修改，先搜到95这行， 并在10前添加,AAAA
[root@k8s ~]# cat test 
IPADDR="1.10.41.95"fdsafsa
[root@k8s ~]# sed -r '/95/ s/10/,AAAA&/' test 
IPADDR="1.,AAAA10.41.95"fdsafsa
#10后添加
[root@k8s ~]# sed -r '/10/ s/10/&,AAAA/' test 
IPADDR="1.10,AAAA.41.95"fdsafsa
IPADDR="FAS10,AAAA0.2.44.55"ABC

#用子串把搜索的内容替换成新的，跟sed  's/10// ' test一样
[root@k8s ~]# sed -r '/10/ s//fdsafsa/' test 
IPADDR="1.fdsafsa.41.95"fdsafsa
IPADDR="FASfdsafsa0.2.44.55"ABC

#删除开头#行
sed -i '/^#/d' test

#搜索内容， 所在行首或行尾添加内容
[root@k8s ~]# sed -r '/44.55/ s/$/zhujienihao/' test 
IPADDR="1.10.41.95"fdsafsa
IPADDR="FAS100.2.44.55"ABCzhujienihao
[root@k8s ~]# sed -r '/44.55/ s/^/zhujienihao/' test 
IPADDR="1.10.41.95"fdsafsa
zhujienihaoIPADDR="FAS100.2.44.55"ABC

#去掉搜索结果行首#字符
[root@k8s ~]# cat test 
FSAFSA
#FDSAFA
[root@k8s ~]# sed -r '/SAFA/ s/^#//' test 
FSAFSA
FDSAFA

#输出搜索内容范围行的内容， sed -n '4,7p' 输出4到7行内容类似
[root@k8s ~]# sed -n '/100/,/FDSAF/P' test 
IPADDR="FAS100.2.44.55"ABC
FSAFSA
#FDSAFA



```

