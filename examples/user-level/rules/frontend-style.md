# 前端开发与 UI 风格规范

> **部署位置**: `~/.claude/rules/frontend-style.md`
> **作用范围**: 前端/界面相关代码

---
paths:
  - "**/*.vue"
  - "**/*.tsx"
  - "**/*.jsx"
  - "**/*.ts"
  - "**/*.js"
  - "**/*.css"
  - "**/*.scss"
  - "**/*.html"
---

## 适用原则
- 仅前端/界面开发时遵循本规则
- 默认使用框架/组件库脚手架风格
- 技术栈优先: Vue > React；默认 TypeScript

## UI 视觉风格

### 严格禁止
- ❌ 蓝紫霓虹渐变/发光描边/玻璃拟态/赛博风
- ❌ 大面积渐变/装饰图形/无意义动效
- ❌ 多套图标/字体混用
- ❌ UI 文案中使用 emoji(除非明确要求)

### 后台/管理系统(默认: 脚手架风格)
- ✅ 使用组件库默认主题 + 默认布局
- ✅ 信息密度适中: 标准组件(表格/筛选/分页)
- ✅ 配色克制: 黑白灰 + 1 个主色，避免渐变
- ✅ 动效克制: 仅必要交互反馈(hover/focus/loading)

可选: 企业后台模板(Ant Design/Element) / Material Design / UniApp

### 前台宣传/官网(默认: Apple/企业官网风格)
- ✅ 大留白 + 清晰栅格 + 强排版层级
- ✅ 颜色克制: 白/浅灰背景 + 深色文字 + 少量强调色
- ✅ 高质量素材: 优先真实产品截图/品牌素材
- ✅ 轻量动效: 小范围渐显/滚动过渡

## 技术栈

### Web 前端默认
- Vue 优先: Vue 3 + Vite + TypeScript + Vue Router + Pinia
- React 次选: React + Vite + TypeScript + React Router
- SEO/官网: Vue 用 Nuxt, React 用 Next.js

### 基础工程(必须)
- 默认 TypeScript；禁止大范围 `any`/`@ts-ignore`
- 代码检查: ESLint + Prettier(遵循项目约定)
- 组件/页面可维护: 单文件不超长，拆分 hooks/composables/services

## Vue 编码规范
- 组件: Vue 3 Composition API(`script setup` + `lang="ts"`)
- 命名: `PascalCase.vue`；组件放 `components/`，页面放 `pages/`或`views/`
- composables: `useXxx.ts`；store: `useXxxStore.ts`
- 样式: 默认 `scoped` 或 CSS Modules
- API 请求/业务逻辑: 放 `services/`或`api/`
- 交互状态齐全: `loading`/`empty`/`error`/`disabled`

## React 编码规范
- 仅函数组件 + Hooks；不写 class component
- 目录: `pages/` + `components/` + `hooks/` + `services/` + `types/`
- 数据请求: 优先 TanStack Query；全局状态优先 Zustand
- 样式: CSS Modules / Tailwind / 组件库方案(保持统一)

## 体验与质量底线
- 可访问性: 表单要 label，交互元素可聚焦，颜色对比度可读
- 响应式: 适配常见断点(移动/平板/桌面)
- 错误处理: API 异常要提示与重试入口
- 安全: 不硬编码密钥；处理用户输入防 XSS

## AI 协作要求
- 写 UI 前确认: 后台管理还是前台宣传? 期望风格? 品牌色/参考?
- 默认不做视觉"创新"；明确要求时才自定义主题/动画/插画
