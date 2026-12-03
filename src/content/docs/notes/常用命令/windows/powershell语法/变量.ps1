Write-host "创建一个变量并赋值"
New-Variable -name test -value "hahaha"

Write-host "使用 ReadOnly 选项创建一个变量"
New-Variable -Name Max -Value 256 -Option ReadOnly

Write-host "设置变量值,把上面的变量值修改了"
Set-Variable -name test -value "xiugai"

Write-Host "获取变量信息"
Get-Variable -name test
Write-Host "按字母获取变量,获取m开头的变量和值"
Get-Variable M*
Write-Host "获取有关以字母 M 或字母 P 开头的变量的信息"
Get-Variable -Include M*,P*

Write-Host "仅获取在本地作用域中定义的变量"
Get-Variable -Scope 0
Write-Host "或者所有变量"
Get-Variable


#Clear-Variable：删除一个或多个变量的值
# Remove-Variable：删除一个或多个变量