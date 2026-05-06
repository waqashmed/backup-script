#!/bin/bash

set -e

SOURCE_DIR="$1"
BACKUP_DIR="./backups"
LOG_FILE="./backup.log"

TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")
BASENAME=$(basename "$SOURCE_DIR")
BACKUP_FILE="$BACKUP_DIR/${BASENAME}_${TIMESTAMP}.tar.gz"

# log function
log() {
    echo "[$(date +"%Y-%m-%d %H:%M:%S")] $1" | tee -a "$LOG_FILE"
}

# error function
error_exit() {
    log "❌ ERROR: $1"
    exit 1
}

# check input
if [ -z "$SOURCE_DIR" ]; then
    error_exit "No source directory provided"
fi

if [ ! -d "$SOURCE_DIR" ]; then
    error_exit "Source directory not found"
fi

# create backup folder
mkdir -p "$BACKUP_DIR"

log "Backup started for: $SOURCE_DIR"

# backup command (IMPORTANT FIX)
tar --exclude="./backups" -czf "$BACKUP_FILE" "$SOURCE_DIR" || error_exit "Backup failed"

# size
SIZE=$(du -h "$BACKUP_FILE" | cut -f1)

log "Backup created: $BACKUP_FILE"
log "Size: $SIZE"

# cleanup old backups
log "Cleaning up backups older than 7 days..."
find "$BACKUP_DIR" -type f -mtime +7 -delete

log "✅ Backup completed successfully"