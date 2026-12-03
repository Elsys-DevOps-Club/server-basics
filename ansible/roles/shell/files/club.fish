set -gx EDITOR nano
set -g fish_greeting ""

# macOS Terminal sometimes sends LC_CTYPE=UTF-8, which isn't a valid locale
if test "$LC_CTYPE" = UTF-8
    set -e LC_CTYPE
end

if status is-interactive
    abbr -a ls 'eza --group-directories-first'
    abbr -a ll 'eza -l --git --group-directories-first'
    abbr -a tree 'eza --tree'
    abbr -a cat batcat
end
