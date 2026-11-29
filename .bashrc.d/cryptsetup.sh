cryptopen() {
#   cryptopen  VAULT_FILE MOUNTPOINT
    local name
    name=$(basename "$1"); name=${name%.*}
    mkdir -p "$2" &&
    sudo cryptsetup open "$1" "$name" &&
    sudo mount "/dev/mapper/$name" "$2" &&
    sudo chown "$USER:" "$2"
}

cryptclose() {
#   cryptclose MOUNTPOINT | VAULT_FILE
    local name
    if [[ -f $1 ]]; then
        name=$(basename "$1"); name=${name%.*}
    else
        name=$(basename "$(findmnt -no SOURCE --mountpoint "$(realpath "$1")")")
    fi
    sudo umount "/dev/mapper/$name" &&
    sudo cryptsetup close "$name"
}
