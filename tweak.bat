@echo off
title system tweak - by hex
color 0a
cls

echo.
echo  [ system + rdp tweaker ]
echo  ------------------------
echo.

:: admin check
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo  [!] run as administrator first
    pause & exit /b
)

:: ── visuals ──
echo  [*] killing animations + visual garbage...
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" /v VisualFXSetting /t REG_DWORD /d 2 /f >nul
reg add "HKCU\Control Panel\Desktop" /v MenuShowDelay /t REG_SZ /d "0" /f >nul
reg add "HKCU\Control Panel\Desktop\WindowMetrics" /v MinAnimate /t REG_SZ /d "0" /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v TaskbarAnimations /t REG_DWORD /d 0 /f >nul
reg add "HKCU\Software\Microsoft\Windows\DWM" /v EnableAeroPeek /t REG_DWORD /d 0 /f >nul
echo  [+] done

:: ── rdp udp transport (main focus) ──
echo  [*] enabling rdp udp transport...
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services\Client" /v fClientDisableUDP /t REG_DWORD /d 0 /f >nul
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp" /v fUseUdpPortRedirector /t REG_DWORD /d 1 /f >nul
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp" /v UdpPortNumber /t REG_DWORD /d 3389 /f >nul
echo  [+] done

:: ── udp buffer tuning ──
echo  [*] tuning udp buffers...
reg add "HKLM\SYSTEM\CurrentControlSet\Services\AFD\Parameters" /v DefaultReceiveWindow /t REG_DWORD /d 131072 /f >nul
reg add "HKLM\SYSTEM\CurrentControlSet\Services\AFD\Parameters" /v DefaultSendWindow /t REG_DWORD /d 131072 /f >nul
netsh int udp set global uro=enabled >nul 2>&1
echo  [+] done

:: ── network general ──
echo  [*] tweaking network...
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v TcpNoDelay /t REG_DWORD /d 1 /f >nul
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v TCPAckFrequency /t REG_DWORD /d 1 /f >nul
netsh int tcp set global autotuninglevel=normal >nul
netsh int tcp set global chimney=disabled >nul
echo  [+] done

:: ── power plan ──
echo  [*] setting high performance power plan...
powercfg -setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c >nul
echo  [+] done

:: ── disable useless services ──
echo  [*] disabling useless services...
for %%S in (SysMain WSearch DiagTrack RetailDemo XblGameSave XboxGipSvc XboxNetApiSvc) do (
    sc config "%%S" start= disabled >nul 2>&1
    sc stop "%%S" >nul 2>&1
)
echo  [+] done

:: ── clear caches ──
echo  [*] clearing caches + temp files...
del /q /f /s "%temp%\*" >nul 2>&1
del /q /f /s "C:\Windows\Temp\*" >nul 2>&1
del /q /f /s "C:\Windows\Prefetch\*" >nul 2>&1
ipconfig /flushdns >nul
echo  [+] done

:: ── cpu scheduling ──
echo  [*] optimizing cpu scheduling...
reg add "HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl" /v Win32PrioritySeparation /t REG_DWORD /d 26 /f >nul
echo  [+] done

:: ── rdp keep-alive + compression ──
echo  [*] tuning rdp settings...
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services" /v KeepAliveEnable /t REG_DWORD /d 1 /f >nul
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services" /v KeepAliveInterval /t REG_DWORD /d 1 /f >nul
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services" /v CompressionEnabled /t REG_DWORD /d 1 /f >nul
echo  [+] done

:: ── disable telemetry ──
echo  [*] disabling telemetry...
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection" /v AllowTelemetry /t REG_DWORD /d 0 /f >nul
echo  [+] done

:: ── winsock reset ──
echo  [*] resetting winsock...
netsh winsock reset >nul
netsh int ip reset >nul
echo  [+] done

echo.
echo  [✓] all done. restart your vps for full effect.
echo.
pause
