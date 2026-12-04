# Jiggler

Windows 트레이에 상주하면서 화면보호기·화면 꺼짐·절전을 막는 PowerShell 앱입니다.

- 주기마다 마우스를 1px 움직였다 되돌립니다 (`mouse_event` — 실제 입력으로 인식돼 유휴 타이머가 리셋됨)
- `SetThreadExecutionState`로 디스플레이/시스템 절전도 함께 차단
- 트레이 우클릭: 일시정지/재시작, 간격(30초·1분·3분·5분), 바탕화면 바로가기 만들기, 종료 — 아이콘 더블클릭으로도 토글
- 중복 실행 방지

요구사항: Windows 10/11 기본 PowerShell 5.1 (추가 설치 없음)

## 설치 A — 복사 → 붙여넣기 (다운로드 막힌 PC, 처음 한 번)

1. 깃헙에서 `Jiggler.ps1` 열기 → **Copy raw file**
2. PowerShell에서

   ```powershell
   cd $env:USERPROFILE\Documents
   (Get-Clipboard -Raw).TrimStart([char]0xFEFF) | Set-Content -Path .\Jiggler.ps1 -Encoding UTF8
   powershell -STA -ExecutionPolicy Bypass -File .\Jiggler.ps1
   ```

3. 트레이 아이콘 우클릭 → **[바탕화면 바로가기 만들기]**
   → 이후로는 바탕화면 `Jiggler` 아이콘 더블클릭으로 실행 (검은 PowerShell 창 없이 트레이에만 뜸)

## 설치 B — GitHub에서 바로 (raw 접근 되는 PC)

PowerShell을 열고:

```powershell
irm https://raw.githubusercontent.com/htpark09/jiggler/main/install.ps1 | iex
```

부팅 시 자동 실행까지 등록하려면:

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/htpark09/jiggler/main/install.ps1))) -Startup
```

`%LOCALAPPDATA%\Jiggler`에 받아서 콘솔 창 없이 실행합니다.

## 제거

```powershell
irm https://raw.githubusercontent.com/htpark09/jiggler/main/uninstall.ps1 | iex
```

## 수동 실행

레포를 받은 뒤 `Jiggler.bat` 더블클릭.

```powershell
git clone https://github.com/htpark09/jiggler.git
cd jiggler
.\Jiggler.bat
```

## 참고

- `Jiggler.ps1`은 한글 메뉴 때문에 **UTF-8 with BOM**으로 저장돼 있습니다. 편집기에서 BOM 없이 저장하면 PowerShell 5.1에서 한글이 깨집니다.
- 그룹정책(GPO)으로 화면 잠금을 강제하는 회사 PC에서는 동작하지 않거나 보안 규정에 저촉될 수 있습니다.
