# -------------------- Plugins --------------------
source ~/.zsh_custom/zsh-autosuggestions/zsh-autosuggestions.zsh
source ~/.zsh_custom/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# -------------------- Homebrew --------------------
eval "$(/opt/homebrew/bin/brew shellenv)"

# -------------------- Starship Prompt --------------------
eval "$(starship init zsh)"

# -------------------- FZF --------------------
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

find_files="fd --type f --hidden --follow --exclude .git"
find_directories="fd --type d --hidden --follow --exclude .git"

export FZF_DEFAULT_COMMAND="$find_files"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND="$find_directories"
export FZF_CTRL_R_OPTS="--no-preview"

export FZF_DEFAULT_OPTS="$(paste -sd' ' ~/.config/fzf/tokyonight)"
export FZF_DEFAULT_OPTS="$FZF_DEFAULT_OPTS --preview 'bat --color=always {}'"

# Git: checkout branch using fzf
gcof() {
  local branch
  branch=$(git branch --all | sed 's/^[* ] //' | fzf) || return
  branch=${branch#remotes/origin/}
  git checkout "$branch"
}

# -------------------- Bat --------------------
export BAT_THEME="tokyonight_night"

# -------------------- Aliases --------------------
alias c="clear"
alias v="nvim"

alias rz="source ~/.zshrc"
alias cz="cd ~/Workplace/Karhdo/dotfiles && v .zshrc"
alias cv="cd ~/Workplace/Karhdo/dotfiles && v .config/nvim/init.lua"
alias ca="cd ~/.aws && v credentials"

alias zw="cd ~/Workplace"
alias zs="cd ~/Workplace/Spartan"
alias zd="cd ~/Workplace/Karhdo/dotfiles"

alias ls="eza --icons=always"
alias la="eza -la --icons=always"

alias lzd="lazydocker"

# -------------------- Key Bindings --------------------
bindkey '^[[A' history-search-backward
bindkey '^[[B' history-search-forward

# Shift+Tab: accept the zsh-autosuggestions hint (Tab stays as normal fzf completion)
bindkey '^[[Z' autosuggest-accept

# -------------------- PATH --------------------
export EDITOR="nvim"
export VISUAL="nvim"
# Read lazygit config from the dotfiles repo (~/.config is symlinked to it).
# Only the config file moves here; lazygit state stays in its default dir.
export LG_CONFIG_FILE="$HOME/.config/lazygit/config.yml"
export PATH="$HOME/.cargo/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.local/share/nvim/mason/bin:$PATH"
export PATH="/usr/local/bin:$PATH"

# -------------------- Tools Init --------------------
eval "$(fnm env --use-on-cd --shell zsh)"
eval "$(zoxide init zsh)"

# Go
env_path=$(go env GOPATH)/bin
export PATH=$PATH:$env_path

# Java
export JAVA_HOME=$(/usr/libexec/java_home -v 25)
export PATH=$JAVA_HOME/bin:$PATH

# direnv
export DIRENV_LOG_FORMAT=""
eval "$(direnv hook zsh)"
export PATH="/opt/homebrew/opt/libpq/bin:$PATH"

# Docker: the engine runs in Colima's VM (`colima start` / `colima stop`), not Docker Desktop.
# Testcontainers ignores Docker contexts and reads DOCKER_HOST; the override is the socket's
# path inside the VM, which it mounts into its Ryuk cleanup container.
export DOCKER_HOST="unix://$HOME/.colima/default/docker.sock"
export TESTCONTAINERS_DOCKER_SOCKET_OVERRIDE=/var/run/docker.sock

# Machine-local settings and secrets, kept out of this public repo
[ -f ~/.zshrc.local ] && source ~/.zshrc.local
