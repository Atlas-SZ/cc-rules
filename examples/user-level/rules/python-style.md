# Python 开发规范

> **部署位置**: `~/.claude/rules/python-style.md`
> **作用范围**: 所有 Python 项目
> **强制级别**: 硬性要求(除非项目规则另有说明)

---
paths:
  - "**/*.py"
  - "**/pyproject.toml"
  - "**/requirements*.txt"
  - "**/.pre-commit-config.yaml"
---

## 工具链

- 格式化: Black(行长 88)
- 静态检查: Ruff
- 类型检查: Mypy(尽量严格)
- 命令统一用 uv 执行: `uv run black .`、`uv run ruff check .`、`uv run mypy .`
- 配置以项目现有 `pyproject.toml` 为准；无配置时按以上最小默认值执行,不要把整段工具配置重复粘贴进规则

## 类型注解与数据校验

- 所有函数/方法必须有类型注解(入参/返回值)
- 优先 Python 3.10+ 内置类型: `list[str]`、`dict[str, int]`、`str | None`
- 避免大范围 `Any`/`cast`/`# type: ignore`；必须使用时仅限局部并说明原因
- 数据校验默认用 Pydantic(v2)；从 ORM 转换时使用 `ConfigDict(from_attributes=True)`

```python
from pydantic import BaseModel, ConfigDict


class UserOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    email: str
```

## Docstring 与注释

- 公共模块/类/函数必须有 docstring(Google 风格)
- 复杂逻辑允许少量注释,但不要写“解释代码在做什么”的废话注释
- 不要保留被注释掉的旧实现(需要回溯用 Git)

```python
def enroll_subject(trial_id: int, subject_id: int) -> None:
    """Enroll a subject into a trial.

    Args:
        trial_id: Trial identifier.
        subject_id: Subject identifier.

    Raises:
        ValueError: If the trial is not recruitable.
    """
    ...
```

## 命名与结构

- 命名: `snake_case`(函数/变量), `PascalCase`(类), `UPPER_SNAKE_CASE`(常量)
- 命名清晰但不冗长；避免重复语义；只用约定俗成的缩写(`id`/`url`/`http` 等)
- 导入顺序: 标准库 → 第三方 → 本地；不要为了省事混在一起
- 文件规模软阈值: 新增/新增量较大的文件尽量控制在 ~400 行以内；超过优先按职责拆分
- 模块化原则: 高内聚低耦合；优先复用已有模块,避免复制粘贴

## 错误处理与日志

- 捕获具体异常并补充上下文；禁止吞异常；禁止裸 `except Exception`
- 日志要能用于排查: 关键字段(如 `user_id`/`request_id`/`trial_id`)必须可检索
- 结构化日志是否启用以项目约定为准；不要在用户级规则里强推某个日志框架

## 测试

- 测试优先使用 `pytest`
- 测试默认放在根目录 `tests/` 下,并按模块或分层组织；如项目已采用其他结构,以项目约定为准(不要混用两套结构)
- 测试必须可独立运行；需要外部依赖时用 fixture/mock/container

## 数据库与性能

- 简单查询优先 ORM；复杂查询可用 Raw SQL,但必须带注释说明意图
- 避免 N+1 查询,优先使用 `select_related`/`prefetch_related` 等手段
- 性能优化遵循“先测量后优化”；有明确性能目标时,关键路径必须有基准/压测数据

## API 与依赖管理(常用约定)

- RESTful 命名优先: `POST /resources`、`GET /resources/{id}`，避免动词式路径
- 依赖管理工具链以项目为准；新项目优先使用 `uv` + `pyproject.toml` + `uv.lock`

## 复用与避免重复

- 写代码前先做两件事:
  1. 搜索项目内是否已有实现(避免重复功能)
  2. 搜索成熟开源库是否可直接复用(避免造轮子)
- 如需扩展现有实现,优先选择“最小改动 + 可测试”的方式,避免引入新抽象

> 任务级防御规则(如“先搜索再改”“避免过度工程化”“删除要彻底”)详见 `~/.claude/rules/claude-code-defensive.md`
