function fish_prompt
    set -l arrow_color green
    test $status -eq 0; or set arrow_color red

    set -l folder (string replace -r "^$HOME/Developer/" '' $PWD)
    test $folder != $PWD; or set folder (prompt_pwd)

    set_color --bold blue
    printf '%s' $folder
    set_color normal
    set_color magenta
    fish_git_prompt ' \ue0a0 %s'
    set_color --bold $arrow_color
    printf ' ❯ '
    set_color normal
end
