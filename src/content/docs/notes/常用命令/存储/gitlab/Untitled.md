---
title: "未命名笔记"
date: 2026-12-03
tags: [运维, 命令, 未命名]
draft: true
---
```
# 删除之前可能有问题的补丁
rm -f /opt/gitlab/embedded/service/gitlab-rails/config/initializers/*fix*

# 创建最简单的补丁
cat > /opt/gitlab/embedded/service/gitlab-rails/config/initializers/simple_fix.rb << 'EOF'
# 最简单的修复 - 只在方法调用时定义
class License
  def daily_billable_users_count
    0
  end
end
EOF
```


