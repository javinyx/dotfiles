if not status is-interactive; or test "$TERM_PROGRAM" != ghostty; or not test -d ~/Developer/Personal
    return
end

set -g __personal_colors (
    string match -r '^(?:palette|background|foreground|cursor-color) = .*' <$GHOSTTY_RESOURCES_DIR/themes/Dracula |
        string replace 'palette = ' '' |
        string replace ' = ' = |
        string replace cursor-color cursor
)

function __folder_colors --on-event fish_prompt
    if string match -q "$HOME/Developer/Personal/*" (pwd -P)/
        printf '\e]21;%s\e\\' (string join ';' $__personal_colors)
    else
        # A name without a value goes back to the colour in Ghostty's config.
        printf '\e]21;%s\e\\' (string replace -r '=.*' '' $__personal_colors | string join ';')
    end
end
