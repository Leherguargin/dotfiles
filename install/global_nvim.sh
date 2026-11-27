#!/bin/bash

set -euo pipefail

echo "before"
echo "$1" # dokończyć ten skrypt i updateowanie nvim'a i jego konfiguracje z kickstart.nvim
echo "after" # doinstalować shellcheck.net jako bash-language-server czy jakoś jako code analizer do basha

if [[ -z "$1" -a "$1" == "--latest" ]]; then
    LATEST_VERSION="$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/neovim/neovim/releases/latest | awk -F'/' '{print $NF}')"
    echo "nvim latest: ${LATEST_VERSION}"
    exit 0
fi

if [[ "$EUID" -ne 0 ]]; then
    echo "run this script with sudo: \`sudo ./global_nvim.sh\`!"
    exit 1
fi

if command -v nvim >/dev/null 2>&1; then
    echo "nvim is already installed ($(nvim --version | head -n 1))"
    # todo: update
    exit 0
fi

if [[ -e /opt/nvim ]]; then
    echo "/opt/nvim already exists! Aborting."
    exit 0
fi

printf "\033[35m -------------------- install nvim globally in /opt/nvim -------------------- \033[0m\n"

ARCH="$(uname -m)"
if [[ "${ARCH}" == "x86_64" ]]; then
    NVIM_PKG="nvim-linux-x86_64.tar.gz"
elif [[ "${ARCH}" == "aarch64" || "${ARCH}" == "arm64" ]]; then
    NVIM_PKG="nvim-linux-arm64.tar.gz"
else
    echo "Unknown arch: ${ARCH}" >&2
    exit 1
fi

if command -v apt >/dev/null 2>&1; then
    printf "\033[35m installing required dependencies on debian (apt) \033[0m\n"
    apt update
    apt install -y make gcc ripgrep fd-find unzip git xclip curl
elif command -v dnf >/dev/null 2>&1; then
    echo "installing required dependencies on fedora (dnf)"
    echo "not yet implemented"
    return 1
    # dnf update
    # dnf install #todo for fedora
else
    echo "unknown package manager. Aborting"
    return 1
fi

printf "\033[35m installing ${NVIM_PKG} from github releases \033[0m\n"
mkdir -p /opt/nvim
chmod a+rX /opt/nvim
cd /opt/nvim
curl -LO "https://github.com/neovim/neovim/releases/latest/download/${NVIM_PKG}" 
tar -C /opt/nvim --strip-components 1 -xzf "${NVIM_PKG}"
ln -sf /opt/nvim/bin/nvim /usr/local/bin
rm -rf ${NVIM_PKG}

printf "\033[35m Done, nvim installed globally in /opt/nvim. \033[0m\n"
