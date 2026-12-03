set -gx EDITOR nano
function fish_greeting
    string match --quiet --regex '^tux(?<number>\d\d)$' -- $USER
    or return
    set --local port 80$number
    set --local server (string split --fields 3 ' ' -- $SSH_CONNECTION)
    or set server (hostname)
    string match --quiet '*:*' -- $server
    and set server "[$server]"
    echo "Hi $USER! Your port is $port."
    echo "  cp /srv/pages/wall.html index.html"
    echo "  python3 -m http.server $port"
    echo "  browser: http://$server:$port"
end

function fish_prompt
    set_color --bold green
    echo -n $USER@(prompt_hostname)
    set_color normal
    echo -n :
    set_color --bold blue
    echo -n (prompt_pwd --dir-length 0)
    set_color normal
    echo -n '$ '
end

# macOS Terminal sometimes sends LC_CTYPE=UTF-8, which isn't a valid locale
if test "$LC_CTYPE" = UTF-8
    set -e LC_CTYPE
end

if status is-interactive; and not contains club (id --groups --name | string split " ")
    abbr -a ls 'eza --group-directories-first'
    abbr -a ll 'eza -l --git --group-directories-first'
    abbr -a tree 'eza --tree'
    abbr -a cat batcat
end
