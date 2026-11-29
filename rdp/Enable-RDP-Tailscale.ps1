#requires -RunAsAdministrator
$ErrorActionPreference = "Stop"

Write-Host "=== Roblox-RDP: Windows + Tailscale setup ===" -ForegroundColor Cyan

$winget = Get-Command winget.exe -ErrorAction SilentlyContinue
if (-not $winget) {
    Write-Host "Install Tailscale from https://tailscale.com/download/windows, then run this script again." -ForegroundColor Yellow
} else {
    $installed = winget list --id Tailscale.Tailscale --exact 2>$null
    if ($LASTEXITCODE -ne 0 -or ($installed -notmatch "Tailscale")) {
        winget install --id Tailscale.Tailscale --exact --silent --accept-package-agreements --accept-source-agreements
    }
}

# Enable Remote Desktop and require Network Level Authentication.
Set-ItemProperty -Path "HKLM:\\SYSTEM\\CurrentControlSet\\Control\\Terminal Server" -Name "fDenyTSConnections" -Value 0
Set-ItemProperty -Path "HKLM:\\SYSTEM\\CurrentControlSet\\Control\\Terminal Server\\WinStations\\RDP-Tcp" -Name "UserAuthentication" -Value 1

# Do not expose RDP to the public internet. Permit only Tailscale IPv4 peers.
Get-NetFirewallRule -DisplayName "Roblox-RDP-Tailscale-TCP" -ErrorAction SilentlyContinue | Remove-NetFirewallRule
New-NetFirewallRule -DisplayName "Roblox-RDP-Tailscale-TCP" -Direction Inbound -Protocol TCP -LocalPort 3389 -RemoteAddress "100.64.0.0/10" -Action Allow -Profile Any | Out-Null

# Disable the broad built-in RDP rules so the scoped Tailscale-only rule is used.
Get-NetFirewallRule -DisplayGroup "Remote Desktop" -ErrorAction SilentlyContinue | Disable-NetFirewallRule | Out-Null

Write-Host ""
Write-Host "Setup complete. Next:" -ForegroundColor Green
Write-Host "1. Open Tailscale on this Windows PC and sign in to your own tailnet."
Write-Host "2. On your Android phone, install Tailscale and sign in to the SAME tailnet."
Write-Host "3. Install/open Windows App (Remote Desktop) on Android."
Write-Host "4. Add the Windows PC using its Tailscale 100.x address and your Windows account."
Write-Host "5. Use a strong Windows account password. Never share it or publish it in GitHub."
Write-Host ""
Write-Warning "This configures a Windows PC/VPS you own. It does not create a VPS or make GitHub Actions runners persistent."
