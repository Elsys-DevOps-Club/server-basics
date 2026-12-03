set -gx EDITOR nano
function fish_greeting
    string match --quiet --regex '^tux(?<number>\d\d)$' -- $USER
    or return
    set --local port 80$number
    set --local server (string split --fields 3 ' ' -- $SSH_CONNECTION)
    or set server (hostname)
    string match --quiet '*:*' -- $server
    and set server "[$server]"
    echo "Welcome, $USER."
    echo "Your port is $port."
    echo "Try:  cp /srv/pages/wall.html index.html && python3 -m http.server $port"
    echo "Then open http://$server:$port from a browser."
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
