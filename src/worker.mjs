export default {
  async fetch(request, env, ctx) {
    // Worker assets 默认对 URL 编码的中文路径匹配不稳，解码后再交给 assets
    const url = new URL(request.url);

    // 尝试解码路径（兼容不同客户端的编码方式）
    let decodedPathname;
    try {
      decodedPathname = decodeURIComponent(url.pathname);
    } catch {
      decodedPathname = url.pathname;
    }

    // 路径有变化且解码成功时，重写到 assets
    if (decodedPathname !== url.pathname) {
      url.pathname = decodedPathname;
      return env.ASSETS.fetch(new Request(url.toString(), request));
    }

    return env.ASSETS.fetch(request);
  },
};
