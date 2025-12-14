# Python 代码风格规范

> **部署位置**: `~/.claude/rules/python-style.md`
> **作用范围**: 所有 Python 项目
> **强制级别**: 硬性要求(除非项目规则另有说明)

---
paths: "**/*.py"
---

## 代码格式化工具链

### 必须使用的工具
```bash
# pyproject.toml 配置
[tool.black]
line-length = 88
target-version = ['py311']
include = '\.pyi?$'

[tool.ruff]
line-length = 88
select = ["E", "F", "I", "N", "W", "UP", "B", "C4", "SIM"]
ignore = ["E501"]  # 行长由 black 处理

[tool.mypy]
python_version = "3.11"
strict = true
warn_return_any = true
warn_unused_configs = true
disallow_untyped_defs = true
```

### Pre-commit 钩子
```yaml
# .pre-commit-config.yaml
repos:
  - repo: https://github.com/psf/black
    rev: 24.4.2
    hooks:
      - id: black

  - repo: https://github.com/astral-sh/ruff-pre-commit
    rev: v0.5.0
    hooks:
      - id: ruff
        args: [--fix]

  - repo: https://github.com/pre-commit/mirrors-mypy
    rev: v1.10.0
    hooks:
      - id: mypy
        additional_dependencies: [types-all]
```

## 类型注解最佳实践

### 基础类型注解
```python
from typing import List, Dict, Set, Tuple, Optional, Union, Any
from collections.abc import Sequence, Mapping

# ✅ Python 3.10+ 推荐使用内置类型
def process_data(
    items: list[str],                    # 而非 List[str]
    mapping: dict[str, int],             # 而非 Dict[str, int]
    optional_value: str | None = None,   # 而非 Optional[str]
) -> tuple[bool, str]:                   # 而非 Tuple[bool, str]
    pass

# ✅ 复杂类型组合
from typing import TypedDict, Literal

TrialStatus = Literal["draft", "recruiting", "ongoing", "completed"]

class TrialDict(TypedDict):
    id: int
    name: str
    status: TrialStatus
    subject_count: int

def get_trial_info(trial_id: int) -> TrialDict:
    pass
```

### Pydantic 模型类型注解
```python
from datetime import datetime
from pydantic import BaseModel, ConfigDict, Field, field_validator

class SubjectSchema(BaseModel):
    """受试者数据模型."""

    model_config = ConfigDict(from_attributes=True)  # 允许从 ORM 对象创建

    id: int = Field(..., description="受试者 ID")
    name: str = Field(..., min_length=1, max_length=100)
    age: int = Field(..., ge=18, le=100, description="年龄(18-100)")
    enrollment_date: datetime
    trial_id: int

    @field_validator("enrollment_date")
    @classmethod
    def validate_enrollment_date(cls, value: datetime) -> datetime:
        if value > datetime.now():
            raise ValueError("入组日期不能是未来时间")
        return value
```

### 泛型和协议
```python
from typing import TypeVar, Generic, Protocol
from abc import ABC, abstractmethod

T = TypeVar("T")

class Repository(Generic[T], ABC):
    """通用仓储模式."""

    @abstractmethod
    async def get(self, id: int) -> T | None:
        pass

    @abstractmethod
    async def create(self, obj: T) -> T:
        pass

    @abstractmethod
    async def update(self, id: int, obj: T) -> T:
        pass

class TrialRepository(Repository[Trial]):
    async def get(self, id: int) -> Trial | None:
        return await Trial.objects.filter(id=id).afirst()
```

## 函数和方法设计

### 函数参数规范
```python
# ✅ 推荐: 参数分组清晰
def create_trial(
    # 必填参数
    name: str,
    sponsor: str,
    # 可选参数(带默认值)
    status: TrialStatus = "draft",
    target_enrollment: int = 100,
    # 关键字参数
    *,
    description: str | None = None,
    metadata: dict[str, Any] | None = None,
) -> Trial:
    """创建临床试验.

    Args:
        name: 试验名称
        sponsor: 申办方
        status: 试验状态,默认为草稿
        target_enrollment: 目标入组人数
        description: 试验描述(仅关键字参数)
        metadata: 元数据(仅关键字参数)
    """
    pass

# 使用时必须明确传递关键字
trial = create_trial(
    "新药 III 期临床试验",
    "ABC 制药",
    description="评估新药的疗效和安全性"
)
```

