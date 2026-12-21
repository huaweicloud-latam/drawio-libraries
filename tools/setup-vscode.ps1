<#
.SYNOPSIS
setup-vscode.ps1 - set up the editor side of the Huawei Cloud draw.io
workflow ON THIS MACHINE (user level): VS Code, the Draw.io Integration
extension, and the draw.io libraries in your user settings.

.DESCRIPTION
PowerShell twin of tools/setup-vscode.sh (same steps, same contracts) -
this is the one to run on Windows 11. Run it on the machine where you
edit diagrams (your laptop/desktop - NOT the SSH server). It asks for up
to three steps and skips whatever is already in place:
  1. VS Code             - detected via its CLI or extensions dir; if
                           missing you are OFFERED an install (winget on
                           Windows 11, snap/.deb/.rpm on Linux)
  2. Draw.io Integration - detected via every VS Code-family CLI and the
                           extensions dirs; if missing you are OFFERED
                           `code --install-extension hediet.vscode-drawio`
  3. shapes + config     - the libraries installed to a path you choose
                           (default ~\.drawio-shapes) and wired into your
                           VS Code USER settings (absolute paths), so
                           they appear in every window - including
                           Remote-SSH workspaces on other machines

Everything is per-user: no project files are touched, and re-running is
version-aware and idempotent - it updates the shapes when a newer
release exists and leaves the settings alone (the paths never change).

Your settings.json is backed up to settings.json.hwc-backup-<timestamp>
before it is modified. VS Code user settings are JSONC; the rewrite
normalizes formatting, so keep the backup if yours had comments.

.EXAMPLE
irm https://raw.githubusercontent.com/wallacelw/drawio-libraries/main/tools/setup-vscode.ps1 | iex

.EXAMPLE
powershell -ExecutionPolicy Bypass -File setup-vscode.ps1
powershell -ExecutionPolicy Bypass -File setup-vscode.ps1 -ShapesDir C:\shapes
powershell -ExecutionPolicy Bypass -File setup-vscode.ps1 -Ref v4.0.0
powershell -ExecutionPolicy Bypass -File setup-vscode.ps1 -Yes

Linux / macOS (bash): use the twin tools/setup-vscode.sh instead.
#>
[CmdletBinding()]
param(
    [string]$Ref = '',
    [Alias('Dir')]
    [string]$ShapesDir = '',
    [switch]$Yes,
    [switch]$Help
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$PSNativeCommandUseErrorActionPreference = $false
try { [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072 } catch { }

$Repo = 'wallacelw/drawio-libraries'
$ExtId = 'hediet.vscode-drawio'
$Market = 'https://marketplace.visualstudio.com/items?itemName=hediet.vscode-drawio'
$VscodeDl = 'https://code.visualstudio.com/download'
$Key = 'hediet.vscode-drawio.customLibraries'
$Ours = 'hwc-'
$Line = 42

# --- terminal output -----------------------------------------------------------

function Write-Hdr([string]$Text) { Write-Host $Text -ForegroundColor White }
function Write-Sub([string]$Text) { Write-Host $Text -ForegroundColor DarkGray }
function Write-Ok([string]$Text)  { Write-Host "OK: $Text" -ForegroundColor Green }

function Show-Line([string]$Label) {
    $l = "  $Label "
    $pad = '.' * [Math]::Max(0, $Line - $l.Length)
    Write-Host -NoNewline "$l$pad "
}
function Complete-Line([string]$Text) { Write-Host $Text }

function Write-Die([string]$Message) {
    Write-Host "setup-vscode.ps1: $Message" -ForegroundColor Red
    exit 2
}

function Confirm-Action([string]$Question) {
    if ($Yes) { return $true }
    Write-Host -NoNewline "$Question [Y/n] "
    # ReadLine (not Read-Host): it returns '' for an empty line but $null
    # at EOF, so a run without a terminal can never auto-accept.
    $line = $null
    try { $line = [Console]::In.ReadLine() } catch { }
    if ($null -eq $line) {
        Write-Host "no (no terminal available - use -Yes to skip prompts)"
        return $false
    }
    return ($line.Trim() -notmatch '^(?i:n|no)$')
}

function Ask-Value([string]$Question, [string]$Default) {
    if ($Yes) { return $Default }
    try { $ans = Read-Host "$Question [$Default]" } catch { return $Default }
    if ([string]::IsNullOrWhiteSpace($ans)) { return $Default }
    return $ans.Trim()
}

function Write-Usage {
    Write-Host @'
setup-vscode.ps1 - set up VS Code + the Draw.io Integration extension +
the Huawei Cloud draw.io libraries, on THIS machine (user level).

Run it where you edit diagrams (your laptop/desktop). It asks for up to
three steps and skips whatever is already in place:
  1. VS Code (offered via winget / snap / package if missing)
  2. the Draw.io Integration extension (offered via the VS Code CLI)
  3. the shapes package (path of your choice, default ~\.drawio-shapes)
     wired into your VS Code user settings (absolute paths)

User settings apply to every window, including Remote-SSH workspaces.
Your settings.json is backed up before it is modified. Re-running is
version-aware and idempotent.

Usage:
  powershell -ExecutionPolicy Bypass -File setup-vscode.ps1
  powershell -ExecutionPolicy Bypass -File setup-vscode.ps1 -ShapesDir C:\shapes
  powershell -ExecutionPolicy Bypass -File setup-vscode.ps1 -Ref v4.0.0
  powershell -ExecutionPolicy Bypass -File setup-vscode.ps1 -Yes

  # or straight from the web (Windows PowerShell / pwsh):
  irm https://raw.githubusercontent.com/wallacelw/drawio-libraries/main/tools/setup-vscode.ps1 | iex

Linux / macOS (bash): use the twin tools/setup-vscode.sh instead.
'@
}

# --- small file helpers ----------------------------------------------------------

function Write-TextFile([string]$Path, [string]$Content) {
    [System.IO.File]::WriteAllText($Path, $Content, (New-Object System.Text.UTF8Encoding($false)))
}

function Get-PkgCounts([string]$Root) {
    if (-not (Test-Path -LiteralPath $Root)) { return '0 libraries, 0 icons, 0 groups' }
    $libs = @(Get-ChildItem -LiteralPath (Join-Path $Root 'libraries') -Filter '*.xml' -ErrorAction SilentlyContinue).Count
    $icons = @(Get-ChildItem -LiteralPath (Join-Path $Root 'icons') -Recurse -File -ErrorAction SilentlyContinue).Count
    $groups = @(Get-ChildItem -LiteralPath (Join-Path $Root 'groups') -Filter '*.xml' -ErrorAction SilentlyContinue).Count
    "$libs libraries, $icons icons, $groups groups"
}

# --- agent-doc template (package README) ------------------------------------------
# The package README is a reviewable file in the repository
# (agents/README.md); the installer copies it verbatim: from the release
# tarball when one is fetched, else from raw.githubusercontent.com at
# the pinned ref, else from main (with a warning that the docs may be
# newer than the package).

$script:TplFromMain = $false

function Get-ReadmeTpl {
    # 1. the release tarball (extracted during staging)
    if ($rootDir -and (Test-Path -LiteralPath (Join-Path $Tmp "$rootDir/agents/README.md") -PathType Leaf)) {
        return (Join-Path $Tmp "$rootDir/agents/README.md")
    }
    # 2. raw.githubusercontent at the pinned ref, 3. at main (warned once)
    $refEnc = $Ref -replace '/', '%2F'
    foreach ($src in @($refEnc, 'main')) {
        if ($src -eq 'main' -and -not $script:TplFromMain) {
            $script:TplFromMain = $true
            Write-Sub "  note: agent docs fetched from main - they may be newer than package @ $Ref"
        }
        $dest = Join-Path $Tmp 'tpl-README.md'
        try { Invoke-WebRequest -Uri "https://raw.githubusercontent.com/$Repo/$src/agents/README.md" -OutFile $dest -UseBasicParsing }
        catch { continue }
        $text = [System.IO.File]::ReadAllText($dest)
        if (-not [string]::IsNullOrWhiteSpace($text) -and $text.StartsWith('#')) { return $dest }
    }
    return $null
}

# --- sha256 manifest (portable: forward slashes, sorted by path) ------------------

function New-ShaManifest([string]$Root) {
    $paths = @()
    foreach ($d in 'libraries', 'icons', 'groups') {
        $base = Join-Path $Root $d
        if (Test-Path -LiteralPath $base) {
            $paths += @(Get-ChildItem -LiteralPath $base -Recurse -File | ForEach-Object {
                $_.FullName.Substring($Root.Length + 1) -replace '\\', '/'
            })
        }
    }
    $paths += 'README.md'
    $lines = [string[]]($paths | ForEach-Object {
        (Get-FileHash -Algorithm SHA256 -Path (Join-Path $Root $_)).Hash.ToLower() + '  ' + $_
    })
    # ordinal (byte) sort of the path column = LC_ALL=C sort in the bash twins
    $keys = [string[]]($lines | ForEach-Object { ($_ -split '  ', 2)[1] })
    [Array]::Sort($keys, $lines, [StringComparer]::Ordinal)
    ($lines -join "`n") + "`n"
}

function Get-ManifestPaths([string]$ManifestPath) {
    if (-not (Test-Path -LiteralPath $ManifestPath -PathType Leaf)) { return @() }
    $out = @()
    foreach ($line in [System.IO.File]::ReadAllLines($ManifestPath)) {
        if ($line -match '^[0-9a-f]{64}  (.+)$') { $out += $Matches[1] }
    }
    $out
}

# Verify every file in a manifest: returns Modified / Missing path lists.
function Test-ShaManifest([string]$Root, [string]$ManifestPath) {
    $modified = @(); $missing = @()
    foreach ($line in [System.IO.File]::ReadAllLines($ManifestPath)) {
        if ($line -match '^([0-9a-f]{64})  (.+)$') {
            $h = $Matches[1]; $p = $Matches[2]
            $full = Join-Path $Root $p
            if (-not (Test-Path -LiteralPath $full -PathType Leaf)) { $missing += $p; continue }
            if ((Get-FileHash -Algorithm SHA256 -Path $full).Hash.ToLower() -ne $h) { $modified += $p }
        }
    }
    [pscustomobject]@{ Modified = $modified; Missing = $missing }
}

# --- JSONC-tolerant settings handling (VS Code settings.json is JSONC) ------------

function Remove-JsoncComments([string]$Text) {
    $sb = New-Object System.Text.StringBuilder
    $inStr = $false
    $i = 0; $n = $Text.Length
    while ($i -lt $n) {
        $c = $Text[$i]
        if ($inStr) {
            [void]$sb.Append([string]$c)
            if ($c -eq '\' -and ($i + 1) -lt $n) { [void]$sb.Append([string]$Text[$i + 1]); $i += 2; continue }
            if ($c -eq '"') { $inStr = $false }
            $i++
        }
        elseif ($c -eq '"') { $inStr = $true; [void]$sb.Append([string]$c); $i++ }
        elseif ($c -eq '/' -and ($i + 1) -lt $n -and $Text[$i + 1] -eq '/') {
            $j = $Text.IndexOf("`n", $i)
            if ($j -lt 0) { $i = $n } else { $i = $j }
        }
        elseif ($c -eq '/' -and ($i + 1) -lt $n -and $Text[$i + 1] -eq '*') {
            $j = $Text.IndexOf('*/', $i + 2)
            if ($j -lt 0) { $i = $n } else { $i = $j + 2 }
        }
        else { [void]$sb.Append([string]$c); $i++ }
    }
    $sb.ToString()
}

function Remove-JsoncTrailingCommas([string]$Text) {
    # VS Code tolerates trailing commas in settings.json; ConvertFrom-Json
    # does not. Drop commas followed only by whitespace up to a closing
    # brace or bracket (never inside a string literal).
    $sb = New-Object System.Text.StringBuilder
    $inStr = $false
    $i = 0; $n = $Text.Length
    while ($i -lt $n) {
        $c = $Text[$i]
        if ($inStr) {
            [void]$sb.Append([string]$c)
            if ($c -eq '\' -and ($i + 1) -lt $n) { [void]$sb.Append([string]$Text[$i + 1]); $i += 2; continue }
            if ($c -eq '"') { $inStr = $false }
            $i++
        }
        elseif ($c -eq '"') { $inStr = $true; [void]$sb.Append([string]$c); $i++ }
        elseif ($c -eq ',') {
            $j = $i + 1
            while ($j -lt $n -and ($Text[$j] -eq ' ' -or $Text[$j] -eq "`t" -or $Text[$j] -eq "`r" -or $Text[$j] -eq "`n")) { $j++ }
            if ($j -lt $n -and ($Text[$j] -eq '}' -or $Text[$j] -eq ']')) { $i++ }
            else { [void]$sb.Append(','); $i++ }
        }
        else { [void]$sb.Append([string]$c); $i++ }
    }
    $sb.ToString()
}

function ConvertFrom-Jsonc([string]$Path) {
    # $null when missing or unparsable (caller distinguishes via Test-Path)
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return $null }
    $text = [System.IO.File]::ReadAllText($Path)
    $clean = Remove-JsoncTrailingCommas (Remove-JsoncComments $text)
    try { return ConvertFrom-Json $clean } catch { return $null }
}

# The library entries we wire. All libraries share ONE entryId: the
# extension groups custom libraries by entryId, so More Shapes shows a
# single checkbox ("hwc-shapes") that enables every library at once.
# The prefix keeps our entries recognizable for refreshes.
function Get-LibraryEntries([string]$ShapesRoot, [string]$NativeRoot) {
    $entries = @()
    $libs = @(Get-ChildItem -LiteralPath (Join-Path $ShapesRoot 'libraries') -Filter '*.xml' -ErrorAction SilentlyContinue | Sort-Object Name)
    foreach ($lib in $libs) {
        $entries += [pscustomobject]@{
            entryId = 'hwc-shapes'
            libName = $lib.BaseName
            file    = $NativeRoot.TrimEnd('/') + '/libraries/' + $lib.Name
        }
    }
    if ($entries.Count -eq 0) { Write-Die "no libraries found in $ShapesRoot" }
    $entries
}

# Ours: entryId carries our prefix (any path - the user may have moved
# the shapes), or the file points into this install's libraries/.
function Test-IsOursEntry($Entry, [string]$NativeRoot) {
    if ($null -eq $Entry -or $Entry -isnot [pscustomobject]) { return $false }
    $eid = $Entry.PSObject.Properties['entryId']
    if ($eid -and "$($eid.Value)".StartsWith($Ours)) { return $true }
    $f = $Entry.PSObject.Properties['file']
    return ($f -and "$($f.Value)".StartsWith($NativeRoot.TrimEnd('/') + '/libraries/'))
}

# --- platform --------------------------------------------------------------------

if ($IsWindows -or $env:OS -eq 'Windows_NT') { $Platform = 'windows' }
elseif ($IsMacOS) { $Platform = 'macos' }
else {
    $Platform = 'linux'
    if (Test-Path '/proc/version') {
        if ((Get-Content '/proc/version' -Raw) -match 'microsoft') { $Platform = 'wsl' }
    }
}

$Tmp = Join-Path ([System.IO.Path]::GetTempPath()) ('hwc-setup-' + [System.IO.Path]::GetRandomFileName())
New-Item -ItemType Directory -Path $Tmp -Force | Out-Null

# --- user settings path per editor variant ---------------------------------------
# $Variant = code | code-insiders | codium | cursor
function Get-SettingsPath([string]$Variant) {
    switch ($Platform) {
        'windows' { $base = if ($env:APPDATA) { $env:APPDATA } else { Join-Path $HOME 'AppData\Roaming' } }
        'macos'   { $base = Join-Path $HOME 'Library/Application Support' }
        default   { $base = Join-Path $HOME '.config' }
    }
    $sub = switch ($Variant) {
        'code'          { 'Code/User/settings.json' }
        'code-insiders' { 'Code - Insiders/User/settings.json' }
        'codium'        { 'VSCodium/User/settings.json' }
        'cursor'        { 'Cursor/User/settings.json' }
    }
    Join-Path $base $sub
}

# extensions dir per editor variant (detection without a CLI)
function Get-ExtensionsDir([string]$Variant) {
    $name = switch ($Variant) {
        'code'          { '.vscode' }
        'code-insiders' { '.vscode-insiders' }
        'codium'        { '.vscode-oss' }
        'cursor'        { '.cursor' }
    }
    Join-Path (Join-Path $HOME $name) 'extensions'
}

# Native path for settings entries (forward slashes work everywhere,
# including Windows, and keep the .sha256 manifest portable).
function Get-NativePath([string]$Path) {
    $Path -replace '\\', '/'
}

try {
    if ($Help) { Write-Usage; exit 0 }
    if ($Ref -and (($Ref -match '[^A-Za-z0-9._/-]') -or ($Ref -match '\.\.'))) {
        Write-Die "-Ref must be a tag or branch name (got: $Ref)"
    }

    $osDesc = 'unknown'
    try { $osDesc = [System.Runtime.InteropServices.RuntimeInformation]::OSDescription } catch { }
    Write-Hdr 'Huawei Cloud draw.io - VS Code setup'
    Write-Sub "  machine: $osDesc ($Platform) | user: $HOME"
    Write-Host ''

    # Under WSL, VS Code lives on the Windows side and reads Windows-side
    # user settings - wiring the Linux side has no effect. Point at the
    # PowerShell one-liner instead of doing useless work.
    if ($Platform -eq 'wsl') {
        Write-Host ''
        Write-Sub '  running under WSL - VS Code lives on the Windows side and reads'
        Write-Sub '  Windows-side user settings, so wiring the Linux side has no effect.'
        Write-Sub '  Run the PowerShell one-liner on Windows instead:'
        Write-Sub '    irm https://raw.githubusercontent.com/wallacelw/drawio-libraries/main/tools/setup-vscode.ps1 | iex'
        exit 0
    }

    # --- resolve the release ------------------------------------------------------
    if (-not $Ref) {
        Show-Line 'Resolving latest release'
        $latest = $null
        try {
            $req = [System.Net.HttpWebRequest]::Create("https://github.com/$Repo/releases/latest")
            $req.AllowAutoRedirect = $false
            $req.UserAgent = 'hwc-setup'
            $resp = $req.GetResponse()
            $latest = $resp.Headers['Location']
            $resp.Close()
        } catch { }
        if (-not $latest) {
            Write-Host ''
            Write-Die 'could not reach github.com to resolve the latest release'
        }
        $Ref = ($latest -split '/')[-1]
        if ($Ref -notmatch '^v') {
            Write-Host ''
            Write-Die "could not resolve the latest release ($latest)"
        }
        Complete-Line $Ref
    }
    else {
        Show-Line 'Release'
        Complete-Line "$Ref (pinned via -Ref)"
    }

    # --- step 1: VS Code ------------------------------------------------------------
    $clis = @()
    $codeCli = $null
    foreach ($cli in 'code', 'code-insiders', 'codium', 'cursor') {
        if (Get-Command $cli -ErrorAction SilentlyContinue) {
            $clis += $cli
            if (-not $codeCli) { $codeCli = $cli }
        }
    }
    $vscodeSeen = ($clis.Count -gt 0)
    if (-not $vscodeSeen) {
        foreach ($v in 'code', 'code-insiders', 'codium', 'cursor') {
            if (Test-Path -LiteralPath (Get-ExtensionsDir $v)) { $vscodeSeen = $true }
        }
    }

    Write-Host ''
    Write-Hdr '  1) VS Code'
    if ($vscodeSeen) {
        if ($clis.Count -gt 0) {
            Write-Ok "  already installed - CLI on PATH: $($clis -join ', ')"
        }
        else {
            Write-Sub '  installed (extensions dir found) but no CLI on PATH'
            Write-Sub '  -> add it: open VS Code, run the command'
            Write-Sub '    "Shell Command: Install ''code'' command in PATH", then re-run'
        }
    }
    else {
        Write-Sub '  not detected'
        $instCmd = ''
        switch ($Platform) {
            'windows' {
                if (Get-Command winget -ErrorAction SilentlyContinue) {
                    # --scope user = the User Installer the download page offers
                    # by default - no elevation needed
                    $instCmd = 'winget install --id Microsoft.VisualStudioCode -e --scope user --accept-package-agreements --accept-source-agreements'
                }
            }
            'linux' {
                if (Get-Command snap -ErrorAction SilentlyContinue) {
                    $instCmd = 'sudo snap install code --classic'
                }
                elseif (Get-Command apt -ErrorAction SilentlyContinue) {
                    $instCmd = "curl -fsSL 'https://code.visualstudio.com/sha/download?build=stable&os=linux-deb-x64' -o /tmp/vscode.deb && sudo apt install /tmp/vscode.deb"
                }
                elseif (Get-Command dnf -ErrorAction SilentlyContinue) {
                    $instCmd = "curl -fsSL 'https://code.visualstudio.com/sha/download?build=stable&os=linux-rpm-x64' -o /tmp/vscode.rpm && sudo dnf install /tmp/vscode.rpm"
                }
            }
        }
        if ($instCmd) {
            Write-Sub '  -> this will run (it may ask for your password):'
            Write-Sub "      $instCmd"
            if ((Confirm-Action 'Install VS Code now?')) {
                Show-Line '  Installing VS Code'
                $ok = $false
                try {
                    if ($instCmd -match '^winget ') {
                        # invoke as parsed words (no shell quoting surprises)
                        $wingetExe = (Get-Command winget).Source
                        & $wingetExe ($instCmd -split ' ' | Select-Object -Skip 1)
                    }
                    else { & sh -c $instCmd }
                    $ok = ($LASTEXITCODE -eq 0)
                } catch { }
                if ($ok) {
                    Complete-Line 'done - restart your terminal, then re-run this script'
                    exit 0
                }
                Complete-Line 'FAILED (see output above)'
                Write-Sub "  install it yourself: $VscodeDl - then re-run this script"
                exit 1
            }
            Write-Sub "  skipped - install it yourself: $VscodeDl - then re-run this script"
            exit 1
        }
        else {
            Write-Sub '  no automatic installer for this platform - install it from:'
            Write-Sub "      $VscodeDl"
            Write-Sub '  then re-run this script'
            exit 1
        }
    }

    # --- step 2: the Draw.io Integration extension ---------------------------------
    $extInstalled = $false
    $extVia = ''
    $extEditor = ''
    foreach ($cli in 'code', 'code-insiders', 'codium', 'cursor') {
        if (-not (Get-Command $cli -ErrorAction SilentlyContinue)) { continue }
        if (-not $extEditor) {
            $list = @()
            try { $list = @(& $cli --list-extensions) } catch { $list = @() }
            if ($LASTEXITCODE -eq 0 -and @($list | Where-Object { $_ -match '^hediet\.vscode-drawio(@|$)' }).Count -gt 0) {
                $extInstalled = $true
                $extVia = "$cli --list-extensions"
                $extEditor = $cli
            }
        }
    }
    if (-not $extInstalled) {
        foreach ($v in 'code', 'code-insiders', 'codium', 'cursor') {
            $d = Get-ExtensionsDir $v
            if (-not (Test-Path -LiteralPath $d)) { continue }
            if (-not $extEditor) {
                $hit = @(Get-ChildItem -Path $d -Filter 'hediet.vscode-drawio-*' -ErrorAction SilentlyContinue)
                if ($hit.Count -gt 0) {
                    $extInstalled = $true
                    $extVia = $d
                    $extEditor = $v
                }
            }
        }
    }

    # the editor whose settings we wire: where the extension lives, else the
    # first CLI on PATH, else the first one with a settings file
    $wireEditor = if ($extEditor) { $extEditor } else { $codeCli }
    if (-not $wireEditor) {
        foreach ($v in 'code', 'code-insiders', 'codium', 'cursor') {
            if (Test-Path -LiteralPath (Get-SettingsPath $v)) { $wireEditor = $v; break }
        }
    }

    Write-Host ''
    Write-Hdr '  2) Draw.io Integration extension'
    if ($extInstalled) {
        Write-Ok "  already installed (detected via $extVia)"
    }
    else {
        Write-Sub '  not installed'
        if ($codeCli) {
            Write-Sub "  -> this will run: $codeCli --install-extension $ExtId"
            if ((Confirm-Action 'Install the extension now?')) {
                Show-Line '  Installing extension'
                $ok = $false
                try { & $codeCli --install-extension $ExtId; $ok = ($LASTEXITCODE -eq 0) } catch { }
                if ($ok) {
                    Complete-Line 'done'
                    $extInstalled = $true
                    $extEditor = $codeCli
                    if (-not $wireEditor) { $wireEditor = $codeCli }
                }
                else {
                    Complete-Line 'FAILED (see output above)'
                    Write-Sub "  install it yourself: $Market - then re-run this script"
                    exit 1
                }
            }
            else {
                Write-Sub "  skipped - install it yourself: $Market - then re-run this script"
                exit 1
            }
        }
        else {
            Write-Sub '  no VS Code CLI on PATH - install it yourself:'
            Write-Sub "      $Market"
            Write-Sub '  then re-run this script'
            exit 1
        }
    }

    # --- step 3: shapes + config ------------------------------------------------------
    # default shapes path: the one already in your settings, else ~\.drawio-shapes
    $defShapes = Join-Path $HOME '.drawio-shapes'
    $settingsFile = ''
    if ($wireEditor) { $settingsFile = Get-SettingsPath $wireEditor }

    if (-not $ShapesDir -and $settingsFile -and (Test-Path -LiteralPath $settingsFile)) {
        $sdata = ConvertFrom-Jsonc $settingsFile
        if ($sdata -and ($sdata -is [pscustomobject])) {
            $libs = $sdata.$Key
            if ($libs -is [array]) {
                foreach ($e in $libs) {
                    if ($e -and ($e -is [pscustomobject]) -and "$($e.entryId)".StartsWith($Ours) -and $e.file) {
                        $idx = "$($e.file)".LastIndexOf('/libraries/')
                        if ($idx -gt 0) { $defShapes = "$($e.file)".Substring(0, $idx); break }
                    }
                }
            }
        }
    }

    Write-Host ''
    Write-Hdr '  3) shapes + config'
    if (-not $ShapesDir) {
        $ShapesDir = Ask-Value 'Install the shapes where?' $defShapes
        Write-Sub "  -> $ShapesDir"
    }
    if ($ShapesDir -eq '~' -or $ShapesDir.StartsWith('~/') -or $ShapesDir.StartsWith('~\')) {
        $ShapesDir = $HOME + $ShapesDir.Substring(1)   # expand ~ the prompt cannot
    }
    elseif ($ShapesDir.StartsWith('~')) {
        Write-Die "cannot expand '~other-user' paths - use the absolute path"
    }
    if (-not ([System.IO.Path]::IsPathRooted($ShapesDir))) {
        Write-Die "the shapes path must be absolute (got: $ShapesDir)"
    }

    # existing installation at that path?
    $installed = ''
    $versionFile = Join-Path $ShapesDir '.version'
    if (Test-Path -LiteralPath $versionFile -PathType Leaf) { $installed = (Get-Content -LiteralPath $versionFile -Raw).Trim() }
    $pkg = 'new'
    if ($installed -or (Test-Path -LiteralPath (Join-Path $ShapesDir 'libraries'))) {
        if ($installed -eq $Ref) { $pkg = 'uptodate' } else { $pkg = 'update' }
    }
    # at the right version: check integrity - modified/missing files -> repair
    $modList = @(); $missList = @()
    $shaFile = Join-Path $ShapesDir '.sha256'
    if ($pkg -eq 'uptodate' -and (Test-Path -LiteralPath $shaFile -PathType Leaf)) {
        $verify = Test-ShaManifest $ShapesDir $shaFile
        $modList = $verify.Modified; $missList = $verify.Missing
        if ($modList.Count -gt 0 -or $missList.Count -gt 0) { $pkg = 'repair' }
    }
    $readmeRestored = $false

    $stage = ''
    $stageManifest = ''
    if ($pkg -ne 'uptodate') {
        Show-Line 'Fetching release'
        $tarball = "https://codeload.github.com/$Repo/tar.gz/$Ref"
        $tmpTar = Join-Path $Tmp 'shapes.tar.gz'
        try { Invoke-WebRequest -Uri $tarball -OutFile $tmpTar -UseBasicParsing }
        catch { Write-Host ''; Write-Die "could not download $tarball" }
        $tz = & tar -tzf $tmpTar
        if ($LASTEXITCODE -ne 0 -or -not $tz) {
            Write-Host ''; Write-Die 'could not inspect the downloaded tarball'
        }
        $rootDir = (@($tz)[0] -split '/')[0]
        $null = & tar -xzf $tmpTar -C $Tmp "$rootDir/libraries" "$rootDir/src/icons" "$rootDir/src/groups"
        if ($LASTEXITCODE -ne 0) { Write-Host ''; Write-Die 'could not extract the downloaded tarball' }
        # agent-doc templates ride in the tarball too; pre-v6.5 refs lack
        # agents/, so this extract is tolerated to fail (Get-ReadmeTpl then
        # falls back to raw.githubusercontent.com)
        try { $null = & tar -xzf $tmpTar -C $Tmp "$rootDir/agents" 2>$null } catch { }
        $stage = Join-Path $Tmp 'stage'
        New-Item -ItemType Directory -Path $stage -Force | Out-Null
        Move-Item (Join-Path $Tmp "$rootDir/libraries") (Join-Path $stage 'libraries')
        Move-Item (Join-Path $Tmp "$rootDir/src/icons") (Join-Path $stage 'icons')
        Move-Item (Join-Path $Tmp "$rootDir/src/groups") (Join-Path $stage 'groups')
        Remove-Item (Join-Path $stage 'groups/manifest.json') -Force -ErrorAction SilentlyContinue
        $readmeTmpl = Get-ReadmeTpl
        if (-not $readmeTmpl) { Write-Host ''; Write-Die 'could not fetch the package README template' }
        Copy-Item -LiteralPath $readmeTmpl -Destination (Join-Path $stage 'README.md') -Force
        $stageManifest = New-ShaManifest $stage
        Write-TextFile (Join-Path $Tmp 'stage.sha256') $stageManifest
        $size = [Math]::Round((Get-Item $tmpTar).Length / 1KB)
        Complete-Line "$size KB - nothing is written before you confirm"
    }

    # settings status: ok | absent | refresh | unparsable
    $settingsState = 'absent'
    $wExp = 0; $wMiss = 0; $wStale = 0; $wUser = 0
    $nativeShapes = Get-NativePath $ShapesDir
    $entries = @()
    if ($settingsFile) {
        $src = if ($stage) { $stage } else { $ShapesDir }
        $entries = Get-LibraryEntries $src $nativeShapes
        $wExp = $entries.Count
        $ids = @($entries | ForEach-Object { $_.entryId })
        if (-not (Test-Path -LiteralPath $settingsFile)) {
            $settingsState = 'absent'
        }
        else {
            $sdata = ConvertFrom-Jsonc $settingsFile
            if ($null -eq $sdata) {
                $settingsState = 'unparsable'
            }
            else {
                $libs = @()
                if ($sdata.PSObject.Properties[$Key] -and $sdata.$Key -is [array]) { $libs = @($sdata.$Key) }
                $oursList = @($libs | Where-Object { Test-IsOursEntry $_ $nativeShapes })
                $good = @($oursList | Where-Object { $ids -contains "$($_.entryId)" })
                $wMiss = $ids.Count - @($good | ForEach-Object { $_.entryId }).Count
                $wStale = $oursList.Count - $good.Count
                $wUser = $libs.Count - $oursList.Count
                if ($wMiss -eq 0 -and $wStale -eq 0) { $settingsState = 'ok' } else { $settingsState = 'refresh' }
            }
        }
    }

    $pkgPending = ($pkg -ne 'uptodate')
    $wirePending = $false
    if ($settingsFile -and $settingsState -ne 'ok') { $wirePending = $true }

    # --- nothing to do? ------------------------------------------------------------
    if (-not $pkgPending -and -not $wirePending) {
        if ((Test-Path -LiteralPath (Join-Path $ShapesDir 'libraries')) -and -not (Test-Path -LiteralPath (Join-Path $ShapesDir 'README.md'))) {
            $readmeTmpl = Get-ReadmeTpl
            if ($readmeTmpl) {
                Copy-Item -LiteralPath $readmeTmpl -Destination (Join-Path $ShapesDir 'README.md') -Force
                Write-Sub '  README.md - restored (was missing)'
            }
            else {
                Write-Host ''
                Write-Host "WARNING: $ShapesDir/README.md is missing and could not be restored"
                Write-Host 'without network - the package is incomplete. Re-run with'
                Write-Host 'network access, or without -Ref to upgrade.'
                exit 1
            }
        }
        Write-Host ''
        Write-Ok 'Everything is up to date - nothing to do.'
        Write-Sub "  shapes @ $ShapesDir ($Ref)"
        Write-Sub "  settings - $settingsFile already wired ($wExp libraries)"
        Write-Sub '  re-run after a new release to update the shapes'
        exit 0
    }

    # --- plan -----------------------------------------------------------------------
    Write-Host ''
    Write-Hdr '  Plan:'
    Write-Sub "    shapes   - $ShapesDir"
    switch ($pkg) {
        'new'      { Write-Sub "               new install @ $Ref ($(Get-PkgCounts $stage))" }
        'update'   { Write-Sub "               update $(if ($installed) { $installed } else { 'existing' }) -> $Ref" }
        'repair'   { Write-Sub "               restore $($modList.Count + $missList.Count) modified/missing file(s) @ $Ref" }
        'uptodate' { Write-Sub '               up to date @ $Ref (nothing to do)' }
    }
    if ($pkg -eq 'uptodate' -and (Test-Path -LiteralPath (Join-Path $ShapesDir 'libraries')) -and -not (Test-Path -LiteralPath (Join-Path $ShapesDir 'README.md'))) {
        Write-Sub '               README.md missing - will be restored'
    }
    if ($settingsFile) {
        Write-Sub "    settings - $settingsFile"
        switch ($settingsState) {
            'ok'         { Write-Sub "               already wired ($wExp libraries) - nothing to do" }
            'absent'     { Write-Sub "               will add $wExp library entries (backup first)" }
            'refresh'    { Write-Sub "               will refresh: add $wMiss missing, remove $wStale stale -> $wExp correct" }
            'unparsable' { Write-Sub '               could not parse - will print a manual snippet' }
        }
        if ($wUser -gt 0) { Write-Sub "               (your $wUser custom entries are kept)" }
    }
    else {
        Write-Sub '    settings - no editor detected to wire (should not happen - report this)'
    }

    # --- prompts --------------------------------------------------------------------
    $doPkg = $false
    if ($pkgPending) {
        Write-Host ''
        switch ($pkg) {
            'new'    { $q = "Install the shapes @ $Ref into $ShapesDir?" }
            'update' { $q = "Update the shapes in $ShapesDir to $Ref?" }
            'repair' { $q = "Restore the modified/missing shapes files in $ShapesDir?" }
        }
        if (Confirm-Action $q) { $doPkg = $true }
        else { Write-Sub "  Skipped - $ShapesDir left unchanged." }
    }
    $doWire = $false
    if ($wirePending) {
        Write-Host ''
        if (Confirm-Action "Wire the libraries into your VS Code user settings? ($settingsFile - backup first)") { $doWire = $true }
        else { Write-Sub "  Skipped - $settingsFile left unchanged." }
    }

    # self-heal the agent README on an existing install - only after consent
    # (new/update installs ship it in the package anyway)
    if (($doPkg -or $doWire) -and (Test-Path -LiteralPath (Join-Path $ShapesDir 'libraries')) -and -not (Test-Path -LiteralPath (Join-Path $ShapesDir 'README.md'))) {
        $readmeTmpl = Get-ReadmeTpl
        if ($readmeTmpl) {
            Copy-Item -LiteralPath $readmeTmpl -Destination (Join-Path $ShapesDir 'README.md') -Force
            $readmeRestored = $true
        }
        else {
            Write-Sub "  WARNING: $ShapesDir/README.md missing and could not be restored (offline)"
        }
    }

    # --- apply ---------------------------------------------------------------------
    if ($doPkg) {
        switch ($pkg) {
            'new' {
                Show-Line '  Installing'
                New-Item -ItemType Directory -Path $ShapesDir -Force | Out-Null
                foreach ($d in 'libraries', 'icons', 'groups') {
                    Move-Item (Join-Path $stage $d) (Join-Path $ShapesDir $d)
                }
                Move-Item (Join-Path $stage 'README.md') (Join-Path $ShapesDir 'README.md')
                Complete-Line (Get-PkgCounts $ShapesDir)
            }
            'update' {
                Show-Line '  Updating'
                # copy every package file (deterministic merge, no Copy-Item
                # -Recurse quirks), then drop files the OLD package shipped
                # that the new one does not - user extras are untouched
                $newPaths = Get-ManifestPaths (Join-Path $Tmp 'stage.sha256')
                foreach ($p in $newPaths) {
                    $dest = Join-Path $ShapesDir $p
                    $parent = Split-Path -Parent $dest
                    if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
                    Copy-Item -LiteralPath (Join-Path $stage $p) -Destination $dest -Force
                }
                if (Test-Path -LiteralPath $shaFile) {
                    foreach ($p in (Get-ManifestPaths $shaFile)) {
                        if ($newPaths -notcontains $p) {
                            Remove-Item -LiteralPath (Join-Path $ShapesDir $p) -Force -ErrorAction SilentlyContinue
                        }
                    }
                    foreach ($d in 'libraries', 'icons', 'groups') {
                        $base = Join-Path $ShapesDir $d
                        if (Test-Path -LiteralPath $base) {
                            Get-ChildItem -LiteralPath $base -Recurse -Directory |
                                Sort-Object { $_.FullName.Length } -Descending |
                                Where-Object { @(Get-ChildItem -LiteralPath $_.FullName -Force).Count -eq 0 } |
                                Remove-Item -Force -ErrorAction SilentlyContinue
                        }
                    }
                }
                Complete-Line (Get-PkgCounts $ShapesDir)
            }
            'repair' {
                Show-Line '  Restoring'
                foreach ($f in @($modList) + @($missList)) {
                    if (-not $f) { continue }
                    $dest = Join-Path $ShapesDir $f
                    $parent = Split-Path -Parent $dest
                    if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
                    Copy-Item (Join-Path $stage $f) $dest -Force
                }
                Complete-Line "$($modList.Count + $missList.Count) file(s) restored"
            }
        }
        Show-Line '  Stamping'
        Write-TextFile $versionFile "$Ref`n"
        Write-TextFile $shaFile $stageManifest
        Complete-Line ".version = $Ref, .sha256"
        Show-Line '  Verifying'
        $verify = Test-ShaManifest $ShapesDir $shaFile
        if ($verify.Modified.Count -eq 0 -and $verify.Missing.Count -eq 0) {
            $n = (Get-ManifestPaths $shaFile).Count
            Complete-Line "$n files OK"
        }
        else {
            Complete-Line 'FAILED'
            Write-Die 'integrity check failed - .sha256 does not match the installed files'
        }
    }
    if ($doWire) {
        Show-Line '  Wiring settings'
        $data = $null
        if (Test-Path -LiteralPath $settingsFile) { $data = ConvertFrom-Jsonc $settingsFile }
        if ($null -eq $data -and (Test-Path -LiteralPath $settingsFile)) {
            Write-Host "WARNING: settings.json exists but could not be parsed - it was left untouched; paste this array under the key `"$Key`" manually:"
            $entries | ConvertTo-Json -Depth 5 | Write-Host
            Complete-Line 'manual (see snippet above)'
        }
        else {
            if (Test-Path -LiteralPath $settingsFile) {
                $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
                Copy-Item -LiteralPath $settingsFile -Destination "$settingsFile.hwc-backup-$stamp" -Force
            }
            if ($null -eq $data) { $data = [pscustomobject]@{} }
            $libs = @()
            if ($data.PSObject.Properties[$Key] -and $data.$Key -is [array]) { $libs = @($data.$Key) }
            $kept = @($libs | Where-Object { -not (Test-IsOursEntry $_ $nativeShapes) })
            $newList = @($kept) + @($entries)
            if ($data.PSObject.Properties[$Key]) { $data.$Key = $newList }
            else { $data | Add-Member NoteProperty $Key $newList }
            $parent = Split-Path -Parent $settingsFile
            if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
            $json = ConvertTo-Json $data -Depth 100
            Write-TextFile $settingsFile ($json + "`n")
            if ($kept.Count -eq 0) {
                Complete-Line "done - $($entries.Count) libraries wired"
            }
            else {
                Complete-Line "done - $($entries.Count) libraries wired ($($kept.Count) user entries kept)"
            }
        }
    }

    # --- done -----------------------------------------------------------------------
    $applied = ($doPkg -or $doWire -or $readmeRestored)
    if (-not $applied) {
        Write-Host ''
        Write-Host 'Aborted - nothing was changed.'
        exit 1
    }

    Write-Host ''
    Write-Ok "Done - $Repo@$Ref"
    if ($doPkg) {
        Write-Sub "  shapes @ $ShapesDir ($Ref)"
    }
    elseif ($readmeRestored) {
        Write-Sub "  shapes @ $ShapesDir (already $Ref, README.md restored)"
    }
    else {
        Write-Sub "  shapes @ $ShapesDir (already $Ref)"
    }
    if ($doWire) {
        Write-Sub "  settings - $settingsFile (user level; applies to every window,"
        Write-Sub '    including Remote-SSH workspaces)'
        Write-Sub '  reload the VS Code window, then show the shapes once:'
        Write-Sub "    left panel > More Shapes (+) > Custom Libraries > check 'hwc-shapes' > Apply"
        Write-Sub '  (the editor remembers the choice for every diagram you open)'
    }
    Write-Sub '  re-run any time: it updates the shapes when a newer release exists'
}
finally {
    if (Test-Path -LiteralPath $Tmp) { Remove-Item -LiteralPath $Tmp -Recurse -Force -ErrorAction SilentlyContinue }
}
