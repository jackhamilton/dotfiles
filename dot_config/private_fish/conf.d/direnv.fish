if status is-interactive
    if type -q direnv-instant
        function direnv-instant
            set -lx XDG_CACHE_HOME "$HOME/.cache/direnv-instant/fish"
            command direnv-instant $argv
        end

        direnv-instant hook fish | source
    else if type -q direnv
        direnv hook fish | source
    end
end
