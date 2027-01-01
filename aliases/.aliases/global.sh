alias tree='tree -l'
alias c='clear'
if command -v batcat >/dev/null 2>&1; then
    alias bat='batcat'
fi

alias l='ls -lFh' # list only undotted files, size of files with prefix for humans (K, M, G), additional info after name for type of file (/ katalog, * executable, @ link, | pipe), sorted by name
alias ll='ls -AlFh' # same, but with dotted files without . and ..
alias lt='ls -AlFht' # same, but sorted by modification date
alias ltr='ls -AlFhtr' # same, but sorted in reversed order by date

# omz aliases:
# alias l='ls -lah' # list all files (. .. .*), size of files with prefix for humans
# alias la='ls -lAh' # list almoust-all files (.*), size of files with prefix for humans
# alias ll='ls -lh' # list only undotted files, size of files with prefix for humans
# alias ls='ls --color=tty' # colored output of ls
# alias lsa='ls -lah' # same as 'l'

GREP_FLAGS='--color=auto --exclude-dir={.bzr,CVS,.git,.hg,.svn,.idea,.tox,.venv,venv}'
alias grep="grep $GREP_FLAGS"
alias egrep="grep -E $GREP_FLAGS" # extended regular expressions (+?| work without backslash)
alias fgrep="grep -F $GREP_FLAGS" # fixed strings (no regex, exact string matching)

if command -v fdfind >/dev/null 2>&1; then
    alias fd='fdfind'
fi

if command -v eza &> /dev/null; then
    alias ls='eza --icons --group-directories-first' # icons, dirs first
    alias ll='eza -lh --icons --git --header --group-directories-first' # size, modbits, git, column headers
    alias la='eza -lah --icons --git --header --group-directories-first' # with hidden files
    alias tree='eza --tree --icons --git-ignore' # tree view
fi

alias gui='sudo systemctl isolate graphical.target' # for set to boot gui as default: 'sudo systemctl set-default graphical.target'
alias cli='sudo systemctl isolate multi-user.target'
alias unlock='loginctl unlock-session 1' # for bugged KDE plasma

if command -v apt >/dev/null 2>&1; then
    alias update='sudo apt update && sudo apt full-upgrade -y'
elif command -v dnf >/dev/null 2>&1; then
    alias update='sudo dnf update'
elif command -v pacman >/dev/null 2>&1; then
    alias update='sudo pacman -Syu'
else
    echo "cannot find any known package manager!"
    exit 1
fi

# MUST BE HERE FOR GLOBAL SDKMAN TO WORK
if [[ -f /etc/profile.d/sdkman.sh ]]; then
    source /etc/profile.d/sdkman.sh
else
    if [[ -e "$HOME/.sdkman" ]]; then
        export SDKMAN_DIR="$HOME/.sdkman"
        [[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"
    fi
fi

# MUST BE HERE FOR GLOBAL PYENV TO WORK
if [[ -f /etc/profile.d/pyenv.sh ]]; then
    source /etc/profile.d/pyenv.sh
    pyenv() {
        if [[ "$1" == "install" ]]; then
            local free_tmp_mb
            free_tmp_mb=$(df -Pm /tmp 2>/dev/null | awk 'NR==2 {print $4}')
            local limit=3000

            if [[ -z "$free_tmp_mb" || "$free_tmp_mb" -lt "$limit" ]]; then
                local new_temp="${XDG_CACHE_HOME:-$HOME/.cache}/pyenv-tmp"
                echo "[pyenv-wrapper] Free space in /tmp is ${free_tmp_mb:-0} MB (limit: ${limit} MB). Redirecting to $new_temp"
                mkdir -p "$new_temp"
                TMPDIR="$new_temp" command pyenv "$@"
                local return_code=$?
                rmdir "$new_temp" 2>/dev/null
                return "$return_code"
            fi
        fi

        command pyenv "$@"
    }
fi

# MUST BE HERE FOR GLOBAL NVIM TO WORK
if command -v nvim >/dev/null 2>&1; then
    if [[ -e "$HOME/.config/nvim-kickstart" ]]; then
        alias kick='NVIM_APPNAME=nvim-kickstart nvim'
    fi

    if [[ -e "$HOME/.config/nvim-astro" ]]; then
        alias astro='NVIM_APPNAME=nvim-astro nvim'
    fi

    if [[ -e "$HOME/.config/nvim-lazy" ]]; then
        alias lazy='NVIM_APPNAME=nvim-lazy nvim'
    fi

    if [[ -e "$HOME/.config/nvim-nvchad" ]]; then
        alias nvchad='NVIM_APPNAME=nvim-nvchad nvim'
    fi
fi
