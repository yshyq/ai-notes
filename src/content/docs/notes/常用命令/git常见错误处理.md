---
title: "git常见错误处理"
date: 2024-06-03
description: "1.合并代码报错"
tags: [运维, 命令]
---
1.合并代码报错
A.git merge redis
CONFLICT (modify/delete): redis.md deleted in HEAD and modified in redis. Version redis of redis.md left in tree.
Automatic merge failed; fix conflicts and then commit the result.
原因：之前把redis.md 撤销提交git revert HEAD 导致
解决：在master分支把redis.md add 、commit操作

B.git merge mongo
Auto-merging redis.md
CONFLICT (content): Merge conflict in redis.md
Automatic merge failed; fix conflicts and then commit the result.
原因：在redis分支修改了redis.md，并同步到master上； 又在mongo分支修改了redis.md， 同步到master报错
解决：1.git status查看冲突的文件
<!-- D:\常用命令>git status
On branch master
Your branch is up to date with 'origin/master'.

You have unmerged paths.
  (fix conflicts and run "git commit")
  (use "git merge --abort" to abort the merge)

Unmerged paths:
  (use "git add <file>..." to mark resolution)
        both modified:   redis.md

Untracked files:
  (use "git add <file>..." to include in what will be committed)
        docker.md
        "git\345\270\270\350\247\201\351\224\231\350\257\257\345\244\204\347\220\206.md"

no changes added to commit (use "git add" and/or "git commit -a") -->
2.打开冲突文件，其中<<<<<< ======= >>>>>>就是冲突的位置，根据实际情况修改文档， 最后删除这三个符号
<<<<<<< HEAD
<!-- 测试222 -->
=======
<!-- 哈哈哈哈哈 -->
>>>>>>> mongo
3.git add redis.md ，>git commit -m "合并代码后的redis.md，提交到master"，  git push





挖矿处理：

1. find / -name kdevtmpfsi

   find / -name kinsing

   删除这两个文件

2. 查找定时任务， 找不到
3. 直接杀死进程， 一会又拉起
4. 进入gitlab容器，这里面跑的， 再次杀死容器里的进程
5. 未解决掉， 通过腾讯云隔离方案，解决的

![image-20240603132517391](/images/notes/git-error.png)