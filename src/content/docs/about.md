---
title: 关于本站
description: 站点技术栈、写作约定与部署计划
---

## 技术栈

- 生成器：Astro + Starlight（静态站点，构建时生成全部页面）
- 公式：`remark-math` + `rehype-katex`，构建时渲染
- 流程图：Mermaid，浏览器端渲染（构建不需要 Chromium）
- 搜索：Starlight 内置 Pagefind

## 写作约定

- 文章路径即 URL，文件名可用中文
- 每篇必须有 `title`，建议写 `description`
- 图片统一放在 `public/images/` 或 `src/assets/`，不引用外部图床
- 未完成的笔记用 `draft: true`，构建时不会显示

## 部署计划

1. 推送到 GitHub 私有/公开仓库
2. 连接 Cloudflare Pages，构建命令 `npm run build`，输出目录 `dist`
3. 绑定自定义域名，push 即自动发布

## 待办

- [ ] 从博客园导出旧文，补 frontmatter 后迁入
- [ ] 接入评论（Giscus）
- [ ] 配置访问统计
