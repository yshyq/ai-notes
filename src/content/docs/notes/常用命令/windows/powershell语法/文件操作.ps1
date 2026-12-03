# 创建文件并写入内容
#说明： Get-Date 获取当前时间
# Set-Content -Path .\DateTime.txt -Value (Get-Date)
# Get-Content -Path .\DateTime.txt
# Write-Host "-----------"

# # #替换内容,谨慎操作， 替换了所有内容
# Set-Content -Path .\test.txt -Value 'hello'
# Get-Content -Path .\test.txt
# Write-Host "-----------"

#替换文件指定的内容
(Get-Content -path test.txt) -Replace 'hello', 'zhujie1' | Set-Content test.txt

#文件添加内容， Exclude 参数将忽略与指定模式匹配的文件名-Exclude help*
# Add-Content -Path .\test.txt -Value "注解"
# Get-Content -Path .\test.txt
# Write-Host "-----------"
# #通过变量方式获取内容， 添加到另外一个文件里
# set-Content -Path .\CopyFromFile.txt -Value (Get-Date)
# $From = Get-Content -Path .\CopyFromFile.txt
# Add-Content -Path .\CopyToFile.txt -Value $From
# Get-Content -Path .\CopyToFile.txt

#指定管道，将指定文件的内容添加到另外一个文件里
# Get-Content -Path .\CopyFromFile.txt | Add-Content -Path .\CopyToFile.txt
# Get-Content -Path .\CopyToFile.txt
# Write-Host "---------------"

# #创建新文件并复制内容
# Add-Content -Path .\NewFile.txt -Value (Get-Content -Path .\CopyFromFile.txt)
# Get-Content -Path .\NewFile.txt
# Write-Host "---------------"

#将内容添加到只读文件
## 创建空文档
# New-Item -Path .\IsReadOnlyTextFile.txt -ItemType File
# ##使用 Name 和 Value 参数将文件的 isReadOnly 属性更改为 True。
# Set-ItemProperty -Path .\IsReadOnlyTextFile.txt -Name IsReadOnly -Value $True
# ##显示文件为空 (0)，并且具有只读属性
# Get-ChildItem -Path .\IsReadOnlyTextFile.txt
# ##使用 Path 参数来指定文件。 Value 参数包含要追加到文件的文本字符串。 Force 参数将文本写入只读文件。
# Add-Content -Path .\IsReadOnlyTextFile.txt -Value 'Add value to read-only text file' -Force
# Get-Content -Path .\IsReadOnlyTextFile.txt
# write-host "-----------"

#删除内容
# Get-Content .\test.txt
# Clear-Content .\test.txt
# write-host "删除后"
# Get-Content .\test.txt
# #通配符删除内容，清除所有log内容
# Clear-Content -Path "*" -Filter "*.log" -Force


