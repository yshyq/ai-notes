---
title: "FE和BE tablet版本不匹配"
date: 2026-12-03
description: "|          |                                                              |"
tags: [运维, 命令]
---
# 生产环境 Doris f_flow_log 损坏修复笔记

|          |                                                              |
| -------- | ------------------------------------------------------------ |
| **日期** | 2026-09-10                                                   |
| **环境** | 生产 Doris 2.1.8.1(单副本,BackendId=10002),schema_hash=846694208 |
| **目标** | 修复 `gct_ipaas_single.f_flow_log` 的 8 个 VERSION_ERROR tablet |
| **结果** | ✅ 40 分钟搞定,数据零损失,业务恢复正常                        |

---

## 一、问题现象

应用对 `f_flow_log` 的任意 `SELECT * / SELECT COUNT(*)` 都报错:

```
errCode = 2, detailMessage = failed to get scan range, no queryable replica found 
            in tablet: <TID>, backend: <BID>, isBad=true, lastFailedVersion=<VER>
```

写入 `INSERT INTO ... VALUES(...)` 也走不通,部分触发调度任务失败。

---

## 二、定位步骤

### 2.1 查副本状态

```sql
USE gct_ipaas_single;
ADMIN SHOW REPLICA STATUS FROM f_flow_log;
```

抽取出 8 行 VERSION_ERROR(本次实际值):

| 分组             | TabletId                                | Version | LstFailedVersion | SchemaHash | BackendId | Status        |
| ---------------- | --------------------------------------- | ------- | ---------------- | ---------- | --------- | ------------- |
| **A(p20260730)** | `2519599 / 2519601 / 2519603 / 2519605` | 5024    | 5025             | 846694208  | 10002     | VERSION_ERROR |
| **B(p20260716)** | `1011435 / 1011437 / 1011439 / 1011441` | 17785   | 17786            | 846694208  | 10002     | VERSION_ERROR |

### 2.2 确认分区归属

```sql
SHOW TABLET 2519599\G   -- PartitionName: p20260730
SHOW TABLET 1011435\G   -- PartitionName: p20260716
```

### 2.3 ⚠️ 关键一步:BE 真实版本链(必须!)

FE 报的 `Version` 不可信。**必须**用 BE 的 webserver 查真实 rowset:

```bash
BE_IP="188.20.80.201"   # 替换成你的 BE IP
BE_PORT="8040"

for t in 2519599 2519601 2519603 2519605 1011435 1011437 1011439 1011441; do
  echo "=== tablet $t ==="
  curl -s "http://${BE_IP}:${BE_PORT}/api/compaction/show?tablet_id=${t}&schema_hash=846694208" \
    | python3 -c "import json,sys; d=json.load(sys.stdin); rs=[r.split()[0] for r in d.get('rowsets',[])]; print('rowsets:', rs); print('missing:', d.get('missing_rowsets'))"
done
```

**本次实际输出**(教训核心):

```
=== tablet 2519599 ===  rowsets: ['[0-5017]']                missing: []
=== tablet 2519601 ===  rowsets: ['[0-5017]']                missing: []
=== tablet 2519603 ===  rowsets: ['[0-5017]']                missing: []
=== tablet 2519605 ===  rowsets: ['[0-5017]']                missing: []
=== tablet 1011435 ===  rowsets: ['[0-17769]']               missing: []
=== tablet 1011437 ===  rowsets: ['[0-17769]']               missing: []
=== tablet 1011439 ===  rowsets: ['[0-17769]']               missing: []
=== tablet 1011441 ===  rowsets: ['[0-13221]','[13222-16745]','[16746-17769]']
                       missing: []
```

### 2.4 真实 Gap 推算

| 组             | FE Version(不可信) | **BE rowsets_max(可信)** | **真实 Gap**                     |
| -------------- | ------------------ | ------------------------ | -------------------------------- |
| A(`p20260730`) | 5024               | **5017**                 | **`[5018, 5024]`** (7 个版本)    |
| B(`p20260716`) | 17785              | **17769**                | **`[17770, 17785]`** (16 个版本) |

