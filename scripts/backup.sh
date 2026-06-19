#!/bin/bash
# Hermes Backup Script — by Herman
# Usage: ./backup.sh [remote_name] [target_folder]
# Default: rclone remote "drive:", target "HermesBackups"

REMOTE="${1:-drive:}"
TARGET="${2:-HermesBackups}"
BACKUP_DIR="/tmp/hermes-backup-$(date +%Y%m%d)"
DATE=$(date +%Y%m%d_%H%M%S)

echo "=== Hermes Backup started at $(date) ==="

# Create temp dir
mkdir -p "$BACKUP_DIR/skills" "$BACKUP_DIR/memories" "$BACKUP_DIR/cron"

# Copy skills
echo "[1/4] Copying skills..."
cp -r ~/.hermes/skills/* "$BACKUP_DIR/skills/" 2>/dev/null || true

# Copy config
echo "[2/4] Copying config..."
cp ~/.hermes/config.yaml "$BACKUP_DIR/" 2>/dev/null || true

# Copy memories
echo "[3/4] Copying memories..."
cp -r ~/.hermes/memories/* "$BACKUP_DIR/memories/" 2>/dev/null || true

# Copy cron jobs
echo "[4/4] Copying cron jobs..."
cp -r ~/.hermes/cron/* "$BACKUP_DIR/cron/" 2>/dev/null || true

# Create tar.gz
TARBALL="/tmp/hermes-backup-${DATE}.tar.gz"
tar czf "$TARBALL" -C /tmp "hermes-backup-$(date +%Y%m%d)"

# Upload to GDrive
echo "Uploading to ${REMOTE}${TARGET}/..."
rclone copy "$TARBALL" "${REMOTE}${TARGET}/" --fast-list --progress

# Cleanup
rm -rf "$BACKUP_DIR" "$TARBALL"

echo "=== Backup complete! Uploaded to ${REMOTE}${TARGET}/hermes-backup-${DATE}.tar.gz ==="
