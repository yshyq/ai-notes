---
title: "powershell语法"
date: 2024-07-31
description: "参考：https://learn.microsoft.com/zh-cn/powershell/scripting/lang-spec/chapter-03?view=powershell-7.4"
tags: [运维, 命令]
---
参考：https://learn.microsoft.com/zh-cn/powershell/scripting/lang-spec/chapter-03?view=powershell-7.4

1. 工作位置

- [Set-Location](https://learn.microsoft.com/zh-cn/powershell/module/microsoft.powershell.management/set-location?view=powershell-7.4)：确定当前工作位置
- [Get-Location](https://learn.microsoft.com/zh-cn/powershell/module/microsoft.powershell.management/get-location?view=powershell-7.4)：确定指定驱动器的当前工作位置，或指定堆栈的工作位置
- [Push-Location](https://learn.microsoft.com/zh-cn/powershell/module/microsoft.powershell.management/push-location?view=powershell-7.4)：将当前工作位置保存在指定位置堆栈的顶部
- [Pop-Location](https://learn.microsoft.com/zh-cn/powershell/module/microsoft.powershell.management/pop-location?view=powershell-7.4)：从指定位置堆栈的顶部恢复当前工作位置

2. 读取json配置文件信息

   $settings = Get-Content -Path $jsonFilePath -Raw | ConvertFrom-Json

   或者

```
# 读取json文件并转换为对象
function ReadJsonFile($path) {
    $content = ReadFile $path
    return ConvertFrom-Json -InputObject $content
}
#调用
$global:config = ReadJsonFile -path "./settings.json"
```



3. 执行脚本块
4. 字符串转换为脚本块