# 前端开发与 UI 风格规范

> **部署位置**: `~/.claude/rules/frontend-style.md`
> **作用范围**: 前端/界面相关代码
> **强制级别**: 硬性要求(除非项目规则另有说明)

---
paths:
  - "**/*.vue"
  - "**/*.tsx"
  - "**/*.jsx"
  - "**/*.ts"
  - "**/*.js"
  - "**/*.css"
  - "**/*.scss"
  - "**/*.sass"
  - "**/*.less"
  - "**/*.styl"
  - "**/*.html"
  - "**/*.mdx"
  - "**/package.json"
  - "**/vite.config.*"
  - "**/nuxt.config.*"
  - "**/next.config.*"
---

## 0. 适用原则

- **仅在涉及前端/界面开发时遵循**本规则；如果当前任务是纯后端/脚本,可忽略 UI 风格章节,仅参考通用工程规范。
- **默认使用框架/组件库的脚手架风格**: 不做“AI 设计稿”,不做大改主题色、不做花哨视觉。
- **技术栈优先级**: Vue > React；默认使用 TypeScript。

## 1. UI 视觉风格(高优先级)

### 1.1 严格禁止(常见 AI 风格)

- ❌ 蓝紫色霓虹渐变背景、发光描边、玻璃拟态(glassmorphism)、赛博风 UI
- ❌ 大面积渐变、过多装饰性几何图形、无意义的动效堆叠
- ❌ 随机生成的“科技感”插画/图标(风格不统一),或多套图标混用
- ❌ UI 文案中使用 emoji(除非产品明确要求)

### 1.2 后台/管理系统(默认：脚手架/模板严肃风格)

目标: “像一个成熟企业后台”,而不是宣传页。

- ✅ **使用组件库默认主题** + 默认布局(侧边栏/顶部栏/内容区)
- ✅ 信息密度适中: 表格、筛选、分页、表单、弹窗等用标准组件
- ✅ 配色克制: 黑白灰为主 + 1 个主色点缀(可用默认蓝),避免渐变
- ✅ 动效克制: 仅保留必要的交互反馈(hover/focus/loading),不做大动画

可选风格(保持一致,不要混搭):
- **企业后台模板**(严肃/稳重): Ant Design / Element 系列风格
- **Material Design**: MUI / Vuetify 风格
- **UniApp**: 使用 UniApp 脚手架默认风格(或选定一个成熟 UI 库并保持默认主题)

### 1.3 前台宣传/官网/产品落地页(默认：Apple/企业官网风格)

目标: “简约、大气、留白足、排版高级”。

- ✅ 大留白 + 清晰栅格 + 强排版层级(标题/副标题/正文/说明)
- ✅ 颜色克制: 白/浅灰背景 + 深色文字 + 少量强调色
- ✅ 高质量素材: 优先使用真实产品截图/品牌素材；没有就先用占位但保持统一
- ✅ 轻量动效: 小范围的渐显/滚动过渡即可(可不做)

## 2. 技术栈与工程默认值

### 2.1 Web 前端默认选择

- **Vue 优先**: Vue 3 + Vite + TypeScript + Vue Router + Pinia
- **React 次选**: React + Vite + TypeScript + React Router
- **SEO/官网**: Vue 用 Nuxt, React 用 Next.js(如无 SEO 需求,保持 SPA)

### 2.2 基础工程规范(必须)

- 默认 TypeScript；禁止大范围 `any`/`@ts-ignore`(除非有明确原因并局部化)
- 代码格式化与检查: ESLint + Prettier(项目已有则遵循；没有则按项目约定最小引入)
- 保持组件/页面可维护: 单文件不要塞超长逻辑,拆分 hooks/composables/services

## 3. Vue 编码规范(推荐默认)

- 组件使用 Vue 3 Composition API: `script setup` + `lang="ts"`
- 组件命名: `PascalCase.vue`；可复用组件放 `components/`,页面放 `pages/` 或 `views/`
- composables 命名: `useXxx.ts`；store 命名: `useXxxStore.ts`
- 样式默认 `scoped` 或 CSS Modules；避免全局污染
- API 请求/业务逻辑放 `services/` 或 `api/`；组件只做展示与编排
- 交互状态必须齐全: `loading`/`empty`/`error`/`disabled`/`submitting`

## 4. React 编码规范(可选)

- 仅使用函数组件 + Hooks；不写 class component
- 目录建议: `pages/`(路由页) + `components/` + `hooks/` + `services/` + `types/`
- 数据请求与缓存优先用 TanStack Query；全局状态优先 Zustand(如项目已用 Redux 则遵循)
- 样式优先 CSS Modules / Tailwind / 组件库方案(保持统一,不要混搭)

## 5. 体验与质量底线

- **可访问性**: 表单要有 label,交互元素要可聚焦,不要去掉 focus 样式；颜色对比度可读
- **响应式**: 至少适配常见断点(移动端/平板/桌面),不要只做一个宽度
- **错误处理**: API 异常要有可理解的提示与重试入口(必要时)
- **安全**: 不在前端硬编码密钥；处理用户输入时避免 XSS(渲染富文本要显式消毒)

## 6. AI 协作要求(你对我的约束)

- 我在开始写 UI 前,会先确认: **这是后台管理还是前台宣传?** 期望风格是 **默认脚手架/企业后台/Material/Apple/企业官网** 哪一种。
- 默认不做视觉“创新”；只在你明确要求时才自定义主题、动画、插画与高级视觉效果。
