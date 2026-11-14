if [[ command -v apt >/dev/null 2>&1 ]]; then
    alias update='sudo apt update && sudo apt full-upgrade -y' # debian
elif
    # fedora
elif
    # arch
elif
    # gentoo
fi

alias rd='rmdir'
alias md='mkdir -p'

mkcd () {
        mkdir -p $@ && cd ${@:$#}
}

takedir () {
        mkdir -p $@ && cd ${@:$#}
}

takegit () {
        git clone "$1"
        cd "$(basename ${1%%.git})"
}

takeurl () {
        local data thedir
        data="$(mktemp)"
        curl -L "$1" > "$data"
        tar xf "$data"
        thedir="$(tar tf "$data" | head -n 1)"
        rm "$data"
        cd "$thedir"
}

takezip () {
        local data thedir
        data="$(mktemp)"
        curl -L "$1" > "$data"
        unzip "$data" -d "./"
        thedir="$(unzip -l "$data" | awk 'NR==4 {print $4}' | sed 's/\/.*//')"
        rm "$data"
        cd "$thedir"
}

take () {
    if [[ $1 =~ ^(https?|ftp).*\.(tar\.(gz|bz2|xz)|tgz)$ ]]; then
            takeurl "$1"
    elif [[ $1 =~ ^(https?|ftp).*\.(zip)$ ]]
    then
            takezip "$1"
    elif [[ $1 =~ ^([A-Za-z0-9]\+@|https?|git|ssh|ftps?|rsync).*\.git/?$ ]]
    then
            takegit "$1"
    else
            takedir "$@"
    fi
}

readln() {
    grep "$1" | head -n 1
}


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

# MUST BE HERE FOR GLOBAL NVIM TO WORD
if command -v nvim >/dev/null 2>&1; then
    alias nvim='nvim'

    if [[ -e ~/.config/nvim-astronvim ]]; then
        alias astro='NVIM_APPNAME=nvim-astro nvim'
    fi

    if [[ -e ~/.config/nvim-lazyvim ]]; then
        alias lv='NVIM_APPNAME=nvim-lazyvim nvim'
    fi

    if [[ -e ~/.config/nvim-nvchad ]]; then
        alias nc='NVIM_APPNAME=nvim-nvchad nvim'
    fi
fi
