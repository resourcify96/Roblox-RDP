# Windows RDP for Roblox-RDP (Tailscale)

This folder configures **a Windows PC or Windows VPS that you own/control** for private RDP access from Android. It follows the connection flow shown in the supplied video: Tailscale on both devices, then Windows App.

## What this does
- Enables Windows Remote Desktop.
- Requires Network Level Authentication (NLA).
- Adds an inbound TCP 3389 firewall rule limited to Tailscale IPv4 addresses (`100.64.0.0/10`).
- Attempts to install Tailscale with WinGet if it is not already installed.

## On the Windows host
1. Sign in to Windows using an account protected by a strong password.
2. Download this repository, or copy `rdp/Enable-RDP-Tailscale.ps1` to the Windows host.
3. Open PowerShell **as Administrator** and run:
   ```powershell
   Set-ExecutionPolicy -Scope Process Bypass
   .\\Enable-RDP-Tailscale.ps1
   ```
4. Open Tailscale on Windows and sign in to your own tailnet. Complete device approval if prompted.

## On your Android phone
1. Install Tailscale and sign in to the **same tailnet**.
2. Open Tailscale and find the Windows device's Tailscale IPv4 address (usually starts with `100.`).
3. Install/open Microsoft Windows App.
4. Add a PC using that Tailscale IP address. Sign in with the Windows account username and password.

## Important
- This does **not** create a Windows VPS. You need an existing Windows PC/VPS that you own or are authorized to administer.
- Do not expose TCP 3389 to the public internet; this script only permits Tailscale IPv4 peers.
- Do not put passwords, Tailscale auth keys, or other secrets in this public repository.
- GitHub-hosted Actions runners are temporary CI machines, not persistent VPS hosting. This repository does not create an RDP tunnel to those runners.
- The script has not been tested on your specific Windows host. Review it before running; Windows Home may not support hosting incoming Remote Desktop sessions.
