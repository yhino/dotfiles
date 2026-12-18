# vim:ft=zsh

bindkey -e

ghq-fzf() {
    local dir=$(ghq list |fzf-tmux -p 80% +m)
    if [[ -n "$dir" ]]; then
        BUFFER="cd $(ghq root)/${dir}"
        zle accept-line
    fi
    zle -R -c
}
zle -N ghq-fzf
bindkey '^]' ghq-fzf

git-br-fzf() {
    local ref=$(git for-each-ref --omit-empty \
        --format='%(if)%(symref)%(worktreepath)%(then)%(else)%(refname)%(end)' \
        refs/heads refs/remotes 2>/dev/null |
        fzf-tmux -p 90% +m --prompt="Branch> " --delimiter=/ --with-nth=3.. \
            --preview="git lg --color=always {} --")
    if [[ -n "${ref}" ]]; then
        if [[ ${ref} == refs/remotes/* ]]; then
            BUFFER="git switch --track -- ${(q)ref}"
        else
            BUFFER="git switch -- ${(q)ref$refs/heads/}"
        fi
        zle accept-line
    fi
    zle -R -c
}
zle -N git-br-fzf
bindkey '^G^B' git-br-fzf

git-wt-fzf() {
    local worktree=$(git-wt 2>/dev/null | fzf-tmux -p 90% +m --header-lines=1 --prompt="Worktree> " | awk '{if ($1 == "*") print $2; else print $1}')
    if [[ -n "${worktree}" ]]; then
        BUFFER="cd ${worktree}"
        zle accept-line
    fi
    zle -R -c
}
zle -N git-wt-fzf
bindkey '^G^W' git-wt-fzf

select-history() {
    BUFFER=$(history -n -r 1 |awk '!a[$0]++' |fzf-tmux -p 90% --no-sort +m --query "$LBUFFER" --prompt="History> ")
    CURSOR=$#BUFFER
}
zle -N select-history
bindkey '^r' select-history

bindkey "^P" history-beginning-search-backward
bindkey "^N" history-beginning-search-forward

fixssh() {
    if is_tmux_running; then
        for key in SSH_AUTH_SOCK; do
            if ((tmux show-environment |grep "^${key}" > /dev/null)); then
                value=`tmux show-environment |grep "^${key}" |sed -e "s/^[A-Z_]*=//"`
                export ${key}="${value}"
            fi
        done

        tmux display-message "(fixssh) ssh-env fixed!!"
    fi
}

zle -N fixssh
bindkey "^[s" fixssh
