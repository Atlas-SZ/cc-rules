# 问题排查工作流

> **类型**: Skill (可执行流程)
> **适用场景**: 遇到 Bug 或性能问题时
> **预期产出**: 问题根因分析和解决方案

## 用途

系统化地排查和解决生产或开发环境中的问题,包括功能错误、性能问题、异常崩溃等。

> **文档约束**: 默认只在对话中输出结论与步骤；只有当你明确要求“保存为文件/写入 docs/…”时才创建或修改文档文件。

## 步骤

### 第一步: 信息收集

使用标准化模板记录问题:

```markdown
## 问题报告

### 问题描述
[一句话描述问题现象]

### 复现步骤
1. 访问 /api/v1/trials
2. 点击"创建试验"按钮
3. 提交表单

### 预期结果
成功创建试验并跳转到详情页

### 实际结果
返回 500 错误: "Internal Server Error"

### 环境信息
- 环境: 开发环境 / 测试环境 / 生产环境
- 浏览器: Chrome 120
- 时间: 2025-01-15 14:30 (UTC+8)
- 用户: admin@example.com
- 请求 ID: req-abc123 (如有)

### 日志片段
[粘贴相关错误日志]

### 复现频率
- [ ] 每次必现
- [ ] 偶尔出现(约 ___ %)
- [ ] 仅在特定条件下
```

### 第二步: 查看日志

#### 应用日志

```bash
# 实时查看错误日志
tail -f logs/app.log | grep ERROR

# 使用 jq 解析 JSON 日志
tail -f logs/app.log | jq 'select(.level == "ERROR")'

# 按时间范围查询
cat logs/app.log | jq 'select(.timestamp > "2025-01-15T14:00:00")'

# 查找特定用户的操作
cat logs/app.log | jq 'select(.user_id == 123)'

# 查找特定请求 ID 的完整链路
cat logs/app.log | jq 'select(.request_id == "req-abc123")'
```

#### 系统日志

```bash
# Docker 容器日志
docker logs -f container_name --tail 100

# 系统服务日志
sudo journalctl -u service_name -f
```

### 第三步: 数据库排查

#### 检查慢查询

```sql
-- PostgreSQL 慢查询分析
SELECT
    query,
    calls,
    total_time,
    mean_time,
    max_time
FROM pg_stat_statements
WHERE mean_time > 100  -- 平均耗时 > 100ms
ORDER BY mean_time DESC
LIMIT 20;
```

#### 检查表大小和索引

```sql
-- 查看表大小
SELECT
    schemaname,
    tablename,
    pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) AS size
FROM pg_tables
WHERE schemaname = 'public'
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;

-- 检查未使用的索引
SELECT
    schemaname,
    tablename,
    indexname,
    idx_scan,
    idx_tup_read
FROM pg_stat_user_indexes
WHERE idx_scan = 0  -- 未使用的索引
ORDER BY pg_relation_size(indexrelid) DESC;
```

### 第四步: 使用调试器

#### Python ipdb

```python
import ipdb

def enroll_subject(trial_id: int, subject_data: dict):
    trial = get_trial(trial_id)

    # 设置断点
    ipdb.set_trace()

    # 在断点处可以:
    # - 检查变量: p trial, p subject_data
    # - 单步执行: n (next), s (step into)
    # - 继续执行: c (continue)
    # - 查看堆栈: w (where)

    subject = Subject(**subject_data)
    subject.save()
```

#### 远程调试

```python
# 使用 debugpy 进行远程调试
import debugpy

debugpy.listen(("0.0.0.0", 5678))
print("等待调试器连接...")
debugpy.wait_for_client()
```

### 第五步: 性能分析

#### Python cProfile

```python
import cProfile
import pstats

profiler = cProfile.Profile()
profiler.enable()

# 执行要分析的代码
result = process_large_dataset()

profiler.disable()
stats = pstats.Stats(profiler)
stats.sort_stats('cumulative')
stats.print_stats(20)  # 最耗时的 20 个函数
```

#### 数据库查询分析

```python
# Django
from django.db import connection

with override_settings(DEBUG=True):
    trials = Trial.objects.select_related('site').all()
    print(f"查询次数: {len(connection.queries)}")
    for query in connection.queries:
        print(f"SQL: {query['sql']}")
        print(f"Time: {query['time']}s")
```

#### SQL EXPLAIN

```sql
-- 分析查询计划
EXPLAIN ANALYZE
SELECT t.*, s.name
FROM trials t
JOIN sites s ON t.site_id = s.id
WHERE t.status = 'active';
```

### 第六步: 记录解决方案

完成排查后,记录问题和解决方案:

```markdown
# 问题解决记录

## 问题: 试验列表查询慢(>3s)

### 根本原因
N+1 查询问题: 在循环中逐条查询关联的 site 信息

### 解决方案
使用 `select_related` 预加载关联数据

\`\`\`python
# Before (慢)
trials = Trial.objects.all()
for trial in trials:
    print(trial.site.name)  # 每次循环查询一次

# After (快)
trials = Trial.objects.select_related('site').all()
for trial in trials:
    print(trial.site.name)  # 一次查询完成
\`\`\`

### 验证结果
- 查询时间: 3.2s → 0.15s
- SQL 查询次数: 101 次 → 1 次

### 后续行动
- [ ] 在 Code Review 清单中添加检查 N+1 问题
- [ ] 配置数据库查询监控告警(>100 次查询)
- [ ] 更新团队知识库

### 保存位置
如需落盘,建议保存到: `docs/troubleshooting/n-plus-one-query-fix.md`
```

## 常见问题类型

### 1. 功能性 Bug
- **症状**: 功能不符合预期
- **排查**: 检查业务逻辑、数据验证
- **工具**: 单元测试、调试器

### 2. 性能问题
- **症状**: 响应慢、超时
- **排查**: 慢查询、N+1 问题、算法复杂度
- **工具**: cProfile、SQL EXPLAIN、日志分析

### 3. 间歇性故障
- **症状**: 有时正常有时失败
- **排查**: 并发问题、资源竞争、外部依赖
- **工具**: 日志聚合、分布式追踪

### 4. 内存泄漏
- **症状**: 内存持续增长
- **排查**: 对象未释放、循环引用
- **工具**: memory_profiler、objgraph

## 注意事项

- **不要假设**: 用数据和日志说话,不要凭直觉
- **隔离变量**: 一次只改一个因素
- **保留现场**: 修复前先保存日志和数据快照
- **文档化**: 每个重要问题都要记录解决过程

## 下一步

问题修复后:
1. 编写回归测试防止再次出现
2. 更新文档和知识库
3. 如有必要,进行团队分享
