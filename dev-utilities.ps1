function killport {
    <#
    .SYNOPSIS
    Kill the process listening on a given TCP port

    .PARAMETER Port
    The port number to free up

    .EXAMPLE
    killport 3000
    killport 8080
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Mandatory = $true, Position = 0)]
        [int]$Port
    )

    $connection = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
    if (-not $connection) {
        Write-Host "Nothing is listening on port $Port."
        return
    }

    $pid = $connection.OwningProcess | Select-Object -First 1
    $proc = Get-Process -Id $pid -ErrorAction SilentlyContinue
    Write-Host "Killing '$($proc.Name)' (PID: $pid) on port $Port..."
    Stop-Process -Id $pid -Force
    Write-Host "Done."
}

function portcheck {
    <#
    .SYNOPSIS
    Check which process is listening on a given port

    .PARAMETER Port
    The port number to inspect

    .EXAMPLE
    portcheck 3000
    portcheck 8080
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Mandatory = $true, Position = 0)]
        [int]$Port
    )

    $connection = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
    if (-not $connection) {
        Write-Host "Nothing is listening on port $Port."
        return
    }

    $pid = $connection.OwningProcess | Select-Object -First 1
    $proc = Get-Process -Id $pid -ErrorAction SilentlyContinue
    Write-Host "Port $Port is in use by '$($proc.Name)' (PID: $pid)"
}

function ports {
    <#
    .SYNOPSIS
    List all listening TCP ports with their owning processes

    .EXAMPLE
    ports
    #>
    Get-NetTCPConnection -State Listen |
        Select-Object LocalPort, OwningProcess |
        Sort-Object LocalPort |
        ForEach-Object {
            $proc = Get-Process -Id $_.OwningProcess -ErrorAction SilentlyContinue
            [PSCustomObject]@{
                Port    = $_.LocalPort
                PID     = $_.OwningProcess
                Process = $proc.Name
            }
        } |
        Format-Table -AutoSize
}

function jsonformat {
    <#
    .SYNOPSIS
    Pretty-print a JSON string

    .DESCRIPTION
    Parses a JSON string and outputs it with indentation. Accepts pipeline input.

    .PARAMETER Json
    The JSON string to format

    .EXAMPLE
    jsonformat '{"foo":"bar","baz":1}'
    curl https://api.example.com/data | jsonformat
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [string]$Json
    )

    $Json | ConvertFrom-Json | ConvertTo-Json -Depth 100
}

function uuid {
    <#
    .SYNOPSIS
    Generate a new UUID v4 and copy it to the clipboard

    .EXAMPLE
    uuid
    #>
    $newUuid = [System.Guid]::NewGuid().ToString()
    $newUuid | Set-Clipboard
    Write-Host "$newUuid (copied to clipboard)"
}

function base64encode {
    <#
    .SYNOPSIS
    Base64-encode a UTF-8 string

    .PARAMETER Text
    The string to encode. Also accepts pipeline input.

    .EXAMPLE
    base64encode "hello world"
    "secret value" | base64encode
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [string]$Text
    )

    [System.Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes($Text))
}

function base64decode {
    <#
    .SYNOPSIS
    Decode a Base64-encoded string

    .PARAMETER Text
    The Base64 string to decode. Also accepts pipeline input.

    .EXAMPLE
    base64decode "aGVsbG8gd29ybGQ="
    $encoded | base64decode
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [string]$Text
    )

    [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String($Text))
}

function envget {
    <#
    .SYNOPSIS
    Get the value of an environment variable

    .PARAMETER Name
    Name of the environment variable

    .EXAMPLE
    envget PATH
    envget MY_API_KEY
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$Name
    )

    [System.Environment]::GetEnvironmentVariable($Name)
}

function envset {
    <#
    .SYNOPSIS
    Persistently set a user-scoped environment variable

    .DESCRIPTION
    Sets the variable at the User scope so it survives across terminal sessions,
    and also applies it to the current session immediately.

    .PARAMETER Name
    Name of the environment variable

    .PARAMETER Value
    Value to assign

    .EXAMPLE
    envset MY_API_KEY "abc123"
    envset NODE_ENV "development"
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$Name,

        [Parameter(Mandatory = $true, Position = 1)]
        [string]$Value
    )

    [System.Environment]::SetEnvironmentVariable($Name, $Value, [System.EnvironmentVariableTarget]::User)
    Set-Item "env:$Name" $Value
    Write-Host "Set $Name in User environment."
}

function envlist {
    <#
    .SYNOPSIS
    List environment variables, with optional name filter

    .PARAMETER Filter
    Substring to filter variable names by (case-insensitive)

    .EXAMPLE
    envlist
    envlist AWS
    envlist NODE
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Position = 0)]
        [string]$Filter
    )

    if ($Filter) {
        Get-ChildItem env: | Where-Object { $_.Name -like "*$Filter*" } | Sort-Object Name | Format-Table -AutoSize
    }
    else {
        Get-ChildItem env: | Sort-Object Name | Format-Table -AutoSize
    }
}

