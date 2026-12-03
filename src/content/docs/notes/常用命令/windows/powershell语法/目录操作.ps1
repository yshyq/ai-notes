Write-Host "获取当前目录"
get-item .

Write-Host "获取当前目录所有项"
get-item -path *
# Write-Host "获取目录中具有排除项的项"
# Get-Item C:\Windows\*.* -Exclude "w*"
Write-Host "从文件系统目录获取子项"
Get-ChildItem -Path *
Write-Host "从文件系统目录获取子项名称"
Get-ChildItem -Path * -Name
# Write-host "创建别名"
# Set-Item -Path alias:np -Value "c:\windows\notepad.exe"
# Get-Item C:\Windows\*.exe
# Write-Host "更改环境变量的值"
# Set-Item -Path env:UserRole -Value "Administrator"


# Write-Host "将文件复制到指定目录"
# Copy-Item "c:\windows\notepad.exe" -Destination "C:\all"
# Write-Host "将目录内容复制到现有目录"
# Copy-Item -Path "C:\Logfiles\*" -Destination "C:\Drawings" -Recurse
# Write-Host "将目录和内容复制到新目录"
# Copy-Item -Path "C:\Logfiles" -Destination "C:\Drawings\Logs" -Recurse
# Write-Host "将文件复制到指定的目录并重命名该文件"
# Copy-Item "\\Server01\Share\Get-Widget.ps1" -Destination "\\Server12\ScriptArchive\Get-Widget.ps1.txt"
# Write-Host "将文件复制到远程计算机"
# $Session = New-PSSession -ComputerName "Server01" -Credential "Contoso\User01"
# Copy-Item "D:\Folder001\test.log" -Destination "C:\Folder001_Copy\" -ToSession $Session

# Write-Host "获取有关当前工作位置或某个位置堆栈的信息。"
# Write-Host "获取当前目录"
# Get-Location
# Write-Host "显示不同驱动器的当前位置"
# #切换
# Set-Location HKLM:\Software\Microsoft
# Get-Location -PSDrive HKLM
# #切换目录
# Set-Location C:\

#创建目录
# Write-Host "创建目录"
# new-item -path "测试目录" -ItemType Directory
#创建文件
# New-item -path ./测试文件 -ItemType File
# Write-Host "重命名文件或者目录"
# # rename-item  .\测试文件   新测试文件
# # rename-item "测试目录" "新测试目录"
# # Move-Item -Path tst.txt -Destination test.txt
# Write-Host "移动文件或者目录"
# Move-Item -Path test.txt -Destination "新测试目录/test.txt"

# write-host "以递归方式将具有指定扩展名的所有文件从当前目录移动到另一个目录"
# #Recurse 参数使检索操作实现递归
# Get-ChildItem -Path ".\*.txt" -Recurse | Move-Item -Destination "C:\TextFiles"