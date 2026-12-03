
# Set-Location：建立当前工作位置
# Get-Location：确定指定驱动器的当前工作位置或指定堆栈的工作位置
# Push-Location：将当前工作位置保存在指定位置堆栈的顶部
# Pop-Location：从指定的位置堆栈顶部还原当前工作位置

# write-host "设置当前目录"
# Set-Location -Path "新测试目录"
# Write-Host "获取当前目录"
# Get-Location

# write-host "将当前位置推入到默认位置堆栈中，然后将位置更改为 C:\Windows。"
# Push-Location C:\Windows
# Write-Host "获取当前目录"
# Get-Location

# sleep 2
write-host "创建和使用已命名的位置堆栈"
Push-Location "C:\Windows" -StackName Stack2
Get-Location
Pop-Location -StackName Stack2
Get-Location