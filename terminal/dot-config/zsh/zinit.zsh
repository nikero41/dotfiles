ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"

if [[ ! -d "$ZINIT_HOME/.git" ]]; then
	mkdir -p "${ZINIT_HOME:h}" || return 1
	git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME" || return 1
fi

source "${ZINIT_HOME}/zinit.zsh" || return 1

ZSH_GEN_COMPLETIONS_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/zsh/generated-completions"
if [[ -d "$ZSH_GEN_COMPLETIONS_DIR" ]]; then
	fpath=("$ZSH_GEN_COMPLETIONS_DIR" $fpath)
fi

zinit depth"1" nocd light-mode for \
	mroth/evalcache \
	has"starship" atinit"_evalcache starship init zsh" zdharma-continuum/null \
	jeffreytse/zsh-vi-mode

if (($+commands[fnm])); then
	eval "$(fnm env --use-on-cd --shell zsh)"
fi

zinit wait"0a" lucid depth"1" for \
	has"pnpm" atclone"./zplug.zsh; zinit creinstall -q ." atpull"%atclone" g-plane/pnpm-shell-completion \
	blockf nocd atclone"zinit creinstall -q ." atpull"%atclone" zsh-users/zsh-completions

zinit wait"0a" lucid as"completion" depth"1" for \
	if"[ -s \"$HOME/.bun/_bun\" ]" is-snippet "$HOME/.bun/_bun"

zinit wait"0b" lucid depth"1" nocd as"null" id-as"shell/compinit" \
	atload"zicompinit; zicdreplay" for zdharma-continuum/null

zinit wait"0b" lucid depth"1" nocd for \
	has"fzf" atinit"_evalcache fzf --zsh" Aloxaf/fzf-tab \
	has"zoxide" atload"_evalcache zoxide init zsh" zdharma-continuum/null \
	has"wt" atload"_evalcache wt config shell init zsh" zdharma-continuum/null \
	has"workmux" atload"_evalcache workmux completions zsh" zdharma-continuum/null

zinit wait"0c" lucid depth"1" nocd for \
	hlissner/zsh-autopair \
	zsh-users/zsh-history-substring-search \
	atload"_zsh_autosuggest_start" zsh-users/zsh-autosuggestions \
	atclone"fast-theme XDG:catppuccin-mocha" atpull"%atclone" zdharma-continuum/fast-syntax-highlighting

zinit wait"0c" lucid depth"1" nocd \
	if'[[ -z $TMUX ]] && [[ "$TERM_PROGRAM" != "vscode" && "$TERM_PROGRAM" != "rex" && "$TERM_PROGRAM" != "" ]]' \
	atload"start_tmux" \
	for zdharma-continuum/null
