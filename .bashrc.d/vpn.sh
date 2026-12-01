# vpn up [traffic [CC]|torrent [CC]|streaming SERVICE [CC]] | vpn down | vpn update
# vpn autostart on [up args] | vpn autostart off
# no up args: reuse last config (resolved country/server)

_VPN_SRC=$(realpath "${BASH_SOURCE[0]}")
_VPN_UNIT=/etc/systemd/system/vpn-autostart.service
_VPN_CACHE=${XDG_CACHE_HOME:-$HOME/.cache}/vpn

_vpn_update() {
    # traffic.txt/torrent.txt: country codes
    # streaming.tsv: service \t country code \t cyberghost service name
    mkdir -p "$_VPN_CACHE"
    local t
    for t in traffic torrent; do
        cyberghostvpn --"$t" --country-code |
            awk -F'|' 'NR>3 && NF>3 {gsub(/ /, "", $4); print $4}' > "$_VPN_CACHE/$t.txt"
    done
    # service = name without its country code, spaces -> _
    cyberghostvpn --streaming --country-code | awk -F'|' 'NR>3 && NF>3 {
        n = $3; cc = $4; gsub(/ /, "", cc); gsub(/^ +| +$/, "", n)
        m = split(n, p, " "); s = ""
        for (i = 1; i <= m; i++)
            if (p[i] != cc && !(cc == "GB" && p[i] == "UK" && i > 1)) s = s (s ? "_" : "") p[i]
        gsub(/[^A-Za-z0-9_+]/, "", s)
        print s "\t" cc "\t" n
    }' > "$_VPN_CACHE/streaming.tsv"
}

vpn() {
    # already root (systemd): skip sudo, it would reset HOME/SUDO_USER
    local sudo=sudo; ((EUID)) || sudo=
    [[ -f $_VPN_CACHE/streaming.tsv ]] || _vpn_update
    case "$1" in
    up)
        local arg=${2:-traffic} args
        if [[ -z $2 && -s $_VPN_CACHE/last ]]; then
            mapfile -t args < "$_VPN_CACHE/last"
            echo "vpn: reusing ${args[*]}"
        else
            case "$arg" in
            traffic|torrent)
                local cc=${3^^}
                [[ -z $cc ]] && cc=$(shuf -n1 "$_VPN_CACHE/$arg.txt")
                grep -qx "$cc" "$_VPN_CACHE/$arg.txt" || { echo "vpn: unknown $arg country: $3" >&2; return 1; }
                args=(--"$arg" --country-code "$cc") ;;
            streaming)
                local name cc
                IFS=$'\t' read -r cc name < <(awk -F'\t' -v s="$3" -v c="${4^^}" \
                    '$1 == s && (c == "" || $2 == c) {print $2 "\t" $3}' "$_VPN_CACHE/streaming.tsv" | shuf -n1)
                [[ -z $name ]] && { echo "vpn: unknown service/country: $3 $4" >&2; return 1; }
                args=(--streaming "$name" --country-code "$cc") ;;
            *)
                echo "vpn: up expects traffic|torrent|streaming" >&2; return 1 ;;
            esac
            printf '%s\n' "${args[@]}" > "$_VPN_CACHE/last"
        fi
        $sudo cyberghostvpn --stop
        $sudo cyberghostvpn "${args[@]}" --wireguard --connect
        ;;
    down)
        sudo cyberghostvpn --stop
        ;;
    update)
        _vpn_update
        ;;
    autostart)
        case "$2" in
        on)
            sudo tee "$_VPN_UNIT" > /dev/null <<EOF
[Unit]
Description=CyberGhost VPN autostart
Wants=network-online.target
After=network-online.target

[Service]
Type=oneshot
RemainAfterExit=yes
Restart=on-failure
RestartSec=15
Environment=HOME=$HOME SUDO_USER=$USER XDG_CACHE_HOME=$(dirname "$_VPN_CACHE")
ExecStart=/bin/bash -c 'source $_VPN_SRC; vpn up ${*:3}'
ExecStop=$(command -v cyberghostvpn) --stop

[Install]
WantedBy=multi-user.target
EOF
            sudo systemctl daemon-reload && sudo systemctl enable vpn-autostart.service
            ;;
        off)
            sudo systemctl disable vpn-autostart.service
            sudo rm -f "$_VPN_UNIT"
            sudo systemctl daemon-reload
            ;;
        esac
        ;;
    *)
        echo "usage: vpn up [traffic [CC]|torrent [CC]|streaming SERVICE [CC]] | down | update | autostart on [up args] | autostart off" >&2
        return 1
        ;;
    esac
}

_vpn_complete() {
    local w=("${COMP_WORDS[@]}") i=$COMP_CWORD words
    [[ -f $_VPN_CACHE/streaming.tsv ]] || _vpn_update
    # "vpn autostart on ARGS" completes like "vpn up ARGS"
    if [[ ${w[1]} == autostart && $i -gt 2 ]]; then
        [[ ${w[2]} == on ]] || return
        w=(vpn up "${w[@]:3}"); ((i--))
    fi
    case "$i:${w[1]}:${w[2]}" in
    1:*)             words="up down update autostart" ;;
    2:up:*)          words="traffic torrent streaming" ;;
    3:up:traffic|3:up:torrent) words=$(< "$_VPN_CACHE/${w[2]}.txt") ;;
    2:autostart:*)   words="on off" ;;
    3:up:streaming)  words=$(cut -f1 "$_VPN_CACHE/streaming.tsv" | sort -u) ;;
    4:up:streaming)  words=$(awk -F'\t' -v s="${w[3]}" '$1 == s {print $2}' "$_VPN_CACHE/streaming.tsv") ;;
    esac
    COMPREPLY=($(compgen -W "$words" -- "${w[i]}"))
}
complete -F _vpn_complete vpn