> 我第一次按"LastFailedVersion - 1"推断成 `[5025, 5025]` / `[17786, 17786]` 完全错了。`LastFailedVersion` 是那次失败 publish 的版本号,**不能**直接当 gap 的终点,只有 BE rowsets_max 才是真实底盘。

---

## 三、修复操作

### 3.1 关危险开关(防误伤)

```sql
ADMIN SET FRONTEND CONFIG ('recover_with_empty_tablet'='false');
```

> 即使默认是 false 也要显式关 — 人在改下面状态时容易手抖。

### 3.2 pad_rowset 填空洞

```bash
BE_IP="..."   # 你的 BE IP

# A 组 - 4 个 tablet 各 pad [5018, 5024]
for t in 2519599 2519601 2519603 2519605; do
  curl -X POST \
    "http://${BE_IP}:8040/api/pad_rowset?tablet_id=${t}&start_version=5018&end_version=5024"
done

# B 组 - 4 个 tablet 各 pad [17770, 17785]
for t in 1011435 1011437 1011439 1011441; do
  curl -X POST \
    "http://${BE_IP}:8040/api/pad_rowset?tablet_id=${t}&start_version=17770&end_version=17785"
done
```

期望每次返回 `{"status":"OK","msg":"OK"}`,8 次全 OK。

**pad_rowset 做的事:仅在版本链里建一个 0 行 rowset 填补该区间,不动任何已有 .dat / .idx 文件**。所以即使全是空数据插入,原数据完全保留。

### 3.3 清 lastFailedVersion(补完后必须清,否则副本仍不可查)

```bash
for t in 2519599 2519601 2519603 2519605 1011435 1011437 1011439 1011441; do
  echo "USE gct_ipaas_single; ADMIN SET REPLICA VERSION PROPERTIES('tablet_id'='${t}','backend_id'='10002','last_failed_version'='-1');" \
    | docker exec -i doris-fe mysql -uroot -P9030 -h127.0.0.1 --comments=false
done
```

### 3.4 等 BE 上报

```bash
sleep 90
```

---

## 四、验证

### 4.1 副本状态

```sql
ADMIN SHOW REPLICA STATUS FROM gct_ipaas_single.f_flow_log;
-- 所有 8 个都应 STATUS=OK
```

### 4.2 分区行数对比(基线看 SHOW PARTITIONS / 之前记得的数)

```sql
USE gct_ipaas_single;
SELECT COUNT(*) FROM f_flow_log PARTITION p20260730;   -- 2528
SELECT COUNT(*) FROM f_flow_log PARTITION p20260716;   -- 8900
SELECT COUNT(*) FROM f_flow_log;                       -- 777826
```

> 这两个数字 (2528 / 8900) 与测试环境修复后**完全一致**,证明路径可复现,数据零损失。

### 4.3 业务侧确认

```sql
-- 拿到的是修复完成后写入的新数据 = 业务恢复
SELECT * FROM f_flow_log ORDER BY process_time_start DESC LIMIT 1;
```

---

## 五、踩坑与教训

### 🔴 1. FE 的 Version 是"谎言"

- **`Version`**:FE 视角下"最大连续成功版本",FE 这边可能因为 publish 事务日志丢了而虚高
- **`LstFailedVersion`**:那次失败 publish 的版本号,**不是 gap 终点**
- **可信真相**:只相信 BE 的 `rowsets_max`(读磁盘中实际 rowset 端点)

### 🔴 2. `missing_rowsets: []` 不代表没洞

BE 报告的 `missing` 只列"已存在但中间缺一段"的 rowset;**对于从未写入的版本区间,BE 不报告**。所以 `missing: []` 必须配合 `rowsets` 端点一起来看。

### 🟡 3. 8 个 tablet 同 Version + 同 LastFailedVersion 的含义

