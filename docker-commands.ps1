function dps {
    <#
    .SYNOPSIS
    List running Docker containers

    .EXAMPLE
    dps
    #>
    docker ps
}

function dpsa {
    <#
    .SYNOPSIS
    List all Docker containers, including stopped ones

    .EXAMPLE
    dpsa
    #>
    docker ps -a
}

function dlog {
    <#
    .SYNOPSIS
    Tail logs for a Docker container

    .PARAMETER ContainerName
    Name or ID of the container

    .PARAMETER Lines
    Number of recent lines to show before following. Defaults to 50.

    .EXAMPLE
    dlog my-api
    dlog my-api -Lines 100
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$ContainerName,

        [Parameter()]
        [int]$Lines = 50
    )

    docker logs --tail $Lines -f $ContainerName
}

function dsh {
    <#
    .SYNOPSIS
    Open an interactive shell inside a running container

    .DESCRIPTION
    Tries bash first, falls back to sh if bash is unavailable

    .PARAMETER ContainerName
    Name or ID of the container

    .EXAMPLE
    dsh my-api
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$ContainerName
    )

    docker exec -it $ContainerName bash 2>$null
    if ($LASTEXITCODE -ne 0) {
        docker exec -it $ContainerName sh
    }
}

function dstart {
    <#
    .SYNOPSIS
    Start a stopped Docker container

    .PARAMETER ContainerName
    Name or ID of the container to start

    .EXAMPLE
    dstart my-api
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$ContainerName
    )

    docker start $ContainerName
}

function dstop {
    <#
    .SYNOPSIS
    Stop a running Docker container

    .PARAMETER ContainerName
    Name or ID of the container to stop

    .EXAMPLE
    dstop my-api
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$ContainerName
    )

    docker stop $ContainerName
}

function dstopall {
    <#
    .SYNOPSIS
    Stop all currently running Docker containers

    .EXAMPLE
    dstopall
    #>
    $running = docker ps -q
    if ($running) {
        docker stop $running
    }
    else {
        Write-Host "No running containers."
    }
}

function dclean {
    <#
    .SYNOPSIS
    Remove stopped containers and dangling images

    .DESCRIPTION
    Prunes stopped containers and dangling (untagged) images to free up disk space

    .EXAMPLE
    dclean
    #>
    Write-Host "Removing stopped containers..."
    docker container prune -f
    Write-Host "Removing dangling images..."
    docker image prune -f
}

function dprune {
    <#
    .SYNOPSIS
    Full Docker system prune

    .DESCRIPTION
    Removes all stopped containers, unused networks, dangling images, and build
    cache. Prompts for confirmation before proceeding.

    .EXAMPLE
    dprune
    #>
    [string]$response = Read-Host -Prompt "WARNING: This will remove all stopped containers, unused networks, dangling images, and build cache. Type 'YES' to continue."
    if ($response -notlike 'YES') {
        return
    }

    docker system prune -f
}

function dup {
    <#
    .SYNOPSIS
    Start services via docker compose (detached)

    .PARAMETER File
    Path to an alternate compose file. Defaults to docker-compose.yml.

    .PARAMETER Service
    Optional specific service to start. Starts all if omitted.

    .EXAMPLE
    dup
    dup -File docker-compose.local.yml
    dup -Service api
    #>
    [CmdletBinding()]
    Param(
        [Parameter()]
        [string]$File = "docker-compose.yml",

        [Parameter(Position = 0)]
        [string]$Service
    )

    if ($Service) {
        docker compose -f $File up -d $Service
    }
    else {
        docker compose -f $File up -d
    }
}

function ddown {
    <#
    .SYNOPSIS
    Stop and remove containers via docker compose

    .PARAMETER File
    Path to an alternate compose file. Defaults to docker-compose.yml.

    .EXAMPLE
    ddown
    ddown -File docker-compose.local.yml
    #>
    [CmdletBinding()]
    Param(
        [Parameter()]
        [string]$File = "docker-compose.yml"
    )

    docker compose -f $File down
}

function drebuild {
    <#
    .SYNOPSIS
    Rebuild and restart a docker compose service

    .DESCRIPTION
    Stops the service, rebuilds its image without cache, and starts it again

    .PARAMETER ServiceName
    Name of the docker compose service to rebuild

    .EXAMPLE
    drebuild api
    #>
    [CmdletBinding()]
    Param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$ServiceName
    )

    docker compose stop $ServiceName
    docker compose build --no-cache $ServiceName
    docker compose up -d $ServiceName
}

function dimages {
    <#
    .SYNOPSIS
    List local Docker images

    .EXAMPLE
    dimages
    #>
    docker images
}
