---
title: "慢sql排查"
date: 2026-11-20
description: "------"
tags: [运维, 命令]
---
# PostgreSQL 慢 SQL / 锁等待排查笔记

> 背景：WMS 业务（em_material / em_container / em_pack_level_tree 等表）偶发 SQL 执行慢，日志出现 `cost=593.5ms`。本文记录完整的排查方法、已落地的配置、发现的问题及后续行动。
>
> 整理日期：2026-11-11

------

## 一、实时排查堵塞（慢的时候立刻执行）

### 1. 查看当前活动会话

```
SELECT pid, usename, datname, state, wait_event_type, wait_event,
       now() - query_start AS duration,
       left(query, 200) AS query
FROM pg_stat_activity
WHERE state <> 'idle'
  AND pid <> pg_backend_pid()
ORDER BY query_start;
```

判断要点：

- `wait_event_type = 'Lock'` → 在等锁（被堵塞）
- `wait_event_type = 'IO' / 'LWLock'` → 不是堵塞，是 IO 或内部瓶颈
- `state = 'idle in transaction'` → **重点嫌疑**：开了事务不提交，持锁不放

### 2. 找堵塞链（谁在堵谁）

```
SELECT a.pid AS blocked_pid,
       left(a.query, 80) AS blocked_sql,
       pg_blocking_pids(a.pid) AS blocking_pids
FROM pg_stat_activity a
WHERE cardinality(pg_blocking_pids(a.pid)) > 0;
```

拿到 blocking_pid 后查源头详情：

```
SELECT pid, usename, state, now() - xact_start AS xact_duration, left(query, 200)
FROM pg_stat_activity
WHERE pid = <blocking_pid>;
```

### 3. 看锁表

```
SELECT l.pid, l.locktype, l.relation::regclass AS table_name, l.mode, l.granted
FROM pg_locks l
WHERE NOT l.granted;   -- 没拿到锁的请求
```

------

## 二、应急止血

```
-- 温和：只取消正在跑的 SQL（事务还在，锁可能不释放）
SELECT pg_cancel_backend(<pid>);

-- 强硬：断开连接，事务回滚、锁释放（适用于 idle in transaction 挂死）
SELECT pg_terminate_backend(<pid>);
```

批量清理挂死事务（慎用）：

```
SELECT pg_terminate_backend(pid)
FROM pg_stat_activity
WHERE state = 'idle in transaction'
  AND xact_start < now() - interval '10 minutes'
  AND pid <> pg_backend_pid();
```

------

## 三、根治：按堵塞类型对症下药

| 场景                            | 根因                                      | 修复                                                         |
| :------------------------------ | :---------------------------------------- | :----------------------------------------------------------- |
| `idle in transaction`（最常见） | 代码开事务后异常/遗漏，未 commit/rollback | 代码确保事务边界 + 数据库兜底参数（见下）                    |
| 行锁冲突                        | 多请求同时 UPDATE 同一行                  | 缩短事务；乐观锁（data_version）；`lock_timeout` / `FOR UPDATE NOWAIT` |
| DDL 堵全线                      | `ALTER TABLE` 的 ACCESS EXCLUSIVE 锁排队  | 索引用 `CREATE INDEX CONCURRENTLY`；DDL 前 `SET lock_timeout='3s'` |
| 长事务/批量 Job                 | 大 UPDATE 一次改太多                      | 拆小批提交；报表走只读库；Job 错峰                           |
| 死锁                            | 加锁顺序不一致                            | 所有代码路径按同一顺序锁资源（如按 id 排序）                 |

数据库兜底参数（最有效的一条）：

```
idle_in_transaction_session_timeout = '60s'   -- 空闲事务60秒自动回滚
```

------

## 四、监控配置（已在 prod_y07zhtl 库落地）

### 已执行（库级，新连接生效，无需重启）

```
ALTER DATABASE prod_y07zhtl SET log_min_duration_statement = '500ms';
ALTER DATABASE prod_y07zhtl SET log_lock_waits = on;
ALTER DATABASE prod_y07zhtl SET deadlock_timeout = '1s';
ALTER SYSTEM SET log_line_prefix = '%m [%p] user=%u db=%d app=%a vxid=%v txid=%x ';
CREATE EXTENSION IF NOT EXISTS pg_stat_statements;
```

