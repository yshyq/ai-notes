---
title: "jstack"
date: 2026-10-28
description: "------"
tags: [运维, 命令]
---
# jstack 使用说明与常用命令手册

> 用途：Java 应用"慢、卡死、CPU 高"时的第一取证工具。给 JVM 拍一张线程瞬时照片，回答核心问题——**线程们在等什么**。

------

## 一、快速上手

### 1. 找到 Java 进程 PID

```
# 普通 Linux
ps aux | grep java
jps -l                    # JDK 自带，直接列出 Java 进程

# Docker 容器（注意：java 不一定是容器的 PID 1）
docker exec <容器名> sh -c "ps aux | grep java"

# Windows
jps -l
```

### 2. 抓线程快照

```
jstack <PID> > td.txt

# 容器内
docker exec <容器名> jstack <PID> > /tmp/td.txt

# 进程无响应时强制抓取（可能丢失部分信息）
jstack -F <PID> > td.txt
```

### 3. 黄金手法：两次快照对比

一次快照分不清"路过"和"卡住"，**间隔 30 秒抓两次**：

```
jstack <PID> > t1.txt && sleep 30 && jstack <PID> > t2.txt
```

- 同一线程（`nid=0x...` 相同）两次停在**同一个栈** → 真卡死
- 栈变了 → 只是路过，正常周转

> CPU 飙高场景：连抓 3~~5 次（间隔 3~~5 秒），始终 RUNNABLE 在同一方法的线程就是热点。

------

## 二、线程块怎么读

```
"http-nio-8060-exec-51" #232 daemon prio=5 os_prio=0 cpu=123ms tid=0x7f... nid=0xe9 ...
   java.lang.Thread.State: WAITING (parking)            ← 状态：卡住的方式
    at jdk.internal.misc.Unsafe.park(...)               ← 栈顶：此刻停在哪
    at java.util.concurrent.CompletableFuture.get(...)  ← 无参 get = 无超时等待，高危
    at jdk.internal.net.http.HttpClientImpl.send(...)   ← 在等一个 HTTP 响应
    at com.xxx.SomeService.webhook(...)                 ← 业务入口：谁发起的
```

**读栈口诀**：

- 从上往下读 → "在哪卡住"；从下往上读 → "谁把它带到这里"
- **栈顶帧指向谁，瓶颈就在谁**
- 线程名暴露身份：`http-nio-*` = Tomcat 业务线程；`GC Thread`、`C2 Compiler`、`VM Thread` 是 JVM 内部线程，一般跳过

------

## 三、四种线程状态速查

| 状态            | 线程在做什么                                      | 看到它先怀疑                                                 |
| :-------------- | :------------------------------------------------ | :----------------------------------------------------------- |
| `RUNNABLE`      | 在跑代码，或在读 socket / 等 CPU                  | 栈顶 `socketRead` = 等下游响应；大量 RUNNABLE + CPU 高 = 死循环 / GC |
| `BLOCKED`       | 等一把 `synchronized` 锁                          | 锁竞争；找持锁线程（栈里 `locked <0x...>` 同地址者）在干什么 |
| `WAITING`       | **无限期**等待：park / wait / join                | 无超时的异步等待（如无参 `CompletableFuture.get()`），最危险 |
| `TIMED_WAITING` | **有期限**等待：sleep / parkNanos / poll(timeout) | 多为连接池空闲线程正常待命，一般无害                         |

------

## 四、常用分析命令

### 1. 总体状态分布（建立第一印象）

```
grep "Thread.State" td.txt | sort | uniq -c | sort -rn
```

### 2. 业务线程数量统计

```
# Tomcat 工作线程总数（判断是否接近 200 默认上限）
grep -c '^"http-nio' td.txt
```

### 3. 按栈顶业务帧聚类（找"扎堆点"，核心手法）

```
grep -A4 "Thread.State" td.txt | grep "at com\.\|at io\." | sort | uniq -c | sort -rn | head -20
```

> 单个线程卡住说明不了什么，**几十个线程卡在同一个位置**才是铁证。

### 4. 关键词计数（验证嫌疑点）

