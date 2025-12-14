# 个人编码偏好

> **部署位置**: `~/.claude/rules/preferences.md`
> **作用范围**: 所有项目
> **性质**: 软性建议,可被项目规则覆盖

## Python 编码风格

### 命名约定
```python
# ✅ 推荐
class UserService:                  # 类名: PascalCase
    def get_user_by_id(self, user_id: int) -> User:  # 方法: snake_case
        MAX_RETRY_TIMES = 3         # 常量: UPPER_SNAKE_CASE
        active_users = []           # 变量: snake_case

# ❌ 避免
class userService:                  # 不要用 camelCase
    def GetUserByID(self):         # 不要用 PascalCase
        maxRetryTimes = 3           # 不要用 camelCase
```

### 命名简洁原则
- **清晰优先,简洁其次**: 名字要表达意图,但避免无意义的冗长和重复
- **避免重复语义**: 如 `user_user_service`、`trial_trial_id` 这类重复
- **只用约定俗成的缩写**: `id`/`url`/`http`/`dto`/`crud` 等；避免自造缩写
- **不要把类型塞进名字**: 除非语义需要(如 `*_json`, `*_html`)

### 类型注解规范
```python
from typing import Any, Optional, List, Dict, Union
from datetime import datetime

# ✅ 必须包含类型注解
def process_user_data(
    user_id: int,
    username: str,
    tags: List[str],
    metadata: Optional[Dict[str, Any]] = None,
) -> Dict[str, Union[str, int]]:
    """处理用户数据并返回摘要信息."""
    pass

# ❌ 缺少类型注解
def process_user_data(user_id, username, tags, metadata=None):
    pass
```

### Docstring 风格(Google Style)
```python
def calculate_trial_duration(
    start_date: datetime,
    end_date: datetime,
    exclude_weekends: bool = False,
) -> int:
    """计算临床试验持续天数.

    Args:
        start_date: 试验开始日期
        end_date: 试验结束日期
        exclude_weekends: 是否排除周末,默认 False

    Returns:
        试验持续天数(整数)

    Raises:
        ValueError: 当结束日期早于开始日期时

    Examples:
        >>> calculate_trial_duration(
        ...     datetime(2025, 1, 1),
        ...     datetime(2025, 1, 10)
        ... )
        9
    """
    if end_date < start_date:
        raise ValueError("结束日期不能早于开始日期")

    delta = (end_date - start_date).days
    # 实现逻辑...
    return delta
```

### 代码组织顺序
```python
"""模块 docstring."""

# 1. 标准库导入
import os
import sys
from datetime import datetime

# 2. 第三方库导入
from fastapi import FastAPI, Depends
from pydantic import BaseModel
import pandas as pd

# 3. 本地应用导入
from app.models import User
from app.services import UserService
from app.utils import logger

# 4. 常量定义
DEFAULT_TIMEOUT = 30
MAX_RETRIES = 3

# 5. 类型别名
UserId = int
UserDict = Dict[str, Any]

# 6. 类和函数定义
class UserRepository:
    pass

def get_user():
    pass
```

## 错误处理偏好

### 异常处理原则
```python
# ✅ 推荐: 具体异常 + 上下文信息
try:
    user = await user_service.get_user(user_id)
except UserNotFoundError as e:
    logger.error(f"用户查询失败: user_id={user_id}", exc_info=True)
    raise HTTPException(status_code=404, detail=f"用户不存在: {user_id}")
except DatabaseError as e:
    logger.error(f"数据库错误: {e}", exc_info=True)
    raise HTTPException(status_code=500, detail="数据库服务异常")

# ❌ 避免: 捕获所有异常
try:
    user = await user_service.get_user(user_id)
except Exception as e:  # 太宽泛
    pass  # 吞掉异常
```

### 自定义异常
```python
# ✅ 定义清晰的业务异常
class CROBaseException(Exception):
    """CRO 系统基础异常."""
    pass

class TrialNotFoundError(CROBaseException):
    """试验不存在异常."""
    pass

class SubjectEnrollmentError(CROBaseException):
    """受试者入组异常."""
    pass

# 使用时
if trial.status != "recruiting":
    raise SubjectEnrollmentError(
        f"试验 {trial.id} 状态为 {trial.status},无法入组受试者"
    )
```

