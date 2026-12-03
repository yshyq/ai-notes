import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';
import { unified } from '@astrojs/markdown-remark';
import remarkMath from 'remark-math';
import rehypeKatex from 'rehype-katex';
import rehypeMermaid from './src/plugins/rehype-mermaid.mjs';

export default defineConfig({
  // 部署地址；绑定自定义域名后改这里
  site: 'https://ai-notes.764832687.workers.dev',
  markdown: {
    // Astro 7 默认使用 Sätteri；数学公式需要 remark/rehype 管线
    processor: unified({
      remarkPlugins: [remarkMath],
      rehypePlugins: [rehypeKatex, rehypeMermaid],
    }),
  },
  integrations: [
    starlight({
      title: '我的 AI 笔记',
      description: 'AI 学习笔记与个人知识库',
      defaultLocale: 'root',
      locales: {
        root: { label: '简体中文', lang: 'zh-CN' },
      },
      social: [{ icon: 'github', label: 'GitHub', href: 'https://github.com/' }],
      customCss: ['/src/styles/custom.css'],
      components: {
        Head: './src/components/Head.astro',
      },
      lastUpdated: true,
      pagination: true,
      sidebar: [
        { label: '首页', link: '/' },
        { label: 'AI 学习', items: [{ autogenerate: { directory: 'ai' } }] },
        { label: '其他笔记', items: [{ autogenerate: { directory: 'notes' } }] },
        { label: '关于', link: '/about/' },
      ],
    }),
  ],
});
