
DOTFILESPATH=$HOME/.dotfiles/


_load_settings() {
    _dir="$1"
    if [ ! -d "$_dir" ]; then
       return 1
    fi

    for config in "$_dir"/**/*(N-.); do
        case "$config" in
            *.zwc)
                :
                ;;
            *)
                . $config
                ;;
        esac
    done
}
_load_settings "${DOTFILESPATH}/zsh"



#----- direnv
if [ -e "$(which direnv)" ]; then
    eval "$(direnv hook zsh)"
else
    cat <<_EOF
direnv is not installed. Don't you need?
$ sudo apt install direnv
_EOF
fi

export PATH="$HOME/.local/bin:$PATH"

##----- anyenv
#if [ -d "$HOME/.anyenv/bin" ]; then
#    export PATH="$HOME/.anyenv/bin:$PATH"
#    eval "$(anyenv init -)"
#else
#    git clone https://github.com/anyenv/anyenv ~/.anyenv
#    export PATH="$HOME/.anyenv/bin:$PATH"
#    anyenv install --force-init
#    anyenv install pyenv
#    exec $SHELL -l
#fi

##----- asdf
#if [ -d "$HOME/.asdf" ]; then
#    source $HOME/.asdf/asdf.sh
##    fpath=(${ASDF_DIR}/completions $fpath)
##    # initialise completions with ZSH's compinit
##    autoload -Uz compinit
##    compinit
#else
#    # https://asdf-vm.com/#/core-manage-asdf
#    git clone https://github.com/asdf-vm/asdf.git $HOME/.asdf --branch v0.8.1
#    cat <<_EOF
#asdf plugin is empty now. Don't you need some plugins(python, etc...)?
#$ asdf plugin add python
#_EOF
#fi


[ ! -e "${HOME}/.fzf" ] && {
    git clone --depth 1 https://github.com/junegunn/fzf.git ~/.fzf
    ~/.fzf/install
}
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh
export FZF_DEFAULT_OPTS='--height 40% --reverse --border'


#function ghq-fzf() {
#  local src=$(ghq list | fzf --preview "ls -lap -T8 $(ghq root)/{} | tail -n+4 | awk '{print \$9\"/\"\$6\"/\"\$7 \" \" \$10}'")
#  if [ -n "$src" ]; then
#    BUFFER="cd $(ghq root)/$src"
#    zle accept-line
#  fi
#  zle -R -c
#}
function ghq-fzf() {
  local selected_dir=$(ghq list | fzf --query="$LBUFFER")

  if [ -n "$selected_dir" ]; then
    BUFFER="cd $(ghq root)/${selected_dir}"
    zle accept-line
  fi

  zle reset-prompt
}
function ghq-fzf-wsl() {
  local selected_dir=$(ghq.exe list | fzf --query="$LBUFFER")

  if [ -n "$selected_dir" ]; then
    BUFFER="cd $(wslpath "$(ghq.exe root)/${selected_dir}")"
    zle accept-line
  fi

  zle reset-prompt
}
if [ ! -z "${WSLENV}" ]; then
  zle -N ghq-fzf-wsl
  bindkey '^]' ghq-fzf-wsl
else
  zle -N ghq-fzf
  bindkey '^]' ghq-fzf
fi

function ssh-fzf () {
    local selected_host=$(grep -h "Host " ~/.ssh/config.d/hosts* | grep -v '\*' | cut -b 6- | sed 's/^\(.*\) \+\(.*\)/\1\n\2/g' | sort | uniq | fzf --query "$LBUFFER")

  if [ -n "$selected_host" ]; then
    BUFFER="ssh ${selected_host}"
    zle accept-line
  fi
  zle reset-prompt
}
zle -N ssh-fzf
bindkey '^\' ssh-fzf


# tfenv
export PATH="$HOME/.tfenv/bin:$PATH"


# Added by serverless binary installer
export PATH="$HOME/.serverless/bin:$PATH"


if [ -e "${HOME}/.nix-profile/etc/profile.d/nix.sh" ]; then . "${HOME}/.nix-profile/etc/profile.d/nix.sh"; fi # added by Nix installer

# Home Manager の home.sessionVariables（IME 関連の環境変数など）。
# __HM_SESS_VARS_SOURCED を見て二重読み込みを避ける実装になっている。
if [ -e "${HOME}/.nix-profile/etc/profile.d/hm-session-vars.sh" ]; then
  . "${HOME}/.nix-profile/etc/profile.d/hm-session-vars.sh"
fi

alias hms='home-manager switch --flake "${DOTFILESPATH}/nix#default" --impure'

# node(nvm)はnixで管理するかdevboxを試すようにするか
export SAM_CLI_TELEMETRY=0


if which aws_completer &>/dev/null; then
    autoload -Uz bashcompinit && bashcompinit
    complete -C "$(which aws_completer)" aws
fi

[ -f "$HOME/.tenv.completion.zsh" ] && source "$HOME/.tenv.completion.zsh"

# ローカル固有設定（gitignore対象）
[ -f ~/.zshrc.local ] && source ~/.zshrc.local

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# gem
export PATH="$PATH:$(gem environment user_gemhome)/bin"



#PATH重複排除 末尾で実行
typeset -U path
