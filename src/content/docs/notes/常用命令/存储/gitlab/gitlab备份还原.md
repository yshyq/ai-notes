---
title: "gitlab备份还原"
date: 2025-11-17
description: "版本13.12"
tags: [运维, 命令]
---
版本13.12

### 第一步：在旧环境中创建完整备份

1. **创建GitLab数据备份**

   bash

   ```
   # 创建完整的GitLab备份（包含数据库、仓库、上传文件等）
   sudo gitlab-backup create
   ```

   备份文件会默认存储在 `/var/opt/gitlab/backups/` 目录下，文件名格式为 `TIMESTAMP_gitlab_backup.tar`。

2. **备份关键配置文件**（这些文件不包含在自动备份中）

   bash

   ```
   # 备份主配置文件
   sudo cp /etc/gitlab/gitlab.rb /etc/gitlab/gitlab.rb.bak
   
   # 备份密钥文件（非常重要！）
   sudo cp /etc/gitlab/gitlab-secrets.json /etc/gitlab/gitlab-secrets.json.bak
   
   # 也可以打包所有配置
   sudo tar -czf gitlab_config_backup_$(date +%Y%m%d).tar.gz /etc/gitlab/gitlab.rb /etc/gitlab/gitlab-secrets.json
   ```

### 第二步：准备新环境

1. **部署相同版本的GitLab**

   - 在新服务器上安装**完全相同版本**的GitLab（v13.12.15-ee）
   - 可以使用相同的安装包或Docker镜像

2. **验证新环境基础状态**

   bash

   ```
   # 确保新环境能正常启动
   sudo gitlab-ctl status
   
   # 测试基础访问
   curl http://localhost
   ```



### 第三步：将数据恢复到新环境

1. **传输备份文件到新环境**

   bash

   ```
   # 将备份文件从旧环境复制到新环境的备份目录
   scp /var/opt/gitlab/backups/TIMESTAMP_gitlab_backup.tar user@new-server:/var/opt/gitlab/backups/
   
   # 传输配置文件备份
   scp gitlab_config_backup_$(date +%Y%m%d).tar.gz user@new-server:/tmp/
   ```

   

2. **停止相关服务并恢复数据**

   bash

   ```
   # 停止处理连接的进程
   sudo gitlab-ctl stop puma
   sudo gitlab-ctl stop sidekiq
   
   # 恢复备份（使用备份文件名的时间戳部分）
   sudo gitlab-backup restore BACKUP=TIMESTAMP
   ```

   

3. **恢复配置文件**

   bash

   ```
   # 解压配置文件
   sudo tar -xzf /tmp/gitlab_config_backup_$(date +%Y%m%d).tar.gz -C /
   
   # 或者手动复制关键配置
   sudo cp /etc/gitlab/gitlab-secrets.json.bak /etc/gitlab/gitlab-secrets.json
   ```

   

4. **重新配置并重启**

   bash

   ```
   # 重新配置GitLab
   sudo gitlab-ctl reconfigure
   
   # 重启所有服务
   sudo gitlab-ctl restart
   ```

   

### ✅ 第四步：验证恢复结果

1. **运行健康检查**

   bash

   ```
   sudo gitlab-rake gitlab:check SANITIZE=true
   ```

   

2. **测试管理员功能**

   - 尝试访问 `/admin` 路径
   - 验证用户数据是否完整
   - 测试项目仓库是否能正常访问