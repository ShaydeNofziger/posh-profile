function gnb {
    <#
    .SYNOPSIS
    Create and switch to a new git branch

    .PARAMETER BranchName
    Name of the new branch

    .EXAMPLE
    gnb feature/my-feature
    gnb fix/login-bug
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$BranchName
    )

    git checkout -b $BranchName
}

function gadd {
    <#
    .SYNOPSIS
    Stage files for commit

    .PARAMETER Path
    File or directory to stage. Defaults to . (all changes).

    .EXAMPLE
    gadd
    gadd src/index.js
    gadd src/
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Position = 0)]
        [string]$Path = "."
    )

    git add $Path
}

function gcm {
    <#
    .SYNOPSIS
    Commit staged changes with a message

    .PARAMETER Message
    The commit message. Use conventional commit format: type(scope): description

    .EXAMPLE
    gcm "feat: add user auth endpoint"
    gcm "fix(login): resolve token expiry bug"
    gcm "chore: update dependencies"
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$Message
    )

    git commit -m $Message
}

function gac {
    <#
    .SYNOPSIS
    Stage all changes and commit in one step

    .PARAMETER Message
    The commit message

    .EXAMPLE
    gac "feat: add new endpoint"
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$Message
    )

    git add .
    git commit -m $Message
}

function gpush {
    <#
    .SYNOPSIS
    Push the current branch to origin, setting upstream if needed

    .EXAMPLE
    gpush
    #>
    $branch = git rev-parse --abbrev-ref HEAD
    git push -u origin $branch
}

function gpushf {
    <#
    .SYNOPSIS
    Force push the current branch to origin (with lease)

    .DESCRIPTION
    Uses --force-with-lease to safely force push, preventing accidental
    overwrites if the remote has new commits you haven't fetched.
    Prompts for confirmation.

    .EXAMPLE
    gpushf
    #>
    $branch = git rev-parse --abbrev-ref HEAD
    [string]$response = Read-Host -Prompt "Force push '$branch' to origin? Type 'YES' to continue."
    if ($response -notlike 'YES') {
        return
    }

    git push --force-with-lease origin $branch
}

function glog {
    <#
    .SYNOPSIS
    Show a pretty, decorated git log graph

    .PARAMETER Lines
    Number of commits to display. Defaults to 20.

    .EXAMPLE
    glog
    glog -Lines 50
    #>
    [CmdletBinding()]
    Param(
        [Parameter()]
        [int]$Lines = 20
    )

    git log --oneline --graph --decorate --color -n $Lines
}

function gdiff {
    <#
    .SYNOPSIS
    Show diff between the current branch and a base branch

    .PARAMETER BaseBranch
    The branch to diff against. Defaults to 'main'.

    .EXAMPLE
    gdiff
    gdiff -BaseBranch develop
    #>
    [CmdletBinding()]
    Param(
        [Parameter()]
        [string]$BaseBranch = "main"
    )

    git diff "$BaseBranch...HEAD"
}

function grebase {
    <#
    .SYNOPSIS
    Rebase the current branch onto a base branch

    .DESCRIPTION
    Fetches origin then rebases the current branch onto the latest remote
    version of the base branch.

    .PARAMETER BaseBranch
    Branch to rebase onto. Defaults to 'main'.

    .EXAMPLE
    grebase
    grebase -BaseBranch develop
    #>
    [CmdletBinding()]
    Param(
        [Parameter()]
        [string]$BaseBranch = "main"
    )

    git fetch origin
    git rebase "origin/$BaseBranch"
}

function gpr {
    <#
    .SYNOPSIS
    Create a GitHub Pull Request from the current branch

    .DESCRIPTION
    Uses the GitHub CLI (gh) to open a PR. Requires `gh` to be installed
    and authenticated (`gh auth login`).

    .PARAMETER Title
    Title of the pull request

    .PARAMETER Body
    Body text for the PR description. Uses --fill (auto-fills from commits) if omitted.

    .PARAMETER Draft
    Open the PR as a draft

    .PARAMETER Base
    Target base branch. Defaults to 'main'.

    .EXAMPLE
    gpr "feat: add claims search endpoint"
    gpr "fix: resolve eligibility timeout" -Draft
    gpr "feat: thing" -Base develop -Body "See ticket JIRA-123"
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$Title,

        [Parameter()]
        [string]$Body,

        [switch]$Draft,

        [Parameter()]
        [string]$Base = "main"
    )

    # Push the branch first so the PR can be created
    $branch = git rev-parse --abbrev-ref HEAD
    git push -u origin $branch

    $ghArgs = @("pr", "create", "--title", $Title, "--base", $Base)

    if ($Draft) { $ghArgs += "--draft" }

    if ($Body) {
        $ghArgs += @("--body", $Body)
    }
    else {
        $ghArgs += "--fill"
    }

    & gh @ghArgs
}

function gprl {
    <#
    .SYNOPSIS
    List open Pull Requests for the current repo

    .EXAMPLE
    gprl
    #>
    gh pr list
}

function gprv {
    <#
    .SYNOPSIS
    View the Pull Request for the current branch

    .PARAMETER Web
    Open in the browser instead of the terminal

    .EXAMPLE
    gprv
    gprv -Web
    #>
    [CmdletBinding()]
    Param(
        [switch]$Web
    )

    if ($Web) {
        gh pr view --web
    }
    else {
        gh pr view
    }
}

function gprc {
    <#
    .SYNOPSIS
    Checkout a Pull Request locally by number

    .DESCRIPTION
    Uses the GitHub CLI to check out a PR branch locally for review

    .PARAMETER PrNumber
    The pull request number to check out

    .EXAMPLE
    gprc 42
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Mandatory = $true, Position = 0)]
        [int]$PrNumber
    )

    gh pr checkout $PrNumber
}

function gstash {
    <#
    .SYNOPSIS
    Stash current working directory changes

    .PARAMETER Message
    Optional label for the stash

    .EXAMPLE
    gstash
    gstash "WIP: auth changes"
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Position = 0)]
        [string]$Message
    )

    if ($Message) {
        git stash push -m $Message
    }
    else {
        git stash push
    }
}

function gstashpop {
    <#
    .SYNOPSIS
    Apply and remove the most recent stash

    .EXAMPLE
    gstashpop
    #>
    git stash pop
}

function gstashl {
    <#
    .SYNOPSIS
    List all stashes

    .EXAMPLE
    gstashl
    #>
    git stash list
}

function gbranches {
    <#
    .SYNOPSIS
    List local branches, sorted by most recently committed

    .EXAMPLE
    gbranches
    #>
    git branch --sort=-committerdate
}

function gcopy {
    <#
    .SYNOPSIS
    Copy the current commit hash to the clipboard

    .PARAMETER Short
    Copy the short (7-char) hash instead of the full hash

    .EXAMPLE
    gcopy
    gcopy -Short
    #>
    [CmdletBinding()]
    Param(
        [switch]$Short
    )

    if ($Short) {
        $hash = git rev-parse --short HEAD
    }
    else {
        $hash = git rev-parse HEAD
    }

    $hash | Set-Clipboard
    Write-Host "$hash (copied to clipboard)"
}