### 返回值规范
```python
from typing import NamedTuple

# ✅ 使用 NamedTuple 返回多个值
class EnrollmentResult(NamedTuple):
    success: bool
    subject_id: int | None
    error_message: str | None

def enroll_subject(trial_id: int, subject_data: dict) -> EnrollmentResult:
    try:
        subject = create_subject(trial_id, subject_data)
        return EnrollmentResult(True, subject.id, None)
    except ValidationError as e:
        return EnrollmentResult(False, None, str(e))

# 使用时
result = enroll_subject(123, data)
if result.success:
    print(f"受试者 {result.subject_id} 入组成功")
else:
    print(f"入组失败: {result.error_message}")
```

## 类设计原则

### 数据类 vs 普通类
```python
from dataclasses import dataclass, field
from datetime import datetime

# ✅ 简单数据容器: 使用 dataclass
@dataclass
class TrialSite:
    """试验中心信息."""
    id: int
    name: str
    location: str
    contact_email: str
    is_active: bool = True
    created_at: datetime = field(default_factory=datetime.now)

# ✅ 有业务逻辑的类: 普通类
class TrialEnrollmentManager:
    """试验入组管理器."""

    def __init__(self, trial: Trial):
        self.trial = trial
        self._enrolled_count = 0

    def can_enroll(self) -> bool:
        """检查是否可以继续入组."""
        return (
            self.trial.status == "recruiting"
            and self._enrolled_count < self.trial.target_enrollment
        )

    def enroll(self, subject: Subject) -> bool:
        """入组受试者."""
        if not self.can_enroll():
            return False

        subject.status = "enrolled"
        subject.save()
        self._enrolled_count += 1
        return True
```

### 继承 vs 组合
```python
# ❌ 避免: 过度继承
class User:
    pass

class Admin(User):
    pass

class SuperAdmin(Admin):  # 3 层继承,难维护
    pass

# ✅ 推荐: 组合模式
from enum import Enum

class Role(str, Enum):
    USER = "user"
    ADMIN = "admin"
    SUPER_ADMIN = "super_admin"

class Permission:
    """权限对象."""
    def can_create_trial(self) -> bool:
        pass

class User:
    def __init__(self, role: Role):
        self.role = role
        self.permission = self._get_permission(role)

    def _get_permission(self, role: Role) -> Permission:
        # 根据角色返回相应权限对象
        pass
```

## 异步编程规范

### Async/Await 使用
```python
import asyncio
from typing import Coroutine

# ✅ 异步函数类型注解
async def fetch_trial_data(trial_id: int) -> dict[str, Any]:
    """异步获取试验数据."""
    async with httpx.AsyncClient() as client:
        response = await client.get(f"/api/trials/{trial_id}")
        return response.json()

# ✅ 并发执行多个异步任务
async def fetch_multiple_trials(
    trial_ids: list[int]
) -> list[dict[str, Any]]:
    """并发获取多个试验数据."""
    tasks = [fetch_trial_data(tid) for tid in trial_ids]
    results = await asyncio.gather(*tasks, return_exceptions=True)

    # 处理异常
    valid_results = []
    for result in results:
        if isinstance(result, Exception):
            logger.error(f"获取试验数据失败: {result}")
        else:
            valid_results.append(result)

    return valid_results
```

### 异步上下文管理器
```python
from contextlib import asynccontextmanager

@asynccontextmanager
async def database_transaction():
    """异步数据库事务上下文."""
    transaction = await db.begin()
    try:
        yield transaction
        await transaction.commit()
    except Exception:
        await transaction.rollback()
        raise

# 使用
async def create_trial_with_sites(
    trial_data: dict,
    sites_data: list[dict]
):
    async with database_transaction():
        trial = await Trial.create(**trial_data)
        for site_data in sites_data:
            await TrialSite.create(trial_id=trial.id, **site_data)
```

## 错误处理和日志

### 自定义异常层次
```python
# exceptions.py
class CROException(Exception):
    """CRO 系统基础异常."""
    def __init__(self, message: str, error_code: str | None = None):
        self.message = message
        self.error_code = error_code
        super().__init__(message)

class ValidationError(CROException):
    """数据验证异常."""
    pass

class BusinessLogicError(CROException):
    """业务逻辑异常."""
    pass

class ResourceNotFoundError(CROException):
    """资源不存在异常."""
    pass

# 使用
def get_trial(trial_id: int) -> Trial:
    trial = Trial.objects.filter(id=trial_id).first()
    if not trial:
        raise ResourceNotFoundError(
            message=f"试验不存在: {trial_id}",
            error_code="TRIAL_NOT_FOUND"
        )
    return trial
```

