# Python 开发规范

> **部署位置**: `~/.claude/rules/python-style.md`
> **作用范围**: 所有 Python 项目

---
paths:
  - "**/*.py"
  - "**/pyproject.toml"
  - "**/requirements*.txt"
---

## 工具链
- 格式化: Black(行长 88)
- 静态检查: Ruff
- 类型检查: Mypy
- 执行: `uv run <command>`
- 配置: 以项目 `pyproject.toml` 为准

## 类型注解与数据校验
- 所有函数必须有类型注解(参数/返回值)
- 优先 Python 3.10+ 内置: `list[str]` / `dict[str, int]` / `str | None`
- 避免 `Any`/`cast`/`# type: ignore`；必须使用时局部化并说明
- 数据校验默认 Pydantic v2

```python
from pydantic import BaseModel, ConfigDict

class UserOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    email: str
```

## Docstring 与注释
- 公共模块/类/函数必须有 docstring(Google 风格)
- 复杂逻辑允许少量注释，避免"解释代码"的废话注释
- 不保留注释掉的旧实现(用 Git)

```python
def enroll_subject(trial_id: int, subject_id: int) -> None:
    """Enroll a subject into a trial.

    Args:
        trial_id: Trial identifier.
        subject_id: Subject identifier.

    Raises:
        ValueError: If trial not recruitable.
    """
```

## 命名与结构
- 命名: `snake_case`(函数/变量) / `PascalCase`(类) / `UPPER_SNAKE_CASE`(常量)
- 导入顺序: 标准库 → 第三方 → 本地
- 文件规模: 新增/新增量较大的文件 ≤ 400 行；超过按职责拆分
- 模块化: 高内聚低耦合；优先复用，避免复制粘贴

## 错误处理与日志
- 捕获具体异常并补充上下文
- 禁止吞异常；禁止裸 `except Exception`
- 日志包含关键字段(user_id/request_id/trial_id 等)

## 测试
- 工具: `pytest`
- 位置: 根目录 `tests/`(按模块/分层组织)
- 可独立运行；外部依赖用 fixture/mock/container

## 数据库与性能
- 简单查询用 ORM；复杂查询可用 Raw SQL(带注释)
- 避免 N+1: 用 `select_related`/`prefetch_related`
- 优化: 先测量后优化；关键路径需有基准/压测数据

## API 与依赖(常用约定)
- RESTful: `POST /resources` / `GET /resources/{id}`
- 依赖管理: 新项目优先 `uv` + `pyproject.toml` + `uv.lock`

## 复用与避免重复
- 写代码前: 搜索项目内是否已有实现 + 搜索成熟库
- 扩展现有实现: 优先"最小改动 + 可测试"
