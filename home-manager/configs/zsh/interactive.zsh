# Keep native completion and only install the history widget.
FZF_CTRL_T_COMMAND='' FZF_ALT_C_COMMAND='' source @fzf@/share/fzf/key-bindings.zsh

autoload -Uz add-zsh-hook
setopt prompt_percent
unsetopt prompt_subst

_graphite_prompt() {
  local branch
  branch=$(git symbolic-ref --quiet --short HEAD 2>/dev/null) || branch=''
  PROMPT='%F{8}%~%f'
  [[ -n $branch ]] && PROMPT+="  ${branch//\%/%%}"
  PROMPT+=$'\n''%(?.❯.%F{red}❯%f) '
}
add-zsh-hook precmd _graphite_prompt