### 结构化日志
```python
import structlog

# 配置结构化日志
structlog.configure(
    processors=[
        structlog.processors.TimeStamper(fmt="iso"),
        structlog.stdlib.add_log_level,
        structlog.processors.JSONRenderer()
    ],
)

logger = structlog.get_logger()

# 使用
logger.info(
    "trial_enrollment",
    trial_id=trial.id,
    subject_id=subject.id,
    action="enroll",
    duration_ms=duration,
)
```

## 性能优化要点

### 列表推导 vs 循环
```python
# ✅ 简单转换: 列表推导(更快)
active_trials = [t for t in trials if t.is_active]

# ✅ 复杂逻辑: 生成器表达式(节省内存)
def process_large_dataset(items: list[dict]) -> list[Result]:
    return list(
        process_item(item)
        for item in items
        if is_valid(item)
    )

# ❌ 避免: 不必要的列表构建
sum([x**2 for x in range(1000000)])  # 占用大量内存

# ✅ 使用生成器
sum(x**2 for x in range(1000000))    # 内存占用小
```

### 缓存使用
```python
from functools import lru_cache
import time

# ✅ 缓存纯函数结果
@lru_cache(maxsize=128)
def calculate_trial_statistics(trial_id: int) -> dict:
    """计算试验统计信息(结果可缓存)."""
    # 耗时计算
    return statistics

# ✅ 带过期时间的缓存
from datetime import datetime, timedelta

class CachedTrialService:
    def __init__(self):
        self._cache: dict[int, tuple[datetime, Trial]] = {}
        self._cache_ttl = timedelta(minutes=5)

    def get_trial(self, trial_id: int) -> Trial:
        if trial_id in self._cache:
            cached_at, trial = self._cache[trial_id]
            if datetime.now() - cached_at < self._cache_ttl:
                return trial

        trial = fetch_trial_from_db(trial_id)
        self._cache[trial_id] = (datetime.now(), trial)
        return trial
```

## 代码组织和模块化

### 文件结构规范
```python
# app/services/trial_service.py

"""试验服务模块.

提供试验的创建、查询、更新等业务逻辑.
"""

# 导入顺序
import os
from datetime import datetime
from typing import Optional

from fastapi import Depends
from sqlalchemy.orm import Session

from app.models.trial import Trial
from app.schemas.trial import TrialCreate, TrialUpdate
from app.core.exceptions import ResourceNotFoundError
from app.core.database import get_db

# 常量
DEFAULT_PAGE_SIZE = 20

# 服务类
class TrialService:
    """试验业务逻辑服务."""

    def __init__(self, db: Session = Depends(get_db)):
        self.db = db

    async def create_trial(self, trial_data: TrialCreate) -> Trial:
        """创建试验."""
        pass

    async def get_trial(self, trial_id: int) -> Trial:
        """获取试验详情."""
        pass

# 辅助函数(私有)
def _validate_trial_dates(start_date: datetime, end_date: datetime) -> bool:
    """验证试验日期有效性."""
    return end_date > start_date
```

### 避免循环导入
```python
# ❌ 循环导入问题
# models/trial.py
from models.subject import Subject  # 导入 Subject

class Trial:
    subjects: list[Subject]

# models/subject.py
from models.trial import Trial  # 导入 Trial (循环!)

class Subject:
    trial: Trial

# ✅ 解决方案 1: 类型注解使用字符串
# models/trial.py
from typing import TYPE_CHECKING

if TYPE_CHECKING:
    from models.subject import Subject

class Trial:
    subjects: list["Subject"]  # 字符串注解

# ✅ 解决方案 2: 使用 forward reference
from __future__ import annotations

class Trial:
    subjects: list[Subject]  # Python 3.10+ 延迟求值
```

## 代码审查清单

在提交代码前,确保:

- [ ] 所有函数都有类型注解和 docstring
- [ ] 使用了 Black 格式化代码
- [ ] 通过 Ruff 代码检查
- [ ] 通过 Mypy 类型检查
- [ ] 没有裸露的 `except Exception`
- [ ] 日志记录了关键操作
- [ ] 复杂逻辑有单元测试
- [ ] 没有硬编码的敏感信息
- [ ] 导入顺序符合规范
- [ ] 使用了合适的异常类型
