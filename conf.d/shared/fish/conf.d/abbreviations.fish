if not status is-interactive
    return
end

abbr --add g git
abbr --add gs 'git status --short --branch'
abbr --add ga 'git add'
abbr --add gc 'git commit'
abbr --add gca 'git commit --amend'
abbr --add gp 'git push'
abbr --add gpf 'git push --force-with-lease'
abbr --add gcapf 'git commit --amend --no-edit && git push --force-with-lease'
abbr --add gl 'git pull'
abbr --add gd 'git diff'
abbr --add c zed