## 日志记录偏好

### 日志级别使用
```python
import logging

logger = logging.getLogger(__name__)

# DEBUG: 详细调试信息
logger.debug(f"正在处理受试者数据: subject_id={subject_id}, data={data}")

# INFO: 正常流程信息
logger.info(f"受试者 {subject_id} 成功入组试验 {trial_id}")

# WARNING: 需要注意但不影响流程
logger.warning(f"受试者 {subject_id} 缺少可选字段: optional_field")

# ERROR: 错误但程序可继续
logger.error(f"发送通知邮件失败: {e}", exc_info=True)

# CRITICAL: 严重错误需立即处理
logger.critical(f"数据库连接池耗尽,服务即将不可用")
```

### 结构化日志
```python
# ✅ 推荐: 结构化日志便于检索
logger.info(
    "用户登录成功",
    extra={
        "user_id": user.id,
        "username": user.username,
        "ip_address": request.client.host,
        "user_agent": request.headers.get("user-agent"),
    }
)

# ❌ 避免: 纯字符串拼接
logger.info(f"用户 {user.username} 从 {request.client.host} 登录")
```

## 测试编写偏好

### 测试命名
```python
# ✅ 测试函数名要描述行为和预期
def test_user_registration_with_valid_email_should_create_new_user():
    pass

def test_user_registration_with_duplicate_email_should_raise_error():
    pass

def test_trial_enrollment_when_trial_is_closed_should_reject():
    pass

# ❌ 避免
def test_1():
    pass

def test_user():
    pass
```

### 测试结构(AAA Pattern)
```python
def test_subject_enrollment_process():
    # Arrange: 准备测试数据
    trial = create_test_trial(status="recruiting")
    subject_data = {
        "name": "张三",
        "age": 30,
        "gender": "male",
    }

    # Act: 执行被测试的操作
    result = enroll_subject(trial.id, subject_data)

    # Assert: 验证结果
    assert result.status == "enrolled"
    assert result.trial_id == trial.id
    assert result.subject_name == "张三"
```

### 测试目录组织偏好
- **优先集中式**: 默认把测试放在根目录 `tests/` 下,按模块或分层组织(`unit/`, `integration/` 等)
- **遵循项目既有结构**: 如果项目已采用“就近 tests/”或其他约定,不要混用两套测试结构
- **新增测试必须可独立运行**: 不依赖手工前置步骤；需要数据/服务时用 fixture/mock/container

### 文件与模块规模(可维护性)
- **软阈值**: 新增/新增量较大的文件尽量控制在 ~400 行以内,超过优先按职责拆分
- **避免为拆分而拆分**: 对既有大文件,仅在你正在改动且继续膨胀时再考虑拆分；不做无收益重构
- **模块化原则**: 高内聚低耦合；能复用的逻辑优先抽到共享层,避免复制粘贴

## 数据库查询偏好

### ORM vs Raw SQL
```python
# 简单查询: 优先使用 ORM
users = User.objects.filter(is_active=True).select_related("profile")

# 复杂查询: 使用 Raw SQL + 注释
complex_query = """
    -- 查询每个试验的受试者入组进度
    SELECT
        t.id AS trial_id,
        t.name AS trial_name,
        COUNT(s.id) AS enrolled_count,
        t.target_enrollment,
        ROUND(COUNT(s.id) * 100.0 / t.target_enrollment, 2) AS progress_pct
    FROM trials t
    LEFT JOIN subjects s ON s.trial_id = t.id AND s.status = 'enrolled'
    WHERE t.status = 'recruiting'
    GROUP BY t.id, t.name, t.target_enrollment
    ORDER BY progress_pct DESC;
"""
results = execute_query(complex_query)
```

### 避免 N+1 查询
```python
# ❌ N+1 问题
trials = Trial.objects.all()
for trial in trials:
    print(trial.site.name)  # 每次循环查询一次数据库

# ✅ 使用 select_related(一次查询)
trials = Trial.objects.select_related("site").all()
for trial in trials:
    print(trial.site.name)
```

## API 设计偏好

### RESTful 路由命名
```python
# ✅ 推荐
POST   /api/v1/trials                    # 创建试验
GET    /api/v1/trials                    # 列表查询
GET    /api/v1/trials/{trial_id}         # 详情查询
PUT    /api/v1/trials/{trial_id}         # 完整更新
PATCH  /api/v1/trials/{trial_id}         # 部分更新
DELETE /api/v1/trials/{trial_id}         # 删除

# 嵌套资源
GET    /api/v1/trials/{trial_id}/subjects      # 查询试验的受试者
POST   /api/v1/trials/{trial_id}/subjects      # 为试验添加受试者

# ❌ 避免
GET    /api/v1/get-trial-by-id
POST   /api/v1/create-new-trial
```

### 响应格式统一
```python
from pydantic import BaseModel
from typing import Generic, TypeVar, Optional

T = TypeVar('T')

class APIResponse(BaseModel, Generic[T]):
    """统一 API 响应格式."""
    success: bool
    message: str
    data: Optional[T] = None
    error_code: Optional[str] = None

# 成功响应
return APIResponse(
    success=True,
    message="试验创建成功",
    data=trial_schema
)

# 错误响应
return APIResponse(
    success=False,
    message="试验不存在",
    error_code="TRIAL_NOT_FOUND"
)
```

## 工具和库偏好

### 库选择和复用原则(重要)
**核心原则**: 不重复造轮子,优先使用成熟的现成库

**选择新库前必须验证**:
1. **功能匹配度**: 是否满足当前和未来需求(80% 匹配即可)
2. **社区活跃度**: GitHub stars > 1k, 近期有更新
3. **文档完整性**: 有清晰的 API 文档和示例
4. **许可证兼容**: MIT/Apache 2.0/BSD 优先
5. **依赖复杂度**: 避免引入过多传递依赖

**评估流程**:
```python
# 步骤 1: 搜索现有解决方案
# 在 pypi.org 或 GitHub 搜索关键词

# 步骤 2: 对比主流库
# 示例: 邮箱验证库选择
# Option A: email-validator (专用库,轻量)
# Option B: pydantic EmailStr (已在项目中)
# 选择: pydantic (避免新增依赖)

# 步骤 3: 验证功能
from pydantic import BaseModel, EmailStr

class User(BaseModel):
    email: EmailStr  # ✅ 复用 pydantic 内置验证

# ❌ 错误: 重复造轮子
import re
def validate_email(email: str) -> bool:
    pattern = r'^[\w\.-]+@[\w\.-]+\.\w+$'
    return bool(re.match(pattern, email))
```

**何时可以"造轮子"**:
- ✅ 现有库不满足核心需求(< 50% 匹配)
- ✅ 现有库性能不足(有 benchmark 证明)
- ✅ 现有库许可证不兼容
- ✅ 需求极其简单(< 20 行代码)

**何时禁止"造轮子"**:
- ❌ 仅因为"想自己实现"
- ❌ 未充分调研现有方案
- ❌ 低估维护成本

### 优先选择的库(已验证)
- **HTTP 客户端**: `httpx`(支持异步) > `requests`
- **日期处理**: `pendulum` > `arrow` > 原生 `datetime`
- **数据验证**: `pydantic`(项目标准,优先复用)
- **异步任务**: `Celery` + `Redis`
- **配置管理**: `pydantic-settings` + `.env`
- **数据处理**: `pandas` / `polars`(大数据用 polars)

### 避免使用的模式
```python
# ❌ 避免可变默认参数
def add_subject(trial_id, tags=[]):  # 危险!
    tags.append("new")

# ✅ 使用 None + 内部初始化
def add_subject(trial_id: int, tags: Optional[List[str]] = None):
    if tags is None:
        tags = []
    tags.append("new")

# ❌ 避免裸露的字符串比较
if user.role == "admin":  # 拼写错误难发现

# ✅ 使用枚举
from enum import Enum

class UserRole(str, Enum):
    ADMIN = "admin"
    USER = "user"
    GUEST = "guest"

if user.role == UserRole.ADMIN:  # 类型安全
```
