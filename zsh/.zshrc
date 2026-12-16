# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time Oh My Zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME="robbyrussell"

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(git archlinux)

source $ZSH/oh-my-zsh.sh

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='nvim'
# fi
export EDITOR="nvim"
export VISUAL="nvim"

# Compilation flags
# export ARCHFLAGS="-arch $(uname -m)"

# Set personal aliases, overriding those provided by Oh My Zsh libs,
# plugins, and themes. Aliases can be placed here, though Oh My Zsh
# users are encouraged to define aliases within a top-level file in
# the $ZSH_CUSTOM folder, with .zsh extension. Examples:
# - $ZSH_CUSTOM/aliases.zsh
# - $ZSH_CUSTOM/macos.zsh
# For a full list of active aliases, run `alias`.
#
# Example aliases
alias zshconfig="nvim ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"
alias vim="nvim"

alias reload="source ~/.zshrc"

alias run-resona-dev="SDL_VIDEODRIVER=x11 SDL_VIDEO_X11_NET_WM_PING=0 /Mergen/UnrealEngine-5.9/Engine/Binaries/Linux/UnrealEditor \"/home/ilbey/Projects/unreal/Project-Resona/ProjectResona.uproject\""

alias esp-init-env="export PATH='$PATH:$HOME/esp/xtensa-esp323-elf/bin'"
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.cargo/bin:$PATH"

# opencode
export PATH=/home/ilbey/.opencode/bin:$PATH

export PATH="$HOME/worldbanc/private/bin:$PATH"
export PATH=$PATH:$HOME/go/bin

# Generated for envman. Do not edit.
[ -s "$HOME/.config/envman/load.sh" ] && source "$HOME/.config/envman/load.sh"

export SSH_AUTH_SOCK=/home/ilbey/.bitwarden-ssh-agent.sock

# bun completions
[ -s "/home/ilbey/.bun/_bun" ] && source "/home/ilbey/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

export XDG_DATA_DIRS="/var/lib/flatpak/exports/share:$HOME/.local/share/flatpak/exports/share${XDG_DATA_DIRS:+:$XDG_DATA_DIRS}"

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# Install Bun dependencies using the active GitHub CLI auth token.
bun-install-gh() {
  if ! command -v gh >/dev/null 2>&1; then
    printf '%s\n' 'gh is not installed or not on PATH.' >&2
    return 1
  fi

  if ! command -v bun >/dev/null 2>&1; then
    printf '%s\n' 'bun is not installed or not on PATH.' >&2
    return 1
  fi

  local token
  if ! token="$(gh auth token 2>/dev/null)"; then
    printf '%s\n' 'Could not read GitHub auth token. Run: gh auth login' >&2
    return 1
  fi

  NODE_AUTH_TOKEN="$token" bun install "$@"
}

initiate-android-camera() {
    # 1. Set variables with default fallback values
    # If $1 (first argument) is empty, default to "camera"
    # If $2 (second argument) is empty, default to "/dev/video0"
    local video_source="${1:-camera}"
    local v4l2_sink="${2:-/dev/video0}"

    # 2. Define required packages for Arch Linux
    local required_pkgs=(scrcpy android-tools v4l2loopback-dkms linux-headers)
    local missing_pkgs=()

    # Check which packages are missing
    for pkg in "${required_pkgs[@]}"; do
        if ! pacman -Qi "$pkg" &> /dev/null; then
            missing_pkgs+=("$pkg")
        fi
    done

    # 3. Install missing dependencies if any are found
    if (( ${#missing_pkgs[@]} > 0 )); then
        echo "Missing dependencies detected. Installing: ${missing_pkgs[*]}"
        # Prompt for sudo password to install via pacman
        sudo pacman -S --needed --noconfirm "${missing_pkgs[@]}" || {
            echo "Installation failed. Aborting."
            return 1
        }
    fi

    # 4. Check if the virtual camera kernel module is loaded
    if ! lsmod | grep -q "^v4l2loopback"; then
        echo "Virtual camera module not found. Loading v4l2loopback..."
        sudo modprobe v4l2loopback exclusive_caps=1 card_label="Android_Camera" || {
            echo "Failed to load v4l2loopback. You might need to reboot if you recently updated your kernel."
            return 1
        }
    fi

    # 5. Check if the Android device is connected and authorized
    echo "Checking ADB connection..."
    adb start-server &> /dev/null

    # get-state returns "device" if successfully connected and authorized
    local adb_state=$(adb get-state 2>/dev/null)
    if [[ "$adb_state" != "device" ]]; then
        echo "Error: No Android device detected or unauthorized."
        echo "Please ensure the phone is plugged in, unlocked, and USB Debugging is allowed."
        return 1
    fi

    # 6. Execute scrcpy with the passed (or default) arguments
    echo "Starting stream: Source -> $video_source | Sink -> $v4l2_sink"
    scrcpy --video-source="$video_source" --camera-size=1920x1080 --v4l2-sink="$v4l2_sink" --no-video-playback --no-audio
}


# Added by Antigravity CLI installer
export PATH="/home/ilbey/.local/bin:$PATH"

# Flutter/Android toolchain (remove: ~/.local/share/flutter-toolchain/uninstall.sh)
[ -f "$HOME/.local/share/flutter-toolchain/env.sh" ] && source "$HOME/.local/share/flutter-toolchain/env.sh"
