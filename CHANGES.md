# 配置变更记录

> 本仓库仅包含 User Level 示例(`examples/user-level/`)；项目级配置请在具体项目的 `.claude/` 中维护。

## v2.6 (2025-12-14)

- Remove: 删除自定义 `skills/` 目录,避免与 Claude Code 内置概念混淆
- Rules: 将最小工作方式(SDD→TDD/Debug 循环/测试层级)收敛到 `claude-code-defensive.md`
- Docs: README/用户级 `CLAUDE.md` 更新目录结构与部署说明

## v2.5 (2025-12-14)

- Skills: 默认工作流升级为 SDD→TDD,并将 Skills 整体压缩为模板/清单(减少冗余示例)
- Rules: `claude-code-defensive.md` 复杂任务流程补充“先写 Spec 再编码”
- Docs: README/用户级 CLAUDE.md 同步更新

## v2.4 (2025-12-14)

- Rules: 合并 `preferences.md` 到 `python-style.md`，删除重复条目并精简示例
- Docs: README 同步目录结构与版本号

## v2.3 (2025-12-14)

- User Level: Python 依赖管理统一为 uv(`uv sync`/`uv add`/`uv run`)
- Docs: README 移除 `examples/project-level/` 与 `examples/project-local/` 的示例与复制命令
- Skills: 工作流默认不落盘文档(除非你明确要求创建/保存文件)
- Rules: Pydantic 示例按 v2 风格调整(如需 v1, 以项目级规则覆盖)
- Rules: 新增前端 UI 风格与工程规范(`examples/user-level/rules/frontend-style.md`)
- Rules: 防御性规则补充前端 UI 风格跑偏与“幽灵代码/调试残留”防护
- Skills: `code-development.md` 提交前清理/文档更新/uv 测试命令补全

## v2.2 (2025-12-13)

- Split: Rules 与 Skills 分离，新增 `examples/user-level/skills/`
- Cleanup: 用户级 `CLAUDE.md` 去除项目特定内容并精简结构

## v2.1 (2025-12-13)

- Rules: 增加“库选择与复用原则”
- Defensive: 增加“修改前检查”与质量清单项

## v2.0 (2025-12-13)

- Defensive: 引入“禁止篡改测试/避免过度工程化/任务必须做完/控制不必要文档”等规则
