---
title: "非lvm扩容"
date: 2025-09-03
description: "1. 安装必要工具："
tags: [运维, 命令]
---
1. **安装必要工具**：

   ```
   # Ubuntu/Debian
   sudo apt update && sudo apt install cloud-guest-utils -y
   
   # RHEL/CentOS
   sudo yum install cloud-utils-growpart -y
   ```

2. **扩展分区**：

   

   ```
   sudo growpart /dev/vda 1
   ```

3. **刷新分区表**：

   ```
   apt install parted
   sudo partprobe /dev/vda
   ```

4. **检查文件系统类型**：

   ```
   df -Th / | awk 'NR==2 {print $2}'
   ```

5. **扩展文件系统**：

   - 如果是 **ext4**：

     ```
     sudo resize2fs /dev/vda1
     ```

   - 如果是 **XFS**：

     ```
     sudo xfs_growfs /
     ```

6. **验证结果**：

   ```
   lsblk
   df -h /
   ```

### ⚠️ 重要注意事项

1. **操作前备份**：

   ```
   # 备份分区表
   sudo sfdisk -d /dev/vda > vda-partition-backup.txt
   
   # 备份重要数据
   sudo tar czf /root-backup-$(date +%Y%m%d).tar.gz --exclude=/proc --exclude=/sys --exclude=/tmp /
   ```

2. **操作期间注意事项**：

   - 确保系统**不断电**（建议使用 UPS）
   - 避免在 I/O 密集型任务期间操作
   - 操作前**卸载**其他磁盘（如有）

### 🔍 故障排查

如果 `growpart` 失败：

```
# 手动扩展分区（危险！操作前必须备份）
sudo parted /dev/vda
(parted) print          # 记录起始扇区
(parted) rm 1           # 删除分区
(parted) mkpart primary ext4 <原起始扇区> 100%  # 使用相同起始扇区
(parted) set 1 boot on  # 如果这是启动分区
(parted) quit

# 强制文件系统检查
sudo e2fsck -f /dev/vda1

# 扩展文件系统
sudo resize2fs /dev/vda1
```

### 💡 替代方案（如果无法直接扩展）

如果无法扩展根分区，可以创建新分区挂载到子目录：

```
# 创建新分区
sudo parted /dev/vda mkpart primary ext4 50GB 100%

# 格式化新分区
sudo mkfs.ext4 /dev/vda2

# 创建挂载点
sudo mkdir /newspace

# 添加到/etc/fstab
echo "/dev/vda2 /newspace ext4 defaults 0 0" | sudo tee -a /etc/fstab

# 挂载
sudo mount -a
```

### ✅ 验证成功

扩容后，您应该看到：



```
vda    253:0    0  100G  0 disk 
└─vda1 253:1    0  100G  0 part /  # 分区大小已变为100G
```



```
df -h /
# 输出应显示可用空间接近100G
Filesystem      Size  Used Avail Use% Mounted on
/dev/vda1        98G   20G   78G  20% /
```