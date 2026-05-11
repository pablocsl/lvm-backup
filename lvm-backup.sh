#!/bin/bash

# ==================================================
# LVM BACKUP SYSTEM
# by pablocsl
# ==================================================

clear

cat << "EOF"

██████╗  █████╗  ██████╗██╗  ██╗██╗   ██╗██████╗ 
██╔══██╗██╔══██╗██╔════╝██║ ██╔╝██║   ██║██╔══██╗
██████╔╝███████║██║     █████╔╝ ██║   ██║██████╔╝
██╔══██╗██╔══██║██║     ██╔═██╗ ██║   ██║██╔═══╝ 
██████╔╝██║  ██║╚██████╗██║  ██╗╚██████╔╝██║     
╚═════╝ ╚═╝  ╚═╝ ╚═════╝╚═╝  ╚═╝ ╚═════╝ ╚═╝     
           LVMs Backups (w/snapshots)
                  By pablocsl
=================================================
EOF

echo "~Backup Settings:"

read -p "Volume Group (ej: test_vg): " VG
if [ -z "$VG" ]; then
    echo "ERROR: Debe introducir el nombre de su VG."
    exit 1
fi

read -p "Logical Volume (ej: test_lv): " LV
if [ -z "$VG" ]; then
    echo "ERROR: Debe introducir el nombre de su LV."
    exit 1
fi

read -p "Punto montaje snapshot [/mnt/snapshot]: " SNAP_MOUNT
SNAP_MOUNT=${SNAP_MOUNT:-/mnt/snapshot}
if [ ! -d $SNAP_MOUNT ]; then
    sudo mkdir -p $SNAP_MOUNT
fi

read -p "Directorio backup [/backups]: " BACKUP_DIR
BACKUP_DIR=${BACKUP_DIR:-/backups}
if [ ! -d $BACKUP_DIR ]; then
    sudo mkdir -p $BACKUP_DIR
fi

read -p "Tamaño snapshot [1G]: " SNAP_SIZE
SNAP_SIZE=${SNAP_SIZE:-1G}

SNAP_NAME="${LV}_snap"
LV_PATH="/dev/$VG/$LV"
SNAP_PATH="/dev/$VG/$SNAP_NAME"
BACKUP_PATH="$BACKUP_DIR/$(date +%F_%H-%M-%S)"
LOG_FILE="/var/log/lvm_backup_$(date +%F_%H-%M-%S).log"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

check_root() {
    if [ "$EUID" -ne 0 ]; then
        echo "ERROR: permiso denegado."
        exit 1
    fi
}

create_snapshot() {
    log "Creando snapshot: $SNAP_NAME"

    lvcreate -L "$SNAP_SIZE" -s -n "$SNAP_NAME" "$LV_PATH"

    if [ $? -ne 0 ]; then
        log "ERROR: fallo al crear snapshot"
        exit 1
    fi
}

mount_snapshot() {
    log "Montando snapshot..."

    mkdir -p "$SNAP_MOUNT"

    mount "$SNAP_PATH" "$SNAP_MOUNT"

    if [ $? -ne 0 ]; then
        log "ERROR: fallo al montar snapshot"
        lvremove -y "$SNAP_PATH"
        exit 1
    fi
}

run_backup() {
    log "Ejecutando backup con rsync..."

    rsync -aAXv --delete "$SNAP_MOUNT/" "$BACKUP_PATH/"

    if [ $? -ne 0 ]; then
        log "ERROR: fallo en rsync"

        umount "$SNAP_MOUNT"
        lvremove -y "$SNAP_PATH"

        exit 1
    fi
}

cleanup() {
    log "Desmontando snapshot..."

    umount "$SNAP_MOUNT"

    log "Eliminando snapshot..."

    lvremove -y "$SNAP_PATH"

    log "BACKUP COMPLETADO CORRECTAMENTE"
}

main() {

    check_root

    log "=============================="
    log "INICIO BACKUP LVM SYSTEM"
    log "VG=$VG | LV=$LV"
    log "=============================="

    create_snapshot
    mount_snapshot
    run_backup
    cleanup

    echo ""
    echo "======================================"
    echo "BACKUP FINALIZADO CORRECTAMENTE"
    echo "LOG: $LOG_FILE"
    echo "======================================"
}

main
