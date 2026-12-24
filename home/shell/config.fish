fish_add_path $PNPM_HOME/bin \
    $HOME/.config/composer/vendor/bin \
    "/mnt/c/Users/Maicol/AppData/Local/Programs/Microsoft VS Code/bin" \
    /mnt/c/Windows \
    /mnt/c/Windows/System32

# Adding wsl-open as a browser for Bash for Windows
if string match -riq "microsoft" (uname -r)
    if test -z "$BROWSER"
        set -gx BROWSER wsl-open
    else
        set -gx BROWSER "$BROWSER:wsl-open"
    end
end

function fish_right_prompt
    rpoc_time
end

# Activate the environment of a site (sail, artisan, ...) when entering its directory
if type -q sitekit; and test -d ~/Projects
    sitekit shell:hook fish --path=$HOME/Projects | source
end

set sponge_purge_only_on_exit true

# If kubectl is installed
if type -q kubectl
    # This needs to be added before "function ... --wraps kubectl"
    kubectl completion fish | source

    # adds alias for "kubectl" to "kubecolor" with completions
    function kubectl --wraps kubectl
        command kubecolor $argv
    end

    # adds alias for "k" to "kubecolor" with completions
    function k --wraps kubectl
        command kubecolor $argv
    end

    # reuse "kubectl" completions on "kubecolor"
    function kubecolor --wraps kubectl
        command kubecolor $argv
    end
end

if type -q ctx
    ctx shell-hook fish | source
end
