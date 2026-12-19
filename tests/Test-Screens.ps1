# Opens the screens of Dex-Tweaks.bat on simulated data and presses their keys.
#   powershell -NoProfile -ExecutionPolicy Bypass -File tests\Test-Screens.ps1
# Nothing real is read or written by the engine: every run gets its own temporary
# folder (DEX_TEST_ROOT) and machine file (DEX_MOCK_FILE), and a process that
# does not finish is stopped. Exit code 0 = every case passed.
param([string]$Bat = (Join-Path (Split-Path $PSScriptRoot -Parent) 'Dex-Tweaks.bat'), [string[]]$Only = '*', [int]$Parallel = 6, [int]$TimeoutSec = 150)
$ErrorActionPreference = 'Stop'
$Root = Join-Path ([IO.Path]::GetTempPath()) ('DexScreens_' + [Guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($Root)

# ---- simulated machine ----------------------------------------------------------
$g = '{11111111-1111-1111-1111-111111111111}'
$inv = @{
    services = @(@{ name = 'DiagTrack'; display = 'Test telemetry'; desc = 'Sends data'; state = 'Running'; mode = 'Automatic'; company = 'Microsoft Corporation'; path = ''; needs = @(); usedby = @(); shared = $false; mem = 5; cpu = 1 },
        @{ name = 'WinDefend'; display = 'Test defender'; desc = 'Protects'; state = 'Running'; mode = 'Automatic'; company = 'Microsoft Corporation'; path = ''; needs = @(); usedby = @(); shared = $false; mem = 90; cpu = 1 },
        @{ name = 'RtkAudio'; display = 'Realtek Test Audio'; desc = 'Jack detection'; state = 'Running'; mode = 'Automatic'; company = 'Realtek'; path = ''; needs = @(); usedby = @(); shared = $false; mem = 9; cpu = 1 })
    processes = @(@{ name = 'acme'; id = 999999; start = '1'; company = 'Acme'; mem = 9; window = $true })
    adapters = @(@{ name = 'LAN'; desc = 'Test NIC'; guid = $g; sub = '0001'; state = 'Up'; speed = '1 Gbps'; wifi = $false; driver = '1.0'; date = '2026-01-01'; maker = 'Test' })
    ('props:' + $g) = @(@{ key = '*InterruptModeration'; name = 'Interrupt Moderation'; value = '1'; show = 'Enabled'; def = '1'; valid = @('0', '1'); texts = @('Disabled', 'Enabled'); min = ''; max = ''; step = '' })
    irq = @(@{ id = 'PCI\VEN_1&DEV_1\1'; name = 'Test GPU'; cls = 'Display'; sup = 3; max = 1 })
    cores = @('0|3|0', '0|12|0'); gpus = @(@{ sub = '0000'; name = 'Radeon Test'; version = '1'; date = ''; match = 'PCI\VEN_1002&DEV_1' }, @{ sub = '0001'; name = 'GeForce Test'; version = '1'; date = ''; match = 'PCI\VEN_10DE&DEV_1' })
    endpoints = @(@{ flow = 'Render'; id = '{a}'; name = 'Speakers'; dev = 'Test'; fx = $true }); audiodev = @(@{ sub = '0000'; name = 'Realtek Test'; maker = 'Realtek'; version = '6.0'; date = '2026-01-01'; match = 'HDAUDIO\X' })
    usb = @(@{ id = 'USB\VID_1\1'; name = 'Mouse' })
    drivers = @(@{ name = 'Test GPU'; cls = 'DISPLAY'; maker = 'Test'; version = '1.0'; date = '2026-01-01'; signed = $true; signer = 'x'; inf = 'oem1.inf'; id = 'PCI\1'; problem = 0 }); problems = @(@{ name = 'Broken thing'; id = 'PCI\2'; code = 28 })
    startup = @(@{ t = 'reg'; p = 'HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run'; n = 'Acme'; name = 'Acme'; from = 'Your user'; cmd = 'C:\acme.exe' })
    samples = @(1..60 | ForEach-Object { @{ cpu = 3; dpc = 0.1; isr = 0.1; dpcs = 1000; ints = 9000; ctx = 5000; queue = 0; freemb = 4000; disk = 1 } })
    'game:cs2' = 'C:\G\cs2.exe'; 'game:minecraft' = 'C:\G\javaw.exe'; shader = @(@{ name = 'Test'; run = ''; dirs = @('@CACHE@') })
}
$usbKey = 'reg|hklm\system\currentcontrolset\enum\usb\vid_1\1\device parameters|allowidleirpind3'
$imKey = 'reg|hklm\system\currentcontrolset\control\class\{4d36e972-e325-11ce-bfc1-08002be10318}\0001|*interruptmoderation'
$state = @{
    'svc||diagtrack' = @{ s = 'present'; k = 'Start'; d = 'Automatic'; x = 'Running' }; 'svc||windefend' = @{ s = 'present'; k = 'Start'; d = 'Automatic'; x = 'Running' }
    'svc||rtkaudio' = @{ s = 'present'; k = 'Start'; d = 'Automatic'; x = 'Running' }; 'svc||wuauserv' = @{ s = 'present'; k = 'Start'; d = 'Disabled'; x = 'Stopped' }
    $usbKey = @{ s = 'present'; k = 'DWord'; d = '1' }; $imKey = @{ s = 'present'; k = 'String'; d = '1' }
    'power||' = @{ s = 'present'; k = 'Guid'; d = 'aaaaaaaa-0000-0000-0000-000000000000' }
}

# ---- cases: screen, keys, text that must appear, text that must not ------------------
# E answers one "press any key"; every other text is typed and followed by Enter.
# The keys come from a file because cmd loses lines that come through a pipe.
$done = 'Result: Applied'
$cases = @(
    @('menu', @('0'), 'Dex', ''), @('menu', @('zz', '1'), 'Choose an option', ''), @('C', @('4', '0'), 'MPO', ''), @('D', @('4', '0'), 'Adapter Tuning', ''), @('HardwareMenu', @('d', '0'), 'Driver Center', ''),
    @('AdvancedMenu', @('9', '0'), 'DPC', ''), @('PrivacyMenu', @('8', '0'), 'Hosts file', ''), @('HealthCenter', @('6', '0'), 'Repair Center', ''), @('PerformanceToolkit', @('1', '0'), 'Acme', ''),
    @('ISelectMode', @('3', '0'), 'Telemetry', ''), @('GlobalSearch', @('driver', 'drv', '0'), 'Broken thing', ''), @('GlobalSearch', @('mpo', 'gpu', '0'), 'Multiplane', ''),
    @('ServiceAuditor', @('1', '1', '1', 'y', 'E', 'u', '1', 'E', '0'), 'Restored', ''), @('ServiceAuditor', @('1', '1', '1', 'n', 'E'), 'Nothing was changed', $done),
    @('ServiceAuditor', @('11', '1', 'E'), 'Protected', ''), @('ServiceAuditor', @('99', 'E'), 'Invalid selection', ''), @('ServiceAuditor', @('&calc', 'E'), 'Invalid selection', ''), @('ProcessAuditor', @('1', 'n', '0'), 'acme', 'acme ended'), @('ProcessAuditor', @('1', 'y', 'E', '0'), 'acme ended', ''),
    @('AdapterTuning', @('1', 'l', 'y', 'y', 'E', '0'), $done, ''), @('AdapterTuning', @('1', '1', '9', 'E', '0'), 'Invalid selection', $done), @('AdapterTuning', @('1', '1', '1', 'y', 'E', '0'), $done, ''), @('AdapterTuning', @('5', 'E', '0'), 'Invalid selection', ''),
    @('DisplayLab', @('7', 'y', 'y', 'E', '0'), 'waiting for restart', ''), @('DisplayLab', @('7', 'n', 'E', '0'), 'Nothing was changed', $done), @('DisplayLab', @('99', '0'), 'Invalid', $done), @('ShaderCache', @('1', 'n', '0'), 'Test', 'freed'), @('ShaderCache', @('1', 'y', 'E', '0'), 'freed', ''),
    @('NVIDIAGPU', @('2', 'y', 'y', 'E', '0'), 'waiting for restart', ''), @('NVIDIAGPU', @('3', 'E', '0'), 'Already configured', ''),
    @('AudioOptimization', @('1', 'E', '0'), 'Realtek Test', ''), @('AudioOptimization', @('3', '1', 'y', 'y', 'E', '0', '0'), $done, ''), @('AudioOptimization', @('5', '1', 'n', 'E', '0', '0'), 'Realtek Test Audio', $done), @('AudioOptimization', @('2', 'E', '0'), 'Not compatible', ''),
    @('USBOptimization', @('y', 'E', '0'), $done, ''), @('DriverCenter', @('1', 'E', '7', 'E', '0'), 'Report', ''), @('DriverCenter', @('8', '0', '0'), 'never downloads', ''),
    @('LatencyCenter', @('1', 'E', '2', 'E', '3', 'E', '4', 'E', '5', 'E', '0'), 'NORMAL VARIATION', ''), @('LatencyCenter', @('4', 'E', '0'), 'first', ''),
    @('InterruptSchedulingLab', @('1', '3', 'y', 'y', 'E', '0', '0'), 'waiting for restart', ''), @('InterruptSchedulingLab', @('1', '5', '9', 'E', '0', '0'), 'Choose a core', $done), @('InterruptSchedulingLab', @('1', '5', '1', 'y', 'y', 'E', '0', '0'), 'waiting for restart', ''), @('InterruptSchedulingLab', @('r', 'E', '0'), 'No Interrupt Lab snapshot', ''),
    @('Boosters', @('2', '1', 'y', 'E', '3', 'E', '6', 'E', '0', '0'), 'Anticheat', ''), @('Boosters', @('1', 'E', '0'), 'was not found', ''), @('Boosters', @('7', 'E', '0'), 'was not found', ''), @('Boosters', @('3', '4', 'E', '0', '0'), 'Minecraft', ''),
    @('StartupManager', @('1', 'y', 'E', 'l', 'E', '0'), 'Do not start with Windows', ''), @('StartupManager', @('7', 'E', '0'), 'Invalid selection', ''),
    @('DnsHosts', @('1', '1', '3', 'y', 'E', '0', '0'), $done, ''), @('DnsHosts', @('1', '1', '5', '1.2.3', 'E', '0', '0'), 'Not a valid address', $done), @('DnsHosts', @('2', 'a', 'ads.example.com', 'y', 'E', '1', 'y', 'E', '0', '0'), 'Unblock', ''), @('DnsHosts', @('2', 'a', 'windowsupdate.com', 'E', '0', '0'), 'need this domain', $done),
    @('RepairCenter', @('1', '1', 'y', 'E', '0', '0'), $done, ''), @('RepairCenter', @('2', '2', 'n', '0', '0'), 'Synchronize now', ''), @('RepairCenter', @('2', '2', 'y', 'E', '0', '0'), 'Result', ''), @('RepairCenter', @('3', '1', '0', '0'), 'Restart Explorer', $done), @('RepairCenter', @('4', '0', '5', '0', '6', '0', '0'), 'Visual', ''),
    @('BenchmarkCenter', @('1', 'E', '2', 'E', '3', 'E', '4', 'E', '6', 'E', '0'), 'cannot measure a game', ''), @('UndoCenter', @(''), 'Undo a change', ''), @('DeviceControl', @('0'), 'Optional Devices', ''),
    # The fifth field is the Windows build to simulate (19045 = Windows 10 22H2).
    @('menu', @('1', '0'), 'Windows 10', '', '19045'), @('DisplayLab', @('5', 'E', '0'), 'only in Windows 11', $done, '19045'), @('DisplayLab', @('1', 'y', 'y', 'E', '0'), 'waiting for restart', '', '19045'), @('DisplayLab', @('5', 'y', 'y', 'E', '0'), $done, '', '22631'),
    @('ServiceAuditor', @('1', '1', '1', 'y', 'E', '0'), $done, '', '19045'), @('StartupManager', @('1', 'y', 'E', '0'), $done, '', '19045'), @('RepairCenter', @('1', '1', 'y', 'E', '0', '0'), $done, '', '19045')
)
$cases = @($cases | Where-Object { $n = $_[0]; @($Only | Where-Object { $n -like $_ }).Count })

# ---- static check: every key on a screen has a handler ----------------------------------
$fail = 0
$lines = [IO.File]::ReadAllLines($Bat); $end = [array]::IndexOf($lines, '#DEX-ENGINE-BEGIN'); if ($end -lt 0) { $end = $lines.Count }
$blocks = [ordered]@{}; $cur = ''
for ($i = 0; $i -lt $end; $i++) { if ($lines[$i] -match '^:([A-Za-z_]\w*)\s*$') { $cur = $matches[1]; $blocks[$cur] = New-Object Collections.Generic.List[string] } elseif ($cur) { $blocks[$cur].Add($lines[$i]) } }
$screens = 0
foreach ($n in $blocks.Keys) {
    $t = $blocks[$n] -join "`n"
    if ($t -notmatch 'call :DexRow ' -or $t -notmatch 'call :DexFooter') { continue }
    $screens++
    $keys = @([regex]::Matches($t, '(?m)call :DexRow (\w+) ') | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique)
    $choice = [regex]::Match($t, 'call :DexChoice "([0-9A-Z]+)"').Groups[1].Value
    foreach ($k in $keys) { if ($t -notmatch ('(?i)"!\w+!"=="' + $k + '"') -and -not $choice.Contains($k.ToUpper())) { $fail++; Write-Host ('FAIL key without handler: ' + $n + ' [' + $k + ']') } }
}
Write-Host ('Static check: ' + $screens + ' screens')

# ---- run ------------------------------------------------------------------------------------
function Start-Case($C, [int]$N) {
    $d = Join-Path $Root ([string]$N); $cache = Join-Path $d 'cache'; [void][IO.Directory]::CreateDirectory($cache); [IO.File]::WriteAllText((Join-Path $cache 'a.bin'), 'x' * 2000)
    $m = Join-Path $d 'mock.json'
    [IO.File]::WriteAllText($m, (ConvertTo-Json @{ state = $state; inv = $inv } -Depth 8).Replace('@CACHE@', $cache.Replace('\', '\\')))
    # The end returns to a menu with 0 and closes with X.
    $in = (@($C[1]) + @('0', '0', '0', 'x', 'x', 'x') | ForEach-Object { if ($_ -ceq 'E') { 'E' } else { $_ + "`r`n" } }) -join ''
    $keys = Join-Path $d 'keys.txt'; [IO.File]::WriteAllText($keys, $in)
    $p = New-Object Diagnostics.ProcessStartInfo
    $p.FileName = $env:ComSpec; $p.Arguments = '/d /c ""' + $Bat + '" --screen-test ' + $C[0] + ' <"' + $keys + '""'
    $p.UseShellExecute = $false; $p.CreateNoWindow = $true; $p.RedirectStandardOutput = $true; $p.RedirectStandardError = $true
    $p.EnvironmentVariables['DEX_TEST_ROOT'] = $d; $p.EnvironmentVariables['DEX_MOCK_FILE'] = $m
    if ($C.Count -gt 4) { $p.EnvironmentVariables['DEX_TEST_BUILD'] = $C[4] }
    $proc = [Diagnostics.Process]::Start($p)
    $o = $proc.StandardOutput.ReadToEndAsync(); $e = $proc.StandardError.ReadToEndAsync()
    return [pscustomobject]@{ c = $C; n = $N; p = $proc; o = $o; e = $e; t = [DateTime]::UtcNow }
}
$queue = New-Object Collections.Queue; $i = 0; foreach ($c in $cases) { $queue.Enqueue(@($i, $c)); $i++ }
$run = @(); $ok = 0
try {
    while ($queue.Count -or $run.Count) {
        while ($queue.Count -and $run.Count -lt $Parallel) { $q = $queue.Dequeue(); $run += Start-Case $q[1] $q[0] }
        Start-Sleep -Milliseconds 150
        foreach ($r in @($run)) {
            $why = ''
            if (-not $r.p.HasExited) {
                if (([DateTime]::UtcNow - $r.t).TotalSeconds -lt $TimeoutSec) { continue }
                $why = 'did not finish'; & "$env:SystemRoot\System32\taskkill.exe" /PID $r.p.Id /T /F 2>&1 | Out-Null
            }
            $run = @($run | Where-Object { $_.n -ne $r.n })
            $txt = [string]$r.o.Result; $err = [string]$r.e.Result
            if (-not $why) {
                if ($r.c[2] -and $txt.IndexOf($r.c[2], [StringComparison]::OrdinalIgnoreCase) -lt 0) { $why = 'text not shown: ' + $r.c[2] }
                elseif ($r.c[3] -and $txt.IndexOf($r.c[3], [StringComparison]::OrdinalIgnoreCase) -ge 0) { $why = 'text must not be shown: ' + $r.c[3] }
                elseif ($txt -match 'Engine stopped|ScriptStackTrace|em <ScriptBlock>|at <ScriptBlock>') { $why = 'engine error' }
                elseif ($err.Trim()) { $why = 'error output: ' + ($err.Trim() -split "`n")[0] }
            }
            $name = $r.c[0] + ' [' + (@($r.c[1]) -join ' ') + ']' + $(if ($r.c.Count -gt 4) { ' build ' + $r.c[4] })
            if ($why) { $fail++; Write-Host ('FAIL ' + $name + ' - ' + $why); [IO.File]::WriteAllText((Join-Path ([IO.Path]::GetTempPath()) ('dex_screen_fail_' + $r.n + '.txt')), $txt + "`n---`n" + $err) } else { $ok++ }
        }
    }
} finally { foreach ($r in $run) { if (-not $r.p.HasExited) { & "$env:SystemRoot\System32\taskkill.exe" /PID $r.p.Id /T /F 2>&1 | Out-Null } }; [IO.Directory]::Delete($Root, $true) }
Write-Host ('Screen tests: {0} passed, {1} failed' -f $ok, $fail)
exit $(if ($fail) { 1 } else { 0 })
