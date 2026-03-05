function nrd {
    <#
    .SYNOPSIS
    Run the 'dev' npm script

    .EXAMPLE
    nrd
    #>
    npm run dev
}

function nrs {
    <#
    .SYNOPSIS
    Run the 'start' npm script

    .EXAMPLE
    nrs
    #>
    npm run start
}

function nrt {
    <#
    .SYNOPSIS
    Run the 'test' npm script

    .PARAMETER Watch
    Run tests in watch mode

    .PARAMETER Coverage
    Run tests with coverage reporting

    .EXAMPLE
    nrt
    nrt -Watch
    nrt -Coverage
    #>
    [CmdletBinding()]
    Param(
        [switch]$Watch,
        [switch]$Coverage
    )

    if ($Watch) {
        npm run test -- --watch
    }
    elseif ($Coverage) {
        npm run test -- --coverage
    }
    else {
        npm run test
    }
}

function nrb {
    <#
    .SYNOPSIS
    Run the 'build' npm script

    .EXAMPLE
    nrb
    #>
    npm run build
}

function nrl {
    <#
    .SYNOPSIS
    Run the 'lint' npm script

    .PARAMETER Fix
    Auto-fix lint errors where possible

    .EXAMPLE
    nrl
    nrl -Fix
    #>
    [CmdletBinding()]
    Param(
        [switch]$Fix
    )

    if ($Fix) {
        npm run lint -- --fix
    }
    else {
        npm run lint
    }
}

function ni {
    <#
    .SYNOPSIS
    Install npm packages

    .DESCRIPTION
    Runs npm install for all deps, or installs a specific package

    .PARAMETER Package
    Package(s) to install. Omit to install all deps from package.json.

    .PARAMETER Dev
    Save as a devDependency

    .PARAMETER Global
    Install globally

    .EXAMPLE
    ni
    ni axios
    ni jest -Dev
    ni typescript -Global
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Position = 0)]
        [string[]]$Package,

        [switch]$Dev,
        [switch]$Global
    )

    $extraArgs = @()
    if ($Dev) { $extraArgs += '--save-dev' }
    if ($Global) { $extraArgs += '-g' }

    if ($Package) {
        npm install @extraArgs $Package
    }
    else {
        npm install
    }
}

function nci {
    <#
    .SYNOPSIS
    Clean install from package-lock.json (npm ci)

    .DESCRIPTION
    Performs a clean, reproducible install. Faster than npm install in CI
    because it skips dependency resolution.

    .EXAMPLE
    nci
    #>
    npm ci
}

function nun {
    <#
    .SYNOPSIS
    Uninstall an npm package

    .PARAMETER Package
    Package to uninstall

    .EXAMPLE
    nun axios
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$Package
    )

    npm uninstall $Package
}

function nout {
    <#
    .SYNOPSIS
    Check for outdated npm packages

    .EXAMPLE
    nout
    #>
    npm outdated
}

function nup {
    <#
    .SYNOPSIS
    Update npm packages

    .PARAMETER Package
    Specific package to update. Omit to update all packages.

    .EXAMPLE
    nup
    nup axios
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Position = 0)]
        [string]$Package
    )

    if ($Package) {
        npm update $Package
    }
    else {
        npm update
    }
}

function nlg {
    <#
    .SYNOPSIS
    List globally installed npm packages

    .EXAMPLE
    nlg
    #>
    npm list -g --depth=0
}

function nv {
    <#
    .SYNOPSIS
    Show versions of node, npm, and npx

    .EXAMPLE
    nv
    #>
    Write-Host "node  $(node --version)"
    Write-Host "npm   $(npm --version)"
    Write-Host "npx   $(npx --version)"
}

function npx-run {
    <#
    .SYNOPSIS
    Run a local npx binary from node_modules/.bin

    .DESCRIPTION
    Shorthand for running a locally installed CLI tool via npx

    .PARAMETER Command
    The command and arguments to run

    .EXAMPLE
    npx-run jest --verbose
    npx-run tsc --noEmit
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Mandatory = $true, Position = 0, ValueFromRemainingArguments = $true)]
        [string[]]$Command
    )

    npx @Command
}
