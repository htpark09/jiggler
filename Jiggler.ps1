# Jiggler.ps1 - 트레이 상주형 화면보호기/절전 방지 앱
# 실행: Jiggler.bat 더블클릭 (콘솔 창 없이 트레이에 아이콘만 뜸)

Add-Type -AssemblyName System.Windows.Forms, System.Drawing

Add-Type @"
using System;
using System.Runtime.InteropServices;
public static class Native {
    [DllImport("user32.dll")]
    public static extern void mouse_event(uint flags, int dx, int dy, uint data, UIntPtr extra);
    [DllImport("kernel32.dll")]
    public static extern uint SetThreadExecutionState(uint esFlags);

    // 마우스 이동은 C# 타이머에서 처리 (PowerShell 이벤트 핸들러에서 돌리면 .NET 예외로 종료되는 경우가 있음)
    static System.Threading.Timer jiggleTimer;
    public static void StartJiggle(int ms) {
        StopJiggle();
        jiggleTimer = new System.Threading.Timer(state => {
            try {
                mouse_event(0x0001, 1, 0, 0, UIntPtr.Zero);
                System.Threading.Thread.Sleep(50);
                mouse_event(0x0001, -1, 0, 0, UIntPtr.Zero);
            } catch { }
        }, null, ms, ms);
    }
    public static void StopJiggle() {
        if (jiggleTimer != null) { jiggleTimer.Dispose(); jiggleTimer = null; }
    }
}
"@

# 스크립트 경로 (이벤트 핸들러 안에서는 $PSCommandPath가 비어서 미리 저장)
$SelfPath = $MyInvocation.MyCommand.Path

# 중복 실행 방지
$mutex = New-Object System.Threading.Mutex($false, "Local\HTJiggler")
if (-not $mutex.WaitOne(0)) {
    [void][System.Windows.Forms.MessageBox]::Show("이미 실행 중입니다. 작업표시줄 ^(숨겨진 아이콘)을 확인하세요.", "Jiggler")
    exit
}

$ES_CONTINUOUS    = [uint32]2147483648          # 0x80000000
$ES_KEEP_AWAKE    = [uint32](2147483648 -bor 3) # CONTINUOUS | SYSTEM | DISPLAY

# --- 트레이 아이콘 ---
$tray = New-Object System.Windows.Forms.NotifyIcon
$tray.Visible = $true

# --- 주기: 마우스 1px 왕복 간격 (실제 입력 이벤트라 유휴 타이머 리셋됨) ---
$script:intervalMs = 60000

# --- 메뉴 ---
$menu       = New-Object System.Windows.Forms.ContextMenuStrip
$toggleItem = $menu.Items.Add("일시정지")
$intervalMenu = New-Object System.Windows.Forms.ToolStripMenuItem("간격")
[void]$menu.Items.Add($intervalMenu)
$lnkItem    = $menu.Items.Add("바탕화면 바로가기 만들기")
[void]$menu.Items.Add((New-Object System.Windows.Forms.ToolStripSeparator))
$exitItem   = $menu.Items.Add("종료")
$tray.ContextMenuStrip = $menu

function Set-State([bool]$on) {
    if ($on) {
        [Native]::StartJiggle($script:intervalMs)
        [void][Native]::SetThreadExecutionState($ES_KEEP_AWAKE)
        $tray.Icon = [System.Drawing.SystemIcons]::Shield
        $toggleItem.Text = "일시정지"
        $tray.Text = "Jiggler: 실행 중 ($($script:intervalMs / 1000)초)"
    } else {
        [Native]::StopJiggle()
        [void][Native]::SetThreadExecutionState($ES_CONTINUOUS)
        $tray.Icon = [System.Drawing.SystemIcons]::Application
        $toggleItem.Text = "다시 시작"
        $tray.Text = "Jiggler: 정지"
    }
    $script:running = $on
}

# 간격 선택 서브메뉴
foreach ($sec in 30, 60, 180, 300) {
    $item = New-Object System.Windows.Forms.ToolStripMenuItem("$sec 초")
    $item.Tag = $sec
    $item.Checked = ($sec -eq 60)
    $item.Add_Click({
        param($s, $e)
        foreach ($i in $intervalMenu.DropDownItems) { $i.Checked = $false }
        $s.Checked = $true
        $script:intervalMs = [int]$s.Tag * 1000
        Set-State $script:running
    })
    [void]$intervalMenu.DropDownItems.Add($item)
}

$toggleItem.Add_Click({ Set-State (-not $script:running) })
$tray.Add_DoubleClick({ Set-State (-not $script:running) })

$lnkItem.Add_Click({
    try {
        $path = Join-Path ([Environment]::GetFolderPath('Desktop')) 'Jiggler.lnk'
        $lnk = (New-Object -ComObject WScript.Shell).CreateShortcut($path)
        $lnk.TargetPath = Join-Path $env:WINDIR "System32\WindowsPowerShell\v1.0\powershell.exe"
        $lnk.Arguments = "-NoProfile -STA -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$SelfPath`""
        $lnk.WorkingDirectory = Split-Path $SelfPath
        $lnk.IconLocation = (Join-Path $env:WINDIR "System32\shell32.dll") + ",15"
        $lnk.Save()
        [void][System.Windows.Forms.MessageBox]::Show("바로가기를 만들었습니다.`n$path", "Jiggler")
    } catch { [void][System.Windows.Forms.MessageBox]::Show($_.Exception.Message, "Jiggler") }
})

$exitItem.Add_Click({
    [Native]::StopJiggle()
    [void][Native]::SetThreadExecutionState($ES_CONTINUOUS)
    $tray.Visible = $false
    $tray.Dispose()
    $mutex.ReleaseMutex()
    [System.Windows.Forms.Application]::Exit()
})

Set-State $true
$tray.ShowBalloonTip(2000, "Jiggler", "트레이에서 실행 중입니다.", "Info")

[System.Windows.Forms.Application]::Run((New-Object System.Windows.Forms.ApplicationContext))