function touch {
    <#
    .SYNOPSIS
    Create an empty file, or update the timestamp of an existing one (Unix-style)

    .PARAMETER Path
    Path to the file

    .EXAMPLE
    touch newfile.txt
    touch src/index.js
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$Path
    )

    if (Test-Path $Path) {
        (Get-Item $Path).LastWriteTime = Get-Date
    }
    else {
        New-Item -ItemType File -Path $Path | Out-Null
        Write-Host "Created $Path"
    }
}

function which {
    <#
    .SYNOPSIS
    Find the full path to a command (Unix-style 'which')

    .PARAMETER Command
    The command name to locate

    .EXAMPLE
    which node
    which git
    which dotnet
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$Command
    )

    (Get-Command $Command -ErrorAction SilentlyContinue).Source
}

function cpy {
    <#
    .SYNOPSIS
    Copy text to the clipboard

    .DESCRIPTION
    Useful for piping command output to the clipboard. Also accepts a direct value.

    .PARAMETER Text
    Text to copy. Also accepts pipeline input.

    .EXAMPLE
    cpy "some text"
    git rev-parse HEAD | cpy
    cat .\config.json | cpy
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [string]$Text
    )

    $Text | Set-Clipboard
    Write-Host "Copied to clipboard."
}

function hashfile {
    <#
    .SYNOPSIS
    Compute the hash of a file

    .PARAMETER FilePath
    Path to the file to hash

    .PARAMETER Algorithm
    Hash algorithm. Defaults to SHA256.

    .EXAMPLE
    hashfile .\package.json
    hashfile .\app.exe -Algorithm MD5
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$FilePath,

        [Parameter()]
        [ValidateSet("SHA1", "SHA256", "SHA384", "SHA512", "MD5")]
        [string]$Algorithm = "SHA256"
    )

    Get-FileHash -Path $FilePath -Algorithm $Algorithm | Select-Object Algorithm, Hash, Path
}

function hosts {
    <#
    .SYNOPSIS
    Open the Windows hosts file in VS Code Insiders

    .EXAMPLE
    hosts
    #>
    code-insiders.cmd "C:\Windows\System32\drivers\etc\hosts"
}

function reload {
    <#
    .SYNOPSIS
    Reload the PowerShell profile without restarting the terminal

    .EXAMPLE
    reload
    #>
    . $PROFILE
    Write-Host "Profile reloaded."
}

function grep {
    <#
    .SYNOPSIS
    Search file content recursively (wraps Select-String)

    .DESCRIPTION
    A Unix-like grep for PowerShell. Searches the current directory recursively
    by default.

    .PARAMETER Pattern
    The regex or literal pattern to search for

    .PARAMETER Path
    File glob to search within. Defaults to all files (*.*).

    .PARAMETER Recursive
    Search subdirectories recursively. Defaults to true.

    .PARAMETER CaseSensitive
    Make the search case-sensitive

    .EXAMPLE
    grep "TODO"
    grep "apiKey" -Path "*.ts"
    grep "console.log" -Path "src/**/*.js"
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$Pattern,

        [Parameter(Position = 1)]
        [string]$Path = "*.*",

        [switch]$CaseSensitive
    )

    $params = @{
        Pattern   = $Pattern
        Path      = $Path
        Recurse   = $true
        ErrorAction = 'SilentlyContinue'
    }

    if ($CaseSensitive) {
        $params['CaseSensitive'] = $true
    }

    Select-String @params | Select-Object Filename, LineNumber, Line
}

function sysinfo {
    <#
    .SYNOPSIS
    Display a quick summary of system resource usage

    .DESCRIPTION
    Shows CPU usage, available memory, and disk usage for the C: drive

    .EXAMPLE
    sysinfo
    #>
    $cpu = (Get-CimInstance -ClassName Win32_Processor | Measure-Object -Property LoadPercentage -Average).Average
    $mem = Get-CimInstance -ClassName Win32_OperatingSystem
    $disk = Get-PSDrive C

    $memUsedGB = [math]::Round(($mem.TotalVisibleMemorySize - $mem.FreePhysicalMemory) / 1MB, 1)
    $memTotalGB = [math]::Round($mem.TotalVisibleMemorySize / 1MB, 1)
    $diskUsedGB = [math]::Round($disk.Used / 1GB, 1)
    $diskFreeGB = [math]::Round($disk.Free / 1GB, 1)

    Write-Host "CPU:    $cpu%"
    Write-Host "Memory: $memUsedGB GB / $memTotalGB GB used"
    Write-Host "Disk C: $diskUsedGB GB used, $diskFreeGB GB free"
}
