function ls-wrapper
    if type -q eza
        command eza --icons=always --color=always $argv
    else
        command ls $argv
    end
end
