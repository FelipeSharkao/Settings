use std/util "path add"

$env.config.show_banner = false

$env.config.history.file_format = "sqlite"
$env.config.history.isolation   = true

$env.SETTINGS = (
    try { open ($env.HOME)/.local/share/settings_path } catch { $"($env.HOME)/Settings" }
)
path add ($env.SETTINGS)/scripts

$env.BROWSER = "zen-browser"

$env.VISUAL     = "nvim"
$env.EDITOR     = "nvim"
$env.GIT_EDITOR = "nvim"

# this is the default, but some applications like sourcekit-lsp require it to be set or
# else they will trash $HOME
$env.XDG_CONFIG_HOME = ($env.HOME)/.config

# Rust
path add ($env.HOME)/.cargo/bin

# Bun
$env.BUN_INSTALL = ($env.HOME)/.bun
path add ($env.BUN_INSTALL)/bin

# Since `open` is a command, auto-complete to opencode is kinda of messy
alias oc = opencode

# Interactive shell config
if $nu.is-interactive {
    $env.config.max_last_result_size = 10mb

    # Restore theme from aether
    sh ~/.config/aether/theme/shell-colors.sh e> /dev/null

    # Cross shell prompt theme
    oh-my-posh init nu --strict --config ($env.SETTINGS)/shell/oh-my-posh.toml

    # Setup fzf. Since nushell don't have eval, adding it to an autoload script is needed
    # Autoloads run right after config, so injections like this works
    try { fzf --nushell | save -f $"($nu.user-autoload-dirs.0)/fzf.nu" }

    # Setup mise. Since nushell don't have eval, adding it to an autoload script is needed
    # Autoloads run right after config, so injections like this works
    try { mise activate nu | save -f $"($nu.user-autoload-dirs.0)/mise.nu" }

    # Setup `ls` colors
    $env.config.hooks.pre_prompt = $env.config.hooks.pre_prompt | append {
        $env.LS_COLORS = (vivid generate ansi)
    }

    # Cool banner
    fastfetch
    print ''
}

# Create a directory and change the current working directory to it.
# Equivalent of Oh My Zsh `take` command, but the name take was already in use.
def --env mkcd [path: directory]: nothing -> nothing {
    mkdir $path
    cd $path
}

# Run yazi and change the current working directory to the last open directory
@complete external
def --env y [...args: string]: nothing -> nothing {
    let tmp = mktemp -t "yazi-cwd.XXXXXX"
    ^yazi ...$args --cwd-file $tmp
    let cwd = (open $tmp)
    if $cwd != $env.PWD and ($cwd | path exists) {
        cd $cwd
    }
    rm -fp $tmp
}

# Dispatch a command and return its PID. This should be builtin but is not.
#
# This works by spawning the command throw a disown sub-shell, so it will inherit only
# the environment variables that can be serialized.
#
# All output, stdout, stderr, exit code and errors will be ignored.
def dispatch [command: string]: any -> int {
    bash -c $'
        nu -c ($command | quote-shell) &>/dev/null &
        PID=$!
        disown
        echo $PID'
    | into int
}

def quote-shell []: string -> string {
    $"'($in | str replace -a "'" "'\\''")'"
}
