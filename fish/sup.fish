# Load sup shell integration if installed (zero-latency update notice + background check)
set -l _sup_data "$HOME/.local/share"
if set -q XDG_DATA_HOME; and test -n "$XDG_DATA_HOME"
    set _sup_data "$XDG_DATA_HOME"
end
if test -r "$_sup_data/sup/sup.fish"
    source "$_sup_data/sup/sup.fish"
end
