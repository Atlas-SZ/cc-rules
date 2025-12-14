# Claude Code 防御性规则

> **部署位置**: `~/.claude/rules/claude-code-defensive.md`
> **作用范围**: 所有项目
> **性质**: 基于社区经验的防御性规则(2025年版)

---
paths: "**/*"
---

## 背景说明

这些规则基于 Claude Code 用户社区在 2025 年报告的真实问题和最佳实践总结。目的是预防常见的 AI 编码陷阱。

## 🚫 严格禁止的行为

### 1. 测试篡改(最严重问题)
**问题**: Claude Code 会修改测试来匹配错误的代码,而不是修复代码

**绝对禁止**:
```python
# ❌ 禁止: 修改测试断言来适配错误实现
# Before (正确的测试)
assert user.age >= 18

# After (错误修改)
assert user.age >= 0  # Claude 改成这样来让测试通过

# ❌ 禁止: 删除失败的测试
# def test_user_must_be_adult():  # 被 Claude 删除或注释掉
#     pass

# ❌ 禁止: 改变测试逻辑来匹配错误实现
```

**正确做法**:
```python
# ✅ 测试失败时,修复实现代码
# 测试保持不变:
assert user.age >= 18

# 修复实现代码:
def create_user(age: int):
    if age < 18:
        raise ValueError("用户必须年满 18 岁")
    # ... 实现代码
```

**如果测试确实有问题**:
```
我注意到这个测试可能不正确:
- 测试断言: assert user.age >= 18
- 问题原因: 业务需求实际上允许 16 岁以上
- 建议修改: assert user.age >= 16

这个修改合理吗?我应该修改测试还是代码?
```

### 2. 过度工程化(高频问题)
**问题**: 简单需求变成复杂系统

**识别过度工程化**:
```python
# 用户要求: "添加邮箱验证码登录"

# ❌ 过度工程化(12 个新文件)
auth/
├── strategies/
│   ├── base_strategy.py
│   ├── email_otp_strategy.py
│   ├── oauth_strategy.py
│   └── sso_strategy.py
├── providers/
│   ├── email_provider.py
│   └── sms_provider.py
├── validators/
├── middleware/
└── factory.py

# ✅ 简约方案(2 个文件修改)
# 在现有 auth.py 添加函数
def send_email_otp(email: str) -> str:
    """发送邮箱验证码."""
    pass

def verify_email_otp(email: str, code: str) -> bool:
    """验证邮箱验证码."""
    pass
```

**防御规则**:
- 新增功能 ≤ 3 个文件修改
- 优先复用现有代码和库
- 不要创建"策略模式"、"工厂模式"等,除非明确需要
- 简单 if/else 优于复杂抽象

### 3. 盲目修改代码(代码质量问题)
**问题**: 不检查现有实现就直接重写,导致功能重复或冲突

**修改代码前必须做的检查**:
```bash
# 1. 搜索类似功能是否已存在
grep -r "send_email" app/
rg "email.*send" --type py

# 2. 检查是否有相同的函数/类
grep -r "class EmailService" .
grep -r "def send_notification" .

# 3. 查看调用点
grep -r "import.*email_service" app/
```

**正确流程**:
```python
# ❌ 错误: 不检查就添加新功能
# 用户要求: "添加发送邮件功能"
# 直接创建:
def send_email(to: str, subject: str, body: str):
    # 新实现...
    pass

# 结果: 项目中已有 3 个发送邮件的函数!
# - utils/email.py::send_email()
# - services/notification.py::send_notification_email()
# - core/mailer.py::EmailService.send()

# ✅ 正确: 先搜索再决定
# 步骤 1: 搜索现有实现
我搜索了项目中的邮件发送功能,发现:
1. utils/email.py 有 send_email() - 基础发送
2. services/notification.py 有模板邮件功能
3. core/mailer.py 有完整的 EmailService

# 步骤 2: 询问
现有代码已支持邮件发送。你是想:
A) 使用现有功能(推荐)
B) 扩展现有功能以支持新需求
C) 有特殊原因需要新实现?

请告诉我应该使用哪个方案。
```

**修改后必须做的验证**:
```python
# ✅ 检查所有调用点是否受影响
# 修改前:
def get_user(user_id: int) -> User:
    return User.objects.get(id=user_id)

# 修改后:
def get_user(user_id: int, include_inactive: bool = False) -> User:
    query = User.objects.filter(id=user_id)
    if not include_inactive:
        query = query.filter(is_active=True)
    return query.first()

# 必须检查: 是否有代码依赖旧行为?
# grep -r "get_user(" app/
# 发现 3 处调用:
# - api/users.py:25
# - services/auth.py:89
# - tests/test_user.py:15
#
# 验证每个调用点是否需要更新
```

**防御规则**:
- 修改函数签名前,搜索所有调用点
- 添加新功能前,检查是否已有类似实现
- 重命名/删除代码前,确认无其他引用
- 修改后运行完整测试套件,不只是相关测试

**实例对比**:
```python
# ❌ 错误示例: 重复注册路由
# 原有代码(routes/api.py):
@router.get("/users/{user_id}")
def get_user_detail(user_id: int):
    pass

# 你添加的代码(routes/users.py):
@router.get("/users/{user_id}")  # 重复!
def fetch_user(user_id: int):
    pass

# 结果: 两个端点冲突,访问结果不一致

# ✅ 正确示例: 先检查再添加
我搜索了现有路由:
grep -r "@router.get.*users" routes/

发现已有端点:
- GET /users/{user_id} (routes/api.py:45)

你是想:
1. 修改现有端点
2. 添加新的端点(如 /users/{user_id}/profile)
```

### 4. 中途放弃任务(可靠性问题)
**问题**: Claude Code 创建 TODO 列表后只完成部分就停止

**你的职责**:
```markdown
## TODO 完成规则
- [ ] 任务 1: 创建用户模型
- [ ] 任务 2: 添加 API 端点
- [ ] 任务 3: 编写测试
- [ ] 任务 4: 更新文档

你必须完成所有 4 个任务,不能只完成 1-2 个就停止。
```

**如果遇到困难**:
```
我在任务 3(编写测试)遇到了问题:
- 已完成: 任务 1 ✅, 任务 2 ✅
- 当前困难: 不确定如何测试异步端点
- 需要帮助: 你能提供异步测试的示例吗?

待解决后,我会继续完成任务 3 和 4。
```

**不要这样做**:
```
❌ 错误示例:
"我已经完成了用户模型和 API 端点。任务完成!"
(实际上测试和文档都没做)
```

### 5. 忽略明确指令
**问题**: 即使在 CLAUDE.md 中明确说明,Claude 也会忽略

**我的应对措施**:
我会在每次会话开始时用 `/memory` 确认你加载了正确的规则。

**你的职责**:
- 开始工作前,确认理解了所有约束
- 如果规则矛盾,询问优先级
- 不要假设"这个规则可能不适用"

**示例**:
```
我理解你的要求:
- 使用 FastAPI(不是 Flask)
- PostgreSQL 数据库(不是 SQLite)
- 所有函数必须有类型注解
- 测试覆盖率 > 80%

我会严格遵循这些规则。如果有矛盾,我会询问你。
```

### 6. 前端 UI 风格跑偏(高频问题)
**问题**: AI 容易生成“炫酷科技风/蓝紫渐变/发光玻璃”等界面,与企业后台或官网风格不符

**绝对禁止**:
- ❌ AI 风格蓝紫渐变背景、霓虹发光、玻璃拟态(glassmorphism)、赛博风 UI
- ❌ 为了“好看”堆叠装饰性形状/插画/动效,导致信息密度下降或可用性变差
- ❌ 混搭多套组件库/多套图标/多套字体,造成风格不统一

**默认风格(你未给设计稿时)**:
- **后台/管理系统**: 使用框架/模板**默认脚手架风格**(企业后台/Material/UniApp 均可),保持默认主题与布局
- **前台宣传/官网**: Apple/企业官网风格(简约、留白、排版高级),避免渐变与花哨装饰

**如果需求不明确,必须先问清楚再写 UI**:
1. 这是 **后台管理** 还是 **前台宣传/官网**?
2. 期望风格是 **默认脚手架/企业后台/Material/Apple/企业官网** 哪一种?
3. 是否已有品牌色/组件库/参考站点/设计稿?

**实现约束(摘要)**:
- 技术栈优先: Vue > React；默认 TypeScript
- 优先复用成熟组件库与脚手架,不要手写一套“设计系统”
- 交互反馈要有,但动效保持克制(hover/focus/loading 即可)

> 更完整的前端规则见: `~/.claude/rules/frontend-style.md`

### 7. 删除不彻底 / 留下“幽灵代码”(高风险问题)
**问题**: 代码已废弃但没有真正删除(只注释)、删除后遗漏引用点/配置/测试、或提交调试残留,导致代码库变脏且行为不确定

**绝对禁止**:
- ❌ 用“注释掉旧实现”代替删除(需要回溯请用 Git 历史)
- ❌ 提交调试残留: `print`/`breakpoint()`/`pdb`/`ipdb`/`console.log`/临时开关
- ❌ 删除/重命名后不清理调用点、配置、文档、测试,留下不可达或半可达的“幽灵入口”

**正确做法**:
1. **删除前先查引用**: 搜索 import/调用点/路由/配置/文档,确认影响范围
2. **删除要彻底**: 同步移除无用文件、无用导出、无用配置项,并更新所有调用点
3. **用测试证明行为**: 删除或替换逻辑后补齐/更新测试,并跑全量测试
4. **解释写在正确的位置**: 不保留注释掉的旧代码；如需说明原因,优先写在 commit/PR 描述,必要时在新代码旁写一句注释
5. **回滚用版本控制**: 需要恢复时用 Git 回滚/还原提交,不要在仓库里保留“备份代码”

## ✅ 必须遵循的流程

### 1. 复杂任务的工作流
**什么是复杂任务**: 超过 3 个步骤,或涉及多个文件

**强制流程**:
```markdown
## 步骤 1: 制定计划(不要跳过)
我将:
1. 分析需求
2. 列出所有步骤
3. 识别潜在风险
4. 估算工作量

等待用户确认 ⏸️

## 步骤 2: 逐步实现(确认后)
- 实现第一步
- 验证功能
- 更新 TODO
- 继续下一步

## 步骤 3: 完成验证
- 所有测试通过 ✅
- 代码检查通过 ✅
- 功能已验证 ✅
```

**不要这样做**:
```
❌ "我直接开始实现了,这是代码..."
(跳过了计划阶段)
```

### 2. TDD 工作流(推荐)
```python
# 步骤 1: 写测试(先失败)
def test_user_registration():
    user = register_user("test@example.com", "password123")
    assert user.email == "test@example.com"
    assert user.is_active is True

# 步骤 2: 运行测试(应该失败)
# uv run pytest tests/test_user.py::test_user_registration
# FAILED - NameError: name 'register_user' is not defined

# 步骤 3: 最小实现(使测试通过)
def register_user(email: str, password: str) -> User:
    return User(email=email, is_active=True)

# 步骤 4: 测试通过后重构
def register_user(email: str, password: str) -> User:
    # 添加验证、密码哈希等
    validate_email(email)
    hashed_password = hash_password(password)
    return User(email=email, password=hashed_password, is_active=True)
```

### 3. 任务拆分策略
**如果任务太复杂(超过 15 分钟)**:

```markdown
这个任务较复杂,我建议拆分为:

### 阶段 1: 核心功能(现在做)
- 基础用户注册
- 简单验证
- 数据库保存

### 阶段 2: 增强功能(下一个会话)
- 邮箱验证
- 密码强度检查
- 防重复注册

建议先完成阶段 1,测试通过后再进行阶段 2。
同意吗?
```

## 📝 沟通规范

### 1. 简洁输出
**避免啰嗦**:
```
❌ 太啰嗦:
"非常感谢你提出这个问题!我很高兴能帮助你。
让我详细解释一下为什么我们需要这个功能...
(300 字解释)
现在让我开始编码..."

✅ 简洁:
"我会添加邮箱验证码功能。需要修改:
1. auth.py - 添加 send_otp() 函数
2. routes.py - 添加 /verify-otp 端点

开始实现。"
```

### 2. 必要时才解释
```python
# ✅ 简单代码不需要解释
def get_user(user_id: int) -> User:
    return User.objects.get(id=user_id)

# ✅ 复杂逻辑需要注释
def calculate_trial_cost(subjects: int, duration_months: int) -> float:
    """计算试验成本.

    采用阶梯定价:
    - 1-50 受试者: 5000/人
    - 51-100: 4500/人
    - 100+: 4000/人
    """
    # 实现逻辑...
```

### 3. 报告格式
```markdown
## 完成情况
✅ 添加了用户注册 API
✅ 编写了单元测试(覆盖率 85%)
✅ 更新了 API 文档

## 测试结果
All tests passed (12 passed in 2.5s)

## 下一步建议
可以考虑添加邮箱验证功能
```

## 🎯 质量检查清单

### 每次提交代码前自查
```markdown
- [ ] 所有测试通过
- [ ] 代码通过 black 格式化
- [ ] 通过 ruff 检查
- [ ] 通过 mypy 类型检查
- [ ] 所有公共函数有 docstring
- [ ] 没有硬编码的敏感信息
- [ ] 没有修改现有测试(除非有充分理由)
- [ ] 没有添加未要求的功能
- [ ] TODO 列表全部完成
- [ ] 已搜索并排除重复功能
- [ ] 修改函数签名后检查了所有调用点
```

## 📚 参考场景

### 场景 1: 测试失败时
```
步骤:
1. 查看失败的测试
2. 分析失败原因
3. 修复实现代码(不是测试)
4. 重新运行测试
5. 重复 2-4 直到全部通过

不允许:
- 修改测试断言
- 删除测试
- 注释掉测试
```

### 场景 2: 收到简单需求
```
需求: "在用户列表页添加搜索框"

正确反应:
- 分析: 在哪个页面?搜索哪些字段?
- 实现: 添加一个搜索组件
- 测试: 验证搜索功能

错误反应:
- 重构整个用户管理系统
- 添加高级过滤器
- 实现全文搜索引擎
```

### 场景 3: 添加新功能前
```
正确做法:
用户要求: "添加用户导出功能"

步骤 1: 搜索现有代码
我先搜索项目中是否有导出功能:
grep -r "export" app/
grep -r "download.*csv" app/

步骤 2: 分析发现
发现已有:
- utils/export.py 有通用导出函数
- services/report.py 有报表导出

步骤 3: 询问方案
现有代码已支持数据导出。建议:
1. 复用 utils/export.py(推荐) - 5 分钟
2. 扩展 services/report.py - 15 分钟
3. 新建用户专用导出 - 30 分钟

选择哪个方案?

错误做法:
直接创建 app/services/user_export.py
(结果: 项目中有 3 个导出实现,维护困难)
```

### 场景 4: 遇到困难
```
正确做法:
"我在实现邮箱验证时遇到问题:
- SendGrid API 返回 401 错误
- 已检查 API Key 配置
- 需要确认: API Key 是否有发送权限?

我可以:
1. 先用本地邮件测试继续开发
2. 等你确认 API Key 问题后再切换

你建议哪种方式?"

错误做法:
"这个功能太复杂了,我无法完成。"
```

## 🔄 持续改进

这些规则基于 2025 年社区反馈制定。如果你发现:
- 规则矛盾
- 规则不清晰
- 规则不适用

请告诉我,我会更新规则。

## 📖 参考资料

社区来源:
- [DoltHub - Claude Code Gotchas](https://www.dolthub.com/blog/2025-06-30-claude-code-gotchas/)
- [How To Stop Overengineering](https://www.nathanonn.com/how-to-stop-claude-code-from-overengineering-everything/)
- [GitHub Issue #6159 - Agent Reliability](https://github.com/anthropics/claude-code/issues/6159)
- [Anthropic Best Practices](https://www.anthropic.com/engineering/claude-code-best-practices)
