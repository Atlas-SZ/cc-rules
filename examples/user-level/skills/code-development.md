# 代码开发工作流

> **类型**: Skill (可执行流程)
> **适用场景**: 开始编码实现功能时
> **预期产出**: 高质量、可测试的代码

## 用途

指导日常的编码工作,从创建分支到提交代码,确保代码质量和团队协作规范。

## Git 分支策略

### 分支类型

```bash
# 主分支
main          # 生产环境代码,永远保持稳定
develop       # 开发环境代码,集成分支

# 功能分支命名规范
feature/<project>-<issue>-<desc>    # 新功能
bugfix/<project>-<issue>-<desc>     # Bug 修复
hotfix/<desc>                       # 紧急修复

# 示例
feature/SMO-123-subject-enrollment
bugfix/EDC-456-fix-date-validation
hotfix/critical-security-patch
```

### 分支操作流程

```bash
# 1. 从最新的 develop 创建功能分支
git checkout develop
git pull origin develop
git checkout -b feature/SMO-123-subject-enrollment

# 2. 开发过程中定期提交(遵循 Conventional Commits)
git add .
git commit -m "feat(enrollment): add subject creation API"
git commit -m "test(enrollment): add unit tests for subject service"

# 3. 完成开发后,推送并创建 Pull Request
git push -u origin feature/SMO-123-subject-enrollment
# 在 GitHub/GitLab 创建 PR,指向 develop 分支

# 4. Code Review 通过后,合并到 develop
# (通过 PR 界面操作,不要手动合并)

# 5. 删除已合并的分支
git branch -d feature/SMO-123-subject-enrollment
git push origin --delete feature/SMO-123-subject-enrollment
```

## Commit Message 规范

遵循 [Conventional Commits](https://www.conventionalcommits.org/):

**原则**:
- 一次提交只做一件事(原子性),不要混杂多个不相关改动
- 提交信息保持简洁,默认只写一行 subject(不写长篇总结)

```bash
<type>(<scope>): <subject>

# Type (必选):
feat:     新功能
fix:      Bug 修复
docs:     文档更新
style:    代码格式(不影响功能)
refactor: 重构
test:     测试
chore:    构建/工具链

# Scope (可选): 影响的模块
# Subject (必选): 简短描述(<50字符)

# 示例
feat(smo): add site qualification verification
fix(edc): correct subject enrollment date validation
docs(api): update authentication endpoint documentation
test(trial): add integration tests for trial creation
```

## TDD 开发流程

严格遵循 **Red → Green → Refactor** 循环:

### 第一步: Red (写失败的测试)

```python
# tests/test_trial_service.py

def test_create_trial_should_return_trial_with_id():
    """测试创建试验应返回包含 ID 的试验对象."""
    # Arrange
    trial_data = TrialCreate(
        name="新药 III 期试验",
        sponsor="ABC 制药"
    )

    # Act
    result = trial_service.create_trial(trial_data)

    # Assert
    assert result.id is not None
    assert result.name == "新药 III 期试验"
    assert result.status == "draft"

# 运行测试(预期失败)
# $ uv run pytest tests/test_trial_service.py -v
# FAILED - NameError: name 'trial_service' is not defined
```

### 第二步: Green (最小实现)

```python
# app/services/trial_service.py

class TrialService:
    def create_trial(self, trial_data: TrialCreate) -> Trial:
        trial = Trial(
            name=trial_data.name,
            sponsor=trial_data.sponsor,
            status="draft"
        )
        self.db.add(trial)
        self.db.commit()
        self.db.refresh(trial)
        return trial

# 运行测试(预期通过)
# $ uv run pytest tests/test_trial_service.py -v
# PASSED ✅
```

### 第三步: Refactor (重构优化)

```python
# 在测试保护下,优化代码:
# - 添加日志
# - 提取常量
# - 优化结构
# - 添加文档字符串

# 每次修改后都运行测试,确保功能不变
```

## 代码提交前自查清单

**在提交 PR 之前,必须完成以下检查**:

```markdown
### 代码质量
- [ ] 所有单元测试通过 (`uv run pytest -v`)
- [ ] 代码通过 Black 格式化 (`uv run black .`)
- [ ] 代码通过 Ruff 检查 (`uv run ruff check .`)
- [ ] 代码通过 Mypy 类型检查 (`uv run mypy app/`)
- [ ] 无遗留的 TODO 或 FIXME 注释
- [ ] 无调试断点/临时代码(print/ipdb/pdb/breakpoint/console.log)
- [ ] 无中间产物或临时文件被提交(如 `*.log`/`*.tmp`/`.pytest_cache` 等)

### 安全性
- [ ] 无硬编码密码或 API Key
- [ ] 用户输入已验证和清理
- [ ] SQL 查询使用参数化(防注入)
- [ ] 敏感数据已加密或脱敏

### 性能
- [ ] 无 N+1 查询问题
- [ ] 大批量操作使用批处理
- [ ] 耗时操作添加了日志
- [ ] 若有明确性能目标,关键路径有基准/压测数据(先测量后优化)

### 文档
- [ ] 所有公共函数有 docstring
- [ ] 若影响使用方式/API/配置,已更新现有 README/docs(不新建中间说明文档)
- [ ] 复杂逻辑有注释说明
- [ ] 测试放在 `tests/` 目录(或遵循项目既有测试结构,不要混用)
```

## 常见场景

### 场景1: 需要修改别人的代码

```bash
# 1. 先搜索现有实现
rg "send_email" app/

# 2. 阅读相关代码和测试
cat app/services/email_service.py
cat tests/test_email_service.py

# 3. 如果要修改函数签名,检查所有调用点
rg "email_service\\.send" app/

# 4. 修改代码并更新所有受影响的调用点

# 5. 运行完整测试套件,不只是相关测试
uv run pytest
```

### 场景2: 发现测试失败

```bash
# ❌ 错误做法: 修改测试让它通过
# ✅ 正确做法:
# 1. 分析失败原因
# 2. 修复实现代码
# 3. 如果测试本身有问题,先说明原因再修改
```

### 场景3: 遇到复杂重构

```bash
# 1. 先确保现有测试全部通过
uv run pytest -v

# 2. 小步重构,每步都保持测试通过
# 3. 频繁提交,方便回滚

git commit -m "refactor: extract validation logic"
uv run pytest -v
git commit -m "refactor: rename misleading variable"
uv run pytest -v
```

## 注意事项

- **永远不要直接在 main 分支工作**
- **每个 PR 只做一件事**,不要混合多个无关功能
- **PR 大小控制在 < 400 行**,超过考虑拆分
- **及时同步 develop 分支**,避免大量冲突
- **删除/重命名要彻底**: 清理调用点/配置/测试,并确保全量测试通过

## 下一步

代码开发完成后:
1. 提交 Pull Request
2. 等待 Code Review
3. 根据反馈修改
4. 合并后进入 **问题排查工作流** (如有 bug) 或开始下一个功能