> 4+4 一起,同一 BackendId → 大概率是 **同一次 publish 批量失败**(可能是事务日志丢失 / 磁盘满 / coordinator 中途挂掉)。本次没深查根因,但建议事后查:
>
> - `fe.warn.log` 搜索对应时间窗的 publish error
> - `be.INFO` 搜索 `tablet_id=2519599 / 1011435` 等的 ERROR / WARN

### 🟡 4. .dat 物理丢失的另一类损坏(本次没遇到,做知识备份)

测试环境(192.0.2.43)出现过 `failed to get file size` 的报错:

- `ADMIN SHOW REPLICA STATUS` 报 OK,但 `SELECT COUNT(*)` 报 failed to get file size
- 根因是 BE 磁盘上**真的丢了 1~N 个 segment .dat 文件**
- trash 里也找不到 → **不可逆**,只能 DROP PARTITION

预防性检查:操作前抽查 2~3 个 OK tablet 比对 `rowsets 数 vs 磁盘 .dat 文件数`,差额必须 = 0。

### 🟡 5. 动态分区表想 DROP 时的坑

- 动态分区表默认拒绝 DROP PARTITION(怕你打破规则)

- 必须先关 dynamic_partition:

  ```sql
  ALTER TABLE f_flow_log SET ("dynamic_partition.enable"="false");
  ALTER TABLE f_flow_log DROP PARTITION p<xxx>;  -- 此时可执行
  -- 处理完视情况 ALTER ... dynamic_partition.enable=true
  ```

### 🟢 6. 全程可视化检查清单

```
□ 步骤 1 - SHOW TABLET 确认 8 个 tablet 所属分区
□ 步骤 2 - BE /api/compaction/show 拿真实 rowsets,推算真实 gap
□ 步骤 3 - recover_with_empty_tablet=false(显式关)
□ 步骤 4 - 8 次 pad_rowset 全部 status=OK
□ 步骤 5 - 8 次 SET REPLICA VERSION ... last_failed_version=-1
□ 步骤 6 - sleep 90,等 BE 上报
□ 步骤 7 - 副本状态 OK,逐分区 COUNT(对齐基线),全表自洽
□ 步骤 8 - 应用侧 SELECT 一次最新数据,确认业务恢复
□ 可选 - 抽查 OK tablet 的 .dat 文件完整性(rowsets vs .dat 数)
```

---

## 六、关键命令速查卡(剪贴板备查)

```sql
-- 查副本状态
ADMIN SHOW REPLICA STATUS FROM gct_ipaas_single.f_flow_log;

-- 查 tablet 归属
SHOW TABLET 2519599\G

-- 清失败版本
ADMIN SET REPLICA VERSION PROPERTIES(
  'tablet_id'='2519599', 'backend_id'='10002',
  'last_failed_version'='-1'
);

-- 关危险开关
ADMIN SET FRONTEND CONFIG ('recover_with_empty_tablet'='false');
```

```bash
# BE 真实版本链
curl -s "http://${BE_IP}:8040/api/compaction/show?tablet_id=${TID}&schema_hash=${SH}" \
  | python3 -c "import json,sys; d=json.load(sys.stdin); print([r.split()[0] for r in d.get('rowsets',[])], d.get('missing_rowsets'))"

# 填空洞
curl -X POST \
  "http://${BE_IP}:8040/api/pad_rowset?tablet_id=${TID}&start_version=${S}&end_version=${E}"

# 等 BE 上报
sleep 90
```

---

## 七、参考与交叉记录

- 修复脚本:`~/.workbuddy/skills/doris-tablet-repair/scripts/doris_tablet_repair.py`
- 同日 gct_audit_log 修复笔记(测试环境已通过,生产已删除重建)
- 测试环境 192.0.2.43 上 f_flow_log 的 p20260909 段处理(DROP PARTITION,见 SKILL.md 案例)
- 关联:`~/.workbuddy/skills/doris-tablet-repair/SKILL.md` 涵盖版本空洞 + 物理 .dat 丢失两种损坏类型