# Have Kiro-CLI skip loading any custom modules, etc..
if ((Get-Process -Id $PID).Parent.ProcessName -eq 'kiro-cli') { return }

try {
    Import-Module posh-git -ErrorAction Stop
}
catch {
    Remove-Module posh-git -ErrorAction SilentlyContinue
    Uninstall-Module posh-git -Force
    Install-Module posh-git -AllowClobber -Force
    Import-Module posh-git
}

Import-Module -Name C:\repos\pspasswordmgr\PSPasswordMgr\PSPasswordMgr.psd1

#region PSReadLine Enhancements

# History-based prediction (shows ghost text as you type)
Set-PSReadLineOption -PredictionSource History
Set-PSReadLineOption -PredictionViewStyle InlineView

# Ctrl+R for fuzzy history search
Set-PSReadLineKeyHandler -Key Ctrl+r -Function ReverseSearchHistory

# Smart quote insertion — auto-closes and places cursor between
Set-PSReadLineKeyHandler -Key '"', "'" -BriefDescription SmartInsertQuote -ScriptBlock {
    param($key, $arg)
    $quote = $key.KeyChar
    $line = $null; $cursor = $null
    [Microsoft.PowerShell.PSConsoleReadLine]::GetBufferState([ref]$line, [ref]$cursor)
    [Microsoft.PowerShell.PSConsoleReadLine]::Insert("$quote$quote")
    [Microsoft.PowerShell.PSConsoleReadLine]::SetCursorPosition($cursor + 1)
}

#endregion

#region Navigation

function repos {
    <#
    .SYNOPSIS
    Set location to git repos directory
    #>
    Set-Location -Path 'C:\repos\'
}

function repo {
    <#
    .SYNOPSIS
    Quickly go to a local git repo with tab completion
    .EXAMPLE
    repo claims-data-service
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Mandatory, Position = 0)]
        [ArgumentCompleter({
            param($cmd, $param, $wordToComplete)
            (Get-ChildItem 'C:\repos\' -Directory).Name | Where-Object { $_ -like "$wordToComplete*" }
        })]
        [string]$RepoName
    )
    Set-Location "C:\repos\$RepoName"
}

function mkcd {
    <#
    .SYNOPSIS
    Create a directory and cd into it
    #>
    Param([Parameter(Mandatory)][string]$Path)
    New-Item -ItemType Directory -Path $Path -Force | Set-Location
}

#endregion

#region Profile Management

function profile {
    [CmdletBinding()]
    Param()
    code "$PSScriptRoot\Microsoft.Powershell_profile.ps1"
}

function reload {
    <#
    .SYNOPSIS
    Reload the PowerShell profile without restarting the shell
    #>
    & $PROFILE
}

#endregion

#region Git Shortcuts

function gs {
    [CmdletBinding()]
    Param()
    git status
}

function gp {
    [CmdletBinding()]
    Param()
    git pull
}

function gco {
    [CmdletBinding()]
    Param(
        [Parameter(Mandatory = $true)]
        [string]$BranchName
    )
    git checkout $BranchName
}

function gbd {
    [CmdletBinding()]
    Param(
        [Parameter(Mandatory = $true)]
        $BranchName
    )
    git branch -D $BranchName
}

function glog {
    <#
    .SYNOPSIS
    Pretty git log with graph
    .PARAMETER Count
    Number of commits to show (default 15)
    #>
    [CmdletBinding()]
    Param([int]$Count = 15)
    git log --oneline --graph --decorate -$Count
}

function gbranch {
    <#
    .SYNOPSIS
    Fuzzy branch switcher using fzf
    .NOTES
    Requires fzf: winget install junegunn.fzf
    #>
    $branch = git branch --all --format='%(refname:short)' | fzf --height 40% --reverse
    if ($branch) {
        $branch = $branch -replace '^origin/', ''
        git checkout $branch
    }
}

function gclean {
    <#
    .SYNOPSIS
    Delete local branches whose remote tracking branch is gone
    .PARAMETER Force
    Skip confirmation prompt
    #>
    [CmdletBinding()]
    Param([switch]$Force)

    git fetch -p
    $gone = git branch --verbose | Where-Object { $_.Contains('[gone]') } |
        ForEach-Object { $_.TrimStart(' ').Split(' ')[0] }

    if (-not $gone) { Write-Host "No stale branches." -ForegroundColor Green; return }

    Write-Host "Stale branches:" -ForegroundColor Yellow
    $gone | ForEach-Object { Write-Host "  $_" -ForegroundColor Red }

    if (-not $Force) {
        $confirm = Read-Host "Delete these? (y/N)"
        if ($confirm -ne 'y') { return }
    }
    $gone | ForEach-Object { git branch -D $_ }
}

function gwip {
    <#
    .SYNOPSIS
    Show current working context — repo, branch, changes, last commit
    #>
    $toplevel = git rev-parse --show-toplevel 2>$null
    if (-not $toplevel) { Write-Host "Not in a git repo" -ForegroundColor Red; return }

    Write-Host "`u{1F4CD} $(Split-Path $toplevel -Leaf)" -ForegroundColor Cyan
    Write-Host "`u{1F33F} $(git branch --show-current)" -ForegroundColor Green
    $status = git status --porcelain
    if ($status) {
        Write-Host "`u{1F4DD} $($status.Count) changed files" -ForegroundColor Yellow
    } else {
        Write-Host "`u{2728} Clean working tree" -ForegroundColor Green
    }
    Write-Host "`u{1F4C5} Last commit: $(git log -1 --format='%ar - %s')" -ForegroundColor DarkGray
}

