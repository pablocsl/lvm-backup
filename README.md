# LVM Backup System

Bash utility for automating consistent backups on Linux systems using LVM snapshots and rsync.

The project focuses on solving one of the most common problems in Linux system administration: generating reliable backups while files are actively changing.

Instead of copying data directly from a live filesystem, the script creates a temporary LVM snapshot and performs the backup from that frozen state, avoiding inconsistent copies.

---

## Features

- Automated LVM snapshot creation
- Consistent backups using rsync
- Automatic snapshot mounting
- Snapshot cleanup after backup
- Execution logging
- Timestamped backup directories
- Basic error handling
- Interactive configuration

---

## How It Works

The workflow is based on the following process:

```text
Logical Volume
      ↓
Create Snapshot
      ↓
Mount Snapshot
      ↓
Backup with rsync
      ↓
Cleanup Snapshot
```

The script creates a temporary snapshot from an existing Logical Volume, mounts it into the filesystem, copies its contents using rsync, and finally removes the snapshot automatically.

This approach avoids copying files directly from a live filesystem while data is changing.

---

## Why Use LVM Snapshots?

Traditional backups can become inconsistent if files are modified during the copy process.

This is especially important in:

- Databases
- Web servers
- Virtual machines
- Logging systems
- File servers
- Production environments

LVM snapshots allow backups to operate against a stable filesystem state without stopping running services.

---

## Snapshot vs Backup

Important distinction:

### Snapshot
- Temporary state capture
- Depends on the original Logical Volume
- Can become invalid if it runs out of space
- Used for consistency

### Backup
- Persistent copy of data
- Independent from the original system
- Used for disaster recovery

A snapshot is NOT a backup by itself.

---

## Requirements

- Linux system with LVM support
- `lvm2`
- `rsync`
- Root privileges

Install dependencies on Debian-based systems:

```bash
sudo apt install lvm2 rsync -y
```

---

## Usage

Make the script executable:

```bash
chmod +x lvm_backup.sh
```

Run the script as root:

```bash
sudo ./lvm_backup.sh
```

---

## Script Configuration

The script requests:

| Parameter | Description |
|---|---|
| VG | Volume Group name |
| LV | Logical Volume name |
| Snapshot mount path | Temporary mount directory |
| Backup directory | Destination path |
| Snapshot size | Snapshot storage size |

---

## Example

```bash
Volume Group: test_vg
Logical Volume: test_lv
Snapshot mount: /mnt/snapshot
Backup directory: /backups
Snapshot size: 1G
```

---

## Backup Structure

Backups are automatically versioned using timestamps:

```text
/backups/
├── 2026-05-11_20-10-01
├── 2026-05-11_22-44-33
└── 2026-05-12_01-00-00
```

This prevents overwriting previous backups.

---

## Logging

Execution logs are stored in:

```text
/var/log/
```

Example:

```text
/var/log/lvm_backup_2026-05-11_22-44-33.log
```

---

## Main Technologies

- Bash
- LVM (Logical Volume Manager)
- rsync
- Linux filesystem management

---

## Possible Improvements

Potential future upgrades:

- Backup retention policies
- Compression with tar.gz
- systemd timer integration
- Telegram/Discord notifications
- Incremental backups
- Automatic VG/LV detection
- Health checks

---

## License

Licensed under the MIT License.

---

## Author

Developed by pablocsl.