### 注意点

- `shared_preload_libraries` 已含 `pg_stat_statements`，所以建扩展不用重启
- **库级设置只对新连接生效**：旧 psql 会话 `SHOW` 还是旧值；应用连接池需重启/轮换后全量生效
- 验证设置已存上：

```
SELECT d.datname, s.setconfig
FROM pg_db_role_setting s
JOIN pg_database d ON d.oid = s.setdatabase
WHERE d.datname = 'prod_y07zhtl';
```

### 验证日志落盘

```
SHOW log_destination;
SHOW logging_collector;
SHOW log_directory;
SHOW data_directory;
SELECT pg_sleep(1);   -- 然后去日志文件 grep "duration" 确认
```

------

## 五、pg_stat_statements 使用

### 统计起点与重置

```
-- 查看统计从何时开始累积（PG14+）
SELECT stats_reset FROM pg_stat_statements_info;

-- 清空重新统计（不影响业务）
SELECT pg_stat_statements_reset();
```

清零时机：数据库重启 / 手动 reset。`calls`、`rows` 是累计值，看问题要看 `avg_ms`。

### 常用分析 SQL

```
-- TOP 慢（按平均耗时）
SELECT left(query, 100) AS sql, calls,
       round(mean_exec_time::numeric, 1) AS avg_ms,
       round(max_exec_time::numeric, 1) AS max_ms,
       rows
FROM pg_stat_statements
ORDER BY mean_exec_time DESC LIMIT 20;

-- TOP 总耗时
SELECT left(query, 100) AS sql, calls,
       round(total_exec_time::numeric/1000, 1) AS total_sec
FROM pg_stat_statements
ORDER BY total_exec_time DESC LIMIT 20;
```

------

## 六、本次发现的问题（约 1 天累积数据）

### 1. 全表 SELECT（最严重，rows 累计 13 亿）

```
SELECT ... FROM em_pack_level_tree            -- 无 WHERE，整表拉取
SELECT ... FROM em_material_consuming_tree    -- 无 WHERE，整表拉取
```

- 每次捞几十万行到 Java 内存过滤
- **行动**：改代码，加 `tenant_id` / `mfg_order_id` / `container_id` 过滤，或加缓存

### 2. 平均快但偶发极慢（典型堵塞特征）

```
em_container.workflow...   avg=495ms   max=68009ms
em_pack_level_tree...      avg=450ms   max=80315ms
```

- 执行计划不会忽好忽坏 → 大概率锁等待
- **行动**：等复现时查 PG 日志 `grep "still waiting for"` 实锤

### 3. 大表 COUNT(*) 分页

```
SELECT COUNT(*) FROM em_container    avg=2028ms  max=34002ms
```

- **行动**：确认是否分页插件自动生成；改不带 count 分页或近似值 `reltuples`

### 4. 待建索引

```
CREATE INDEX CONCURRENTLY idx_plt_container_id ON em_pack_level_tree(container_id);
CREATE INDEX CONCURRENTLY idx_ec_status_mfg ON em_container(status_, mfg_order_id);
CREATE INDEX CONCURRENTLY idx_ec_split_sn ON em_container(split_from_id, is_sn);
```

### 5. 锁等待嫌疑 UPDATE

```
UPDATE em_pack_level_tree SET parent_id=$1, ..., full_path=$10 ... WHERE id=$12
```

- **行动**：检查代码是否在大事务里循环 UPDATE 树节点

------

## 七、下次业务报慢的标准动作

1. PG 日志按时间点搜 `duration:` 拿慢 SQL
2. 搜 `still waiting for` 确认是否锁等待
3. 是锁 → `pg_stat_activity` + `pg_blocking_pids()` 抓现场 → 杀源头
4. 不是锁 → `EXPLAIN (ANALYZE, BUFFERS)` 分析执行计划

------

## 八、行动清单（按优先级）

- \1. 代码改掉两条无 WHERE 的 tree 整表查询（收益最大）
- \2. 确认/补齐 container_id、status_+mfg_order_id 等索引
- \3. 检查 em_pack_level_tree UPDATE 是否在长事务中
- \4. 配置 `idle_in_transaction_session_timeout = '60s'`（全局，防复发）
- \5. 持续观察 pg_stat_statements，必要时 reset 后看最新周期数据