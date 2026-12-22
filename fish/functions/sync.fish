function sync --description 'Get the latest dotfiles and apply them'
    git -C ~/.config/mise pull
    and mise bootstrap
end
