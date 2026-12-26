set -g fish_greeting
fish_add_path -g ~/.local/bin /opt/homebrew/bin
set -gx EDITOR 'zed --wait'

if status is-interactive
    mise activate fish | source
    zoxide init fish | source
else
    mise activate fish --shims | source
end