```
grep -c "HikariPool" td.txt              # 有多少线程在等数据库连接
grep -c "CompletableFuture.get" td.txt   # 有多少线程在等异步结果
grep -c "socketRead" td.txt              # 有多少线程在等网络响应
```

### 5. 死锁检测

```
grep -A10 "deadlock" td.txt
# jstack 会自动检测并在文件末尾输出 "Found one Java-level deadlock"
```

### 6. 锁竞争分析

```
# 看 BLOCKED 线程在等哪把锁
grep -B1 -A10 "BLOCKED" td.txt | head -40

# 按锁地址统计谁在被抢
grep -o "waiting to lock <0x[0-9a-f]*>" td.txt | sort | uniq -c | sort -rn | head
```

### 7. 导出容器内快照到宿主机

```
docker cp <容器名>:/tmp/td.txt ./td.txt
```

------

## 五、常见故障栈特征速查表

| 栈顶特征                                             | 结论                    | 下一步                                      |
| :--------------------------------------------------- | :---------------------- | :------------------------------------------ |
| `HikariPool.getConnection` 大量排队                  | 连接池耗尽              | 查谁借了不还（DB 侧 `idle in transaction`） |
| `HttpClientImpl.send` / 无参 `CompletableFuture.get` | 等第三方响应且无超时    | curl 实测那个第三方地址                     |
| `socketRead`（目标是 5432/3306 端口）                | 慢 SQL / 数据库无响应   | 查 `pg_stat_activity` 的 active 查询        |
| 大量 `BLOCKED` + 同一 monitor 地址                   | 锁竞争                  | 找持锁线程栈                                |
| RUNNABLE 且栈在正则 / JSON / 序列化                  | CPU 热点或死循环        | 配合 `top -H` 确认                          |
| 线程栈在 GC 相关方法 + 大量 allocation               | 内存压力 / 频繁 Full GC | `jstat -gcutil <PID> 1s 10`                 |
| 文件末尾 `Found one Java-level deadlock`             | 死锁                    | 直接看 jstack 指出的线程对                  |

------

## 六、配套组合拳

| 工具               | 回答的问题                          | 命令                                                       |
| :----------------- | :---------------------------------- | :--------------------------------------------------------- |
| `top -H -p <PID>`  | 是不是 CPU 问题？哪个线程在吃 CPU？ | `top -H -p 7`                                              |
| `jstat`            | GC 是否频繁？                       | `jstat -gcutil <PID> 1s 10`                                |
| `jmap`             | 内存里都是什么对象？                | `jmap -histo:live <PID> | head -30`                        |
| `pg_stat_activity` | 数据库连接被谁占着？                | `select state, count(*) from pg_stat_activity group by 1;` |
| `docker logs`      | 卡住时刻报了什么错？                | `docker logs --since 30m <容器> | grep -i error`           |
| `curl`             | 第三方依赖活着吗？                  | `curl -w "ttfb:%{time_starttransfer}s" --max-time 8 <URL>` |

**排查顺序**：`top`（定性）→ `jstack` 两次（定位卡点）→ 数据库 / 日志（找触发源）→ curl 第三方（闭环）。

------

## 七、实战案例速记（2026-10-28 eDHR 全站 pending 事件）

1. 浏览器接口 pending → 服务器本机 curl 复现，排除网络
2. `docker stats` 资源正常 → 排除容量问题
3. `jstack` 发现 112 个 Tomcat 线程中 50+ 个 parked 在 `IpaasNsGlobalMethod.webhook` 的 `CompletableFuture.get()`
4. PG 侧 100+ 条 `idle in transaction`（`CLOSE c1` 游标残留）与卡死线程一一对应
5. 日志发现 iPaaS 流程调用 MES 鉴权 401，且 SYNC webhook 异常分支不写响应
6. 结论：第三方凭证失效 → 流程异常 → 无超时同步调用永久挂起 → 线程池 + 连接池双耗尽 → 全站瘫痪

**一句话心法**：把所有线程按"等待对象"聚类，数量最大、时间最久的那一堆，就是故障现场。