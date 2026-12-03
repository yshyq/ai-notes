# Convert-Path：将路径从 PowerShell 路径转换为 PowerShell 提供程序路径
# Join-Path将路径和子路径合并到单个路径中
# Resolve-Path：解析路径中的通配符
# Split-Path：返回指定的路径部分
# Test-Path：确定路径的元素是否存在或路径格式是否良好

# Convert-Path "c:/"
# Get-Location
# Write-Host "将路径与子路径合并"
# Join-Path -Path "." -ChildPath "hah"
# sleep 2
Write-Host "解析路径中的通配符"
Resolve-Path ~
Write-Host "获取 Windows 文件夹中的所有路径"
"C:\windows\*" | Resolve-Path