export TMUX_PLUGIN_MANAGER_PATH="$HOME/.config/tmux/plugins"
if [[ -x "$HOME/.local/share/tmux-window-name-venv/bin/python3" ]]; then
    export PATH="$HOME/.local/share/tmux-window-name-venv/bin:$PATH"
fi
# The guard is exported by Home Manager, so child shells can inherit it without
# inheriting the corresponding variables. Always initialize this shell.
unset __HM_SESS_VARS_SOURCED
if [[ -r "/etc/profiles/per-user/$(id -un)/etc/profile.d/hm-session-vars.sh" ]]; then
    source "/etc/profiles/per-user/$(id -un)/etc/profile.d/hm-session-vars.sh"
elif [[ -r "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh" ]]; then
    source "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh"
fi
export _JAVA_AWT_WM_NONREPARENTING=1
export SDL_VIDEODRIVER='wayland,x11,windows'

export GTK_IM_MODULE=fcitx
export QT_IM_MODULE=fcitx
export SDL_IM_MODULE=fcitx
export XMODIFIERS=@im=fcitx

export PATH="$PATH:$HOME/.cargo/bin"
export PATH="$PATH:$HOME/.local/bin"
export PATH="$PATH:/usr/local/bin"

if [[ $(uname) == "Darwin" ]]; then
    # export PATH="$PATH:/Library/Developer/CommandLineTools/usr/bin/sourcekit-lsp"
    export PATH="$PATH:/opt/homebrew/bin"
    export ANDROID_HOME="/$HOME/Library/Android/sdk"
    export JAVA_HOME="/opt/homebrew/opt/openjdk/libexec/openjdk.jdk/Contents/Home"
    export PATH="$JAVA_HOME/bin:$HOME/.maestro/maestro/bin:$PATH"
else
    export PATH="$PATH:$HOME/Android/Sdk/platform-tools"
    export ANDROID_HOME="$HOME/Android/sdk"
fi
export RUSTC_WRAPPER=sccache
export HOMEBREW_AUTO_UPDATE_SECS=604800
