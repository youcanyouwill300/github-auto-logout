# Cài tiện ích "GitHub tự đăng xuất sau 30 phút" cho Chrome (và Edge nếu có) trên máy này.
# Chạy trong PowerShell mở bằng quyền Admin:
#   irm <link tới file này> | iex
# Gỡ ra:
#   & ([scriptblock]::Create((irm <link tới file này>))) -Uninstall
#
# Cách hoạt động: ghi chính sách (policy) vào Windows để Chrome tự cài tiện ích từ kho Chrome
# và không cho ai gỡ nó trong trình duyệt. Không tải hay chạy file lạ nào khác.

param(
    [switch]$Uninstall,
    [string]$ExtensionId = "",
    [string]$PolicyRoot = "HKLM:\SOFTWARE\Policies"   # chỉ đổi khi chạy thử
)

$ErrorActionPreference = "Stop"

# ID tiện ích sau khi đăng lên kho Chrome. Điền một lần ở đây rồi cất lên GitHub.
$DefaultExtensionId = "clocaojkmekilgjnhggnkmanjomplgge"
if (-not $ExtensionId) { $ExtensionId = $DefaultExtensionId }

if ($ExtensionId -notmatch '^[a-p]{32}$') {
    Write-Host "Chua co ID tien ich hop le (32 chu cai a-p). Dang tien ich len kho Chrome roi dien ID vao install.ps1." -ForegroundColor Red
    return
}

if ($PolicyRoot -like "HKLM:*") {
    $admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $admin) {
        Write-Host "Can quyen Admin: bam Start, go PowerShell, chuot phai chon 'Run as administrator', roi chay lai lenh." -ForegroundColor Red
        return
    }
}

$entry = "$ExtensionId;https://clients2.google.com/service/update2/crx"
$browsers = @(
    @{ Name = "Chrome"; Key = "$PolicyRoot\Google\Chrome\ExtensionInstallForcelist" },
    @{ Name = "Edge";   Key = "$PolicyRoot\Microsoft\Edge\ExtensionInstallForcelist" }
)

foreach ($b in $browsers) {
    $key = $b.Key
    $existing = @()
    if (Test-Path $key) {
        $props = Get-ItemProperty -Path $key
        $existing = $props.PSObject.Properties | Where-Object { $_.Name -match '^\d+$' }
    }
    $mine = $existing | Where-Object { $_.Value -like "$ExtensionId*" }

    if ($Uninstall) {
        foreach ($m in $mine) { Remove-ItemProperty -Path $key -Name $m.Name }
        Write-Host "$($b.Name): da go." -ForegroundColor Green
        continue
    }

    if ($mine) {
        Write-Host "$($b.Name): da cai tu truoc, khong can lam gi." -ForegroundColor Green
        continue
    }
    if (-not (Test-Path $key)) { New-Item -Path $key -Force | Out-Null }
    $used = $existing | ForEach-Object { [int]$_.Name }
    $n = 1
    while ($used -contains $n) { $n++ }
    New-ItemProperty -Path $key -Name "$n" -Value $entry -PropertyType String -Force | Out-Null
    Write-Host "$($b.Name): da bat." -ForegroundColor Green
}

if (-not $Uninstall) {
    Write-Host ""
    Write-Host "Xong. Tat han Chrome roi mo lai; tien ich tu cai trong vai phut." -ForegroundColor Cyan
    Write-Host "Kiem tra: go chrome://extensions vao thanh dia chi, thay 'GitHub tu dang xuat sau 30 phut' la duoc." -ForegroundColor Cyan
}
