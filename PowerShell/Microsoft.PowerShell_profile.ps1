####### ENV #######
$env:FZF_DEFAULT_OPTS = '--height 40% --layout=reverse --border'

Import-Module PSFzf

#设置快捷键为Ubuntu形式：
Set-PSReadLineOption -EditMode Emacs
# 关闭命令提示：
#Set-PSReadLineOption -PredictionSource None

#PsFzf 快捷键绑定：
Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+t' -PSReadlineChordReverseHistory 'Ctrl+r'

####### CONFIG #######

function head { 
    param (
        [Alias("n")]
        [int]$lines = 10,       # 默认显示前 10 行
        [Parameter(Mandatory=$true, Position=0)]
        [string]$filePath       # 文件路径为必选参数
    )
    Get-Content $filePath | Select-Object -First $lines
}

function tail { 
    param (
        [Alias("n")]
        [int]$lines = 10,       # 默认显示后 10 行
        [Parameter(Mandatory=$true, Position=0)]
        [string]$filePath       # 文件路径为必选参数
    )
    Get-Content $filePath | Select-Object -Last $lines
}

function md5sum {
    param(
        [Parameter(Mandatory=$true, ValueFromRemainingArguments=$true)]
        [string[]]$Files
    )
    foreach ($f in $Files) {
        if (Test-Path $f) {
            $hash = (Get-FileHash $f -Algorithm MD5).Hash.ToLower()
            "$hash  $f"
        }
        else {
            Write-Warning "文件不存在: $f"
        }
    }
}

function ..     {Set-Location ../}
function ...    {Set-Location ../../}
function ....   {Set-Location ../../../}
function .....  {Set-Location ../../../../}

if (Test-Path Alias:gl) {
    Remove-Item Alias:gl -Force
}

function gs     {git status @args}
function gd     {git diff @args}
function gb     {git branch @args}
function gl     {git log @args}
function gll    {git log --oneline @args}

$script:AdbCompletionCache = @{}

function Quote-AdbShellPath {
    param([string]$Path)

    return "'" + ($Path -replace "'", "'\''") + "'"
}

function Get-AdbRemoteItems {
    param(
        [string[]]$AdbPrefixArgs,
        [string]$Dir
    )

    $cacheKey = (($AdbPrefixArgs -join "`0") + "`0" + $Dir)
    $now = Get-Date

    if ($script:AdbCompletionCache.ContainsKey($cacheKey)) {
        $entry = $script:AdbCompletionCache[$cacheKey]
        if (($now - $entry.Time).TotalSeconds -lt 2) {
            return $entry.Items
        }
    }

    $quotedDir = Quote-AdbShellPath $Dir
    $items = & adb @AdbPrefixArgs shell "ls -1p $quotedDir 2>/dev/null" 2>$null |
        ForEach-Object { $_.TrimEnd("`r", "`n") } |
        Where-Object { $_ }

    $script:AdbCompletionCache[$cacheKey] = @{
        Time = $now
        Items = $items
    }

    return $items
}

Register-ArgumentCompleter -Native -CommandName adb -ScriptBlock {
    param($wordToComplete, $commandAst, $cursorPosition)

    $tokens = @($commandAst.CommandElements | ForEach-Object { $_.Extent.Text })
    if ($tokens.Count -lt 2) {
        return
    }

    $adbPrefixArgs = @()
    $i = 1

    while ($i -lt $tokens.Count) {
        switch ($tokens[$i]) {
            "-s" {
                if ($i + 1 -lt $tokens.Count) {
                    $adbPrefixArgs += @("-s", $tokens[$i + 1])
                    $i += 2
                    continue
                }
            }
            "-d" {
                $adbPrefixArgs += "-d"
                $i += 1
                continue
            }
            "-e" {
                $adbPrefixArgs += "-e"
                $i += 1
                continue
            }
        }

        break
    }

    if ($i -ge $tokens.Count -or $tokens[$i] -ne "pull") {
        return
    }

    $argIndexAfterPull = $tokens.Count - $i - 1

    # 只补全 adb pull 的第一个参数，也就是设备端 REMOTE
    if ($argIndexAfterPull -gt 1) {
        return
    }

    if ($wordToComplete -notmatch "^/") {
        return
    }

    $remotePath = $wordToComplete

    if ($remotePath.EndsWith("/")) {
        $dir = $remotePath
        $prefix = ""
    } else {
        $dir = Split-Path -Parent $remotePath
        $prefix = Split-Path -Leaf $remotePath

        if ([string]::IsNullOrWhiteSpace($dir)) {
            $dir = "/"
        }

        $dir = $dir -replace "\\", "/"
        if (-not $dir.EndsWith("/")) {
            $dir += "/"
        }
    }

    $items = Get-AdbRemoteItems -AdbPrefixArgs $adbPrefixArgs -Dir $dir

    foreach ($item in $items) {
        if ($item -like "$prefix*") {
            $completion = "$dir$item"

            [System.Management.Automation.CompletionResult]::new(
                $completion,
                $item,
                "ParameterValue",
                $completion
            )
        }
    }
}