function gitoops {
    <#
    .SYNOPSIS
    Undo previous commit(s).
    .PARAMETER NumberOfCommits
    Number of commits to undo. Defaults to 1.
    .EXAMPLE
    gitoops -NumberOfCommits 2
    #>
    [CmdletBinding()]
    Param(
        [Int]$NumberOfCommits = 1
    )
    git reset HEAD~$NumberOfCommits
}

function gitnuke {
    <#
    .SYNOPSIS
    Destroy all local changes not tracked in the remote branch
    .PARAMETER BranchName
    Name of the branch to destroy and rebuild from remote
    .EXAMPLE
    gitnuke -BranchName master
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Mandatory = $true)]
        [string]$BranchName
    )

    [string]$response = Read-Host -Prompt "WARNING: This command will blow away all un-pushed changes on the $BranchName branch and reset it to match the remote $BranchName branch. Are you sure you want to do this? 'YES' to continue."
    if ($response -notlike 'YES') {
        return
    }

    git checkout $BranchName
    git reset --hard origin/$BranchName
    git pull origin $BranchName
}

function gmr {
    <#
    .SYNOPSIS
    Open GitLab MR creation page for the current branch
    #>
    $remote = git remote get-url origin
    $branch = git branch --show-current
    $url = $remote -replace '\.git$', '' -replace 'git@gitlab\.availity\.net:', 'https://gitlab.availity.net/'
    Start-Process "$url/-/merge_requests/new?merge_request%5Bsource_branch%5D=$branch"
}

#endregion

#region Docker Shortcuts

function dcu { docker compose up -d @args }
function dcd { docker compose down @args }
function dcl { docker compose logs -f --tail=50 @args }

#endregion

#region Utilities

function time {
    <#
    .SYNOPSIS
    Time how long a command takes to run
    .EXAMPLE
    time dotnet build
    #>
    Param([Parameter(Mandatory, ValueFromRemainingArguments)][string[]]$Command)
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    Invoke-Expression ($Command -join ' ')
    $sw.Stop()
    Write-Host "`n`u{23F1} $($sw.Elapsed.ToString('hh\:mm\:ss\.fff'))" -ForegroundColor Cyan
}

#endregion

# ATLAS CLI scripts
$env:PATH = "C:\Users\SNofziger\.atlas\scripts;$env:PATH"

# Mise task runner
(&mise activate pwsh) | Out-String | Invoke-Expression

#region Startup Tip

$_profileTips = @(
    @{ Cmd = 'repo <name>';      Tip = 'Jump to any repo in C:\repos\ with tab completion' }
    @{ Cmd = 'repos';            Tip = 'cd straight to C:\repos\' }
    @{ Cmd = 'mkcd <path>';      Tip = 'Create a directory and cd into it in one shot' }
    @{ Cmd = 'profile';          Tip = 'Open this profile in VS Code for editing' }
    @{ Cmd = 'reload';           Tip = 'Re-source your profile without restarting the shell' }
    @{ Cmd = 'gs';               Tip = 'Quick git status' }
    @{ Cmd = 'gp';               Tip = 'Quick git pull' }
    @{ Cmd = 'gco <branch>';     Tip = 'Quick git checkout' }
    @{ Cmd = 'gbd <branch>';     Tip = 'Force-delete a local branch' }
    @{ Cmd = 'glog';             Tip = 'Pretty one-line git log with graph (default 15 commits)' }
    @{ Cmd = 'gbranch';          Tip = 'Fuzzy branch switcher powered by fzf' }
    @{ Cmd = 'gclean';           Tip = 'Preview and delete local branches whose remote is gone' }
    @{ Cmd = 'gclean -Force';    Tip = 'Delete stale branches without confirmation' }
    @{ Cmd = 'gwip';             Tip = 'Show current repo, branch, changes, and last commit at a glance' }
    @{ Cmd = 'gitoops';          Tip = 'Soft-reset the last commit (keep changes unstaged)' }
    @{ Cmd = 'gitoops -NumberOfCommits 3'; Tip = 'Undo the last N commits locally' }
    @{ Cmd = 'gitnuke <branch>'; Tip = 'Hard-reset a branch to match its remote (with confirmation)' }
    @{ Cmd = 'gmr';              Tip = 'Open a GitLab MR creation page for your current branch' }
    @{ Cmd = 'dcu';              Tip = 'docker compose up -d' }
    @{ Cmd = 'dcd';              Tip = 'docker compose down' }
    @{ Cmd = 'dcl <service>';    Tip = 'docker compose logs -f --tail=50 (pass service names as args)' }
    @{ Cmd = 'time <command>';   Tip = 'Measure how long any command takes to run' }
    @{ Cmd = 'Ctrl+R';          Tip = 'Fuzzy search your command history (PSReadLine)' }
    @{ Cmd = '(just type)';      Tip = 'Ghost text predictions from history appear as you type - press Right arrow to accept' }
)

function tips {
    <#
    .SYNOPSIS
    Display all available profile tips/commands
    #>
    $_profileTips | ForEach-Object {
        Write-Host "  $($_.Cmd)" -ForegroundColor Cyan -NoNewline
        Write-Host " `u{2014} $($_.Tip)" -ForegroundColor Gray
    }
}

$_tip = $_profileTips | Get-Random
Write-Host "`u{1F4A1} Tip: " -ForegroundColor DarkYellow -NoNewline
Write-Host "$($_tip.Cmd)" -ForegroundColor Cyan -NoNewline
Write-Host " `u{2014} $($_tip.Tip)" -ForegroundColor Gray

#endregion
