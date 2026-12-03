---
title: "git"
date: 2025-11-11
description: "<!-- 第一次初始化 --"
tags: [运维, 命令]
---
<!-- 第一次初始化 -->
<!-- 全局设置 -->
git config --global user.name "arionyu"
git config --global user.email "764832687@qq.com"
<!-- 查看全局配置 -->
git config --global -l
<!-- 创建git仓库 -->
mkdir test
cd test
git init 
touch README.md
git add README.md
git commit -m "first commit"
git remote add origin https://gitee.com/arionyu/test.git
git push -u origin "master"
<!-- 已有仓库 -->
cd existing_git_repo
git remote add origin https://gitee.com/arionyu/test.git
git push -u origin "master"

<!--从远程仓库克隆项目到本地  -->
git clone git@github.com:git帐号名/仓库名.git

克隆具体分支： git clone --single-branch --branch <branch-name> <repository-url>

<!-- 添加到缓存 -->
git add .
<!-- 提交到本地仓库 -->
git commit -m "test"
<!-- 跳过缓存，直接提交到本地仓库 -->
git commit -a -m “提交说明” 
<!-- 切换分支 -->
git checkout 分支名
<!-- 创建分支 -->
git branch 分支
<!-- 查看分支 -->
git branch 
<!-- 拉取代码 -->
git pull
<!-- 
强制把本地仓库覆盖远程仓库 
解决：Updates were rejected because the tip of your current branch is behind 
-->
git push -u origin master -f
<!-- 查看当前仓库状态 -->
git status

<!-- 克隆后获取所有分支 -->

git fetch --all

<!-- 查看所有分支包含远程分支 -->

git branch -a

<!-- 推送本地新建分支到远程 -->

git push --set-upstream origin test2

<!-- 比较文件差异 说明：如果只想统计哪些文件被改动，多少行被改动，可以添加 –stat 参数-->
git diff 工作区和缓存区区别
git diff 工作区与暂存区的差异
git diff 分支名 工作区与某分支的差异，远程分支这样写：remotes/origin/分支名
git diff HEAD 工作区与HEAD指针指向的内容差异
git diff 提交id 文件路径 工作区某文件当前版本与历史版本的差异
git diff –stage 工作区文件与上次提交的差异(1.6 版本前用 –cached)
git diff 版本TAG 查看从某个版本后都改动内容
git diff 分支A 分支B 比较从分支A和分支B的差异(也支持比较两个TAG)
git diff 分支A…分支B 比较两分支在分开后各自的改动

<!-- 代码回滚 -->
git reset HEAD^ 恢复成上次提交的版本
git reset HEAD^^ 恢复成上上次提交的版本，就是多个^，以此类推或用~次数
git reflog
git reset –hard 版本号
–soft：只是改变HEAD指针指向，缓存区和工作区不变；
–mixed：修改HEAD指针指向，暂存区内容丢失，工作区不变；
–hard：修改HEAD指针指向，暂存区内容丢失，工作区恢复以前状态；

<!-- 撤销提交 -->
git revert HEAD # 撤销最近的一个提交
git revert 版本号 # 撤销某次commit
<!-- 版本库操作 -->
git rm 文件名 删除版本库文件
git checkout — test.txt 版本库里的版本替换工作区的版本

<!-- 远程仓库操作-->
git push -u origin master  同步远程仓库：
git remote add origin git@github.com:帐号名/仓库名.git 本地仓库内容推送到远程仓库
git clone git@github.com:git帐号名/仓库名.git  从远程仓库克隆项目到本地
git remote  查看远程库信息

<!-- 拉取远程分支到本地仓库 -->
git checkout -b 本地分支 远程分支 # 会在本地新建分支，并自动切换到该分支
git fetch origin 远程分支:本地分支 # 会在本地新建分支，但不会自动切换，还需checkout
git branch –set-upstream 本地分支 远程分支 # 建立本地分支与远程分支的链接
git fetch origin master 同步远程仓库更新

<!-- 查看历史记录 -->
git log 查看所有commit记录(SHA-A校验和，作者名称，邮箱，提交时间，提交说明)
git log -p -次数 查看最近多少次的提交记录
git log –stat 简略显示每次提交的内容更改
git log –name-only 仅显示已修改的文件清单
git log –name-status 显示新增，修改，删除的文件清单
git log –oneline 让提交记录以精简的一行输出
git log –graph –all –online 图形展示分支的合并历史
git log –author=作者 查询作者的提交记录(和grep同时使用要加一个–all–match参数)
git log –grep=过滤信息 列出提交信息中包含过滤信息的提交记录
git log -S查询内容 和–grep类似，S和查询内容间没有空格
git log fileName 查看某文件的修改记录



```
# 获取远程所有分支信息
git fetch origin

# 查看所有远程分支
git branch -r

# 基于远程分支创建本地分支
git checkout -b feature-branch origin/feature-branch
```

```
标准合并流程（推荐）
bash
# 1. 切换到 dev 分支
git checkout dev

# 2. 拉取 dev 分支的最新代码（确保本地dev是最新的）
git pull origin dev

# 3. 将 main 分支合并到当前分支（dev）
git merge main

# 4. 解决可能的冲突（如果有的话）
# 如果有冲突，编辑文件解决后执行：
git add .
git commit -m "解决合并冲突"

# 5. 推送更新后的 dev 分支到远程
git push origin dev
```



合并分支

```
# 切换到 main 分支  
git checkout main  
  
# 更新 main 分支  
git pull origin main  
  
# 切换到 feature-branch 分支  
git checkout feature-branch  
  
# 更新 feature-branch 分支  
git pull origin feature-branch  
  
# 切换回 main 分支  
git checkout master  
  
# 合并 feature-branch 分支  
git merge feature-branch  
  
# 如果有冲突，解决冲突后标记文件为已解决  
# git add <file-name>  
  
# 提交合并结果  
git commit -m "Merge feature-branch into main"  
  
# 推送更改到远程仓库  
git push origin master
```



```
# 把某个分支部分内容同步到另外一个分支
 git switch 5.2.9-single
 git checkout -p 5.2.10-cluster-miniomore4 -- roles\gct-afterinstall
 git commit -m "从5.2.10-moreminio4同步过来"
 git push -u origin 5.2.9-single
```





创建并切换新分支

```
git checkout -b 新分支名称
```

提交代码

```
# 添加所有修改到暂存区
git add .

# 提交修改（附加描述）
git commit -m "添加用户登录功能"
```

推送分支到远程

```
git push -u origin 新分支名称
```