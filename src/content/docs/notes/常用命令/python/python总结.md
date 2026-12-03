---
title: "python总结"
date: 2024-02-18
description: "参考：https://zhuanlan.zhihu.com/p/566352159"
tags: [运维, 命令]
---
参考：https://zhuanlan.zhihu.com/p/566352159

1.递归函数：自己调用自己的函数 , 叫做递归函数

```
def digui(n):
    print(n,"===")
    if n > 0:
        digui(n-1)
    print(n,"----------")
digui(20)
```

2.匿名函数lambda 函数表达式:  只实现一些简单的函数功能,但是写法非常简便

```
lambda_add_ten = lambda x: x + 10
print(lambda_add_ten(5))
```

```
#配合高阶函数使用
lst=[1,2,3,44,54,66,345,65,3345]
rst=filter(lambda n : True if n % 2 == 0 else False,lst )
print(list(rst))
```

3.迭代器:
	能被next()函数调用并不断返回下一个值的对象称为迭代器(Iterator  迭代器是对象)
概念:
	迭代器指的是迭代取值的工具，迭代是一个重复的过程，每次重复都是基于上一次的结果而继续的，
	单纯的重复并不是迭代
特征:
	并不依赖索引,而通过next指针(内存地址寻址)迭代所有数据,一次只取一个值,
	而不是一股脑的把所有数据放进内存.大大节省空间,
	

4.装饰器：
定义:装饰器用于拓展原来函数功能的一种语法,返回新函数替换旧函数
优点:在不更改原函数代码的前提下 给函数拓展新的功能

```
def kuozhan(_func):
    def newfunc():
        print("你好one")
        _func()
        print("你好two")
    return newfunc
@kuozhan
def func():
    print("哈哈....")
func()
```

5.推导式
通过一行循环判断,遍历出一系列数据的方式是推导式
语法: val for val in Iterable (把想要的值写在 for的左侧)
里面是一行循环判断!根据套在推导式外层的符号判断具体是什么类型的推导式

推导式种类三种:
    [val for val in Iterable]  列表推导式
    {val for val in Iterable}  集合推导式
    {a:b for a,b in iterable}  字典推导式



6.生成器：生成器本质是迭代器，允许自定义逻辑的迭代器
生成器可以用两种方式创建:
    (1)生成器表达式  (里面是推导式,外面用圆括号)
    (2)生成器函数    (用def定义,里面含有yield)
(1) 生成器表达式 (里面是推导式,外面用圆括号)

```
gen = (i for i in range(10))
print(gen)
```

7.深浅copy

(1)浅拷贝:  浅拷贝只拷贝外层列表  内层列表跟随原列表进行改变

浅拷贝copy.copy(listvar) 或者 listvar.copy()

(2)深拷贝:  拷贝整个列表  内外列表都不跟随原列表进行改变

深拷贝copy.deepcopy(listvar)

注意:copy模块的copy方法 和 python内置的函数copy一样 都是浅拷贝

```
import copy
#浅copy
lst1 = [1,2,3,[4,5,6]]
lst2 = copy.copy(lst1)
lst1[-1].append(77)
lst1.append(8888)
print(lst2)
print(lst1)
#深copy
lst1 = [1,2,3,[4,5,6]]
lst2 = copy.deepcopy(lst1)
lst1[-1].append(999)
print(lst2)
print(lst1)
```

8.序列化：json   主要应用于传输数据 , 序列化成字符串



9.闭包

闭包函数：
互相嵌套的两个函数，如果内函数使用了外函数的局部变量
并且外函数把内函数返回出来的过程，叫做闭包
里面的内函数叫做闭包函数

是不是闭包：
  1.内函数用了外函数的那个局部变量
  2.外函数返回内函数

```
def out():
    f="哥哥"
    def inner():
        print("{}你好".format(f))
    return inner
func=out()
func()  ##func=out  func()=inner()
```

