# posh-profile

Commands from my PowerShell Profile

## Files

| File | Description |
|------|-------------|
| `alias.ps1` | Short aliases for common commands |
| `navigation-commands.ps1` | Directory navigation shortcuts |
| `git-commands.ps1` | Core git shortcuts (`gs`, `gp`, `gco`, `gbd`, `gclean`, `gitoops`, `gitnuke`) |
| `github-commands.ps1` | Extended git + GitHub CLI workflow commands |
| `docker-commands.ps1` | Docker and docker compose shortcuts |
| `npm-commands.ps1` | npm / Node.js workflow shortcuts |
| `dev-utilities.ps1` | General developer utilities |

---

## git-commands.ps1

| Command | Description |
|---------|-------------|
| `repos` | `cd` to `D:\Repos\` |
| `repo <name>` | `cd` into a repo under `D:\Repos\` (tab-complete enabled) |
| `gs` | `git status` |
| `gp` | `git pull` |
| `gco <branch>` | `git checkout <branch>` |
| `gbd <branch>` | `git branch -D <branch>` |
| `gclean` | Prune remote-tracking branches and delete local branches that are gone |
| `gitoops [-NumberOfCommits n]` | Undo the last n commits (default 1) via `git reset` |
| `gitnuke <branch>` | Hard-reset a local branch to match its remote (prompts for confirmation) |

## github-commands.ps1

| Command | Description |
|---------|-------------|
| `gnb <branch>` | Create and switch to a new branch |
| `gadd [path]` | Stage files (defaults to `.`) |
| `gcm "message"` | Commit staged changes |
| `gac "message"` | Stage everything and commit in one step |
| `gpush` | Push current branch to origin (sets upstream) |
| `gpushf` | Force push with lease (prompts for confirmation) |
| `glog [-Lines n]` | Pretty git log graph (default 20 commits) |
| `gdiff [-BaseBranch main]` | Diff current branch against a base branch |
| `grebase [-BaseBranch main]` | Fetch + rebase current branch onto a base branch |
| `gstash ["message"]` | Stash working directory changes |
| `gstashpop` | Pop the most recent stash |
| `gstashl` | List all stashes |
| `gbranches` | List local branches sorted by most recent commit |
| `gcopy [-Short]` | Copy the current commit hash to clipboard |
| `gpr "title" [-Draft] [-Base main] [-Body "..."]` | Create a GitHub PR (requires `gh` CLI) |
| `gprl` | List open PRs for the current repo |
| `gprv [-Web]` | View the current branch's PR (or open in browser) |
| `gprc <number>` | Check out a PR locally by PR number |

## docker-commands.ps1

| Command | Description |
|---------|-------------|
| `dps` | `docker ps` (running containers) |
| `dpsa` | `docker ps -a` (all containers) |
| `dimages` | `docker images` |
| `dlog <container> [-Lines n]` | Follow container logs (default tail 50) |
| `dsh <container>` | Shell into a container (bash → sh fallback) |
| `dstart <container>` | Start a stopped container |
| `dstop <container>` | Stop a running container |
| `dstopall` | Stop all running containers |
| `dclean` | Remove stopped containers and dangling images |
| `dprune` | Full `docker system prune` (prompts for confirmation) |
| `dup [-File …] [-Service …]` | `docker compose up -d` |
| `ddown [-File …]` | `docker compose down` |
| `drebuild <service>` | Stop, rebuild (no cache), and restart a compose service |

## npm-commands.ps1

| Command | Description |
|---------|-------------|
| `nrd` | `npm run dev` |
| `nrs` | `npm run start` |
| `nrt [-Watch] [-Coverage]` | `npm run test` |
| `nrb` | `npm run build` |
| `nrl [-Fix]` | `npm run lint` |
| `ni [package] [-Dev] [-Global]` | `npm install` |
| `nci` | `npm ci` (clean install) |
| `nun <package>` | `npm uninstall <package>` |
| `nout` | `npm outdated` |
| `nup [package]` | `npm update` |
| `nlg` | `npm list -g --depth=0` |
| `nv` | Show node, npm, and npx versions |
| `npx-run <cmd> [args]` | Run a local npx binary |

## dev-utilities.ps1

| Command | Description |
|---------|-------------|
| `killport <port>` | Kill the process listening on a port |
| `portcheck <port>` | Show which process is on a port |
| `ports` | List all listening ports with owning processes |
| `jsonformat <json>` | Pretty-print a JSON string (pipeline-friendly) |
| `uuid` | Generate a UUID v4 and copy to clipboard |
| `base64encode <text>` | Base64-encode a string |
| `base64decode <text>` | Decode a Base64 string |
| `envget <name>` | Get an environment variable's value |
| `envset <name> <value>` | Persistently set a User-scoped environment variable |
| `envlist [filter]` | List environment variables (optional name filter) |
| `touch <path>` | Create an empty file or update its timestamp |
| `which <command>` | Find the full path to a command |
| `cpy <text>` | Copy text to clipboard (pipeline-friendly) |
| `hashfile <path> [-Algorithm SHA256]` | Hash a file |
| `hosts` | Open the Windows hosts file in VS Code Insiders |
| `reload` | Re-source the PowerShell profile without restarting |
| `grep <pattern> [path]` | Recursive file content search via `Select-String` |
| `sysinfo` | Quick CPU / memory / disk usage summary |
