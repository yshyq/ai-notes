// 把 ```mermaid 代码块转成 <pre class="mermaid">，交给浏览器端 mermaid 渲染。
// 这样构建时不需要 Playwright/Chromium，笔记仓库也更轻。

function collectText(node) {
  if (!node) return '';
  if (node.type === 'text') return node.value;
  if (!node.children) return '';
  return node.children.map(collectText).join('');
}

function hasLanguageMarker(pre, code) {
  const classes = []
    .concat(code?.properties?.className || [])
    .concat(pre?.properties?.className || []);
  const list = Array.isArray(classes) ? classes : String(classes).split(/\s+/);
  return (
    list.includes('language-mermaid') ||
    pre?.properties?.dataLanguage === 'mermaid' ||
    pre?.properties?.['data-language'] === 'mermaid'
  );
}

function transform(node) {
  if (!node.children) return;

  for (let i = 0; i < node.children.length; i += 1) {
    const child = node.children[i];
    if (child.type === 'element' && child.tagName === 'pre') {
      const code = child.children?.find(
        (item) => item.type === 'element' && item.tagName === 'code'
      );
      if (code && hasLanguageMarker(child, code)) {
        node.children[i] = {
          type: 'element',
          tagName: 'pre',
          properties: { className: ['mermaid'] },
          children: [{ type: 'text', value: collectText(code) }],
        };
        continue;
      }
    }
    transform(child);
  }
}

export default function rehypeMermaid() {
  return (tree) => transform(tree);
}
