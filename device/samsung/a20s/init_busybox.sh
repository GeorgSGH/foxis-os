#!/bin/busybox sh
#
# device/samsung/a20s/init_busybox.sh
# FOXIS OS - BusyBox Initramfs Pre-Boot Layer
# Mounts filesystems, performs system checks, hands off to kernel init
# Licensed under GPLv3
#

# =====================================================================
# EARLY INIT: Setup critical filesystems
# =====================================================================

echo "[FOXIS] Initializing BusyBox pre-boot environment..."

# Mount essential sysfs/procfs
mount -t sysfs sysfs /sys
mount -t proc proc /proc
mount -t devtmpfs devtmpfs /dev
mount -t tmpfs tmpfs /tmp

# Enable shell builtins
set +m

# =====================================================================
# BANNER
# =====================================================================

cat << 'EOF'

╔════════════════════════════════════════════════════════════════╗
║                                                                ║
║                   FOXIS OS - INITRAMFS LAYER                  ║
║                   Pre-Boot System Initialization               ║
║                   Licensed under GPLv3                         ║
║                                                                ║
║  Device: Samsung Galaxy A20s (SM-A207F)                       ║
║  Platform: Qualcomm Snapdragon 450 (msm8953)                  ║
║  Kernel: Linux 4.9 (msm-4.9_foxis_defconfig)                  ║
║                                                                ║
╚════════════════════════════════════════════════════════════════╝

EOF

# =====================================================================
# FUNCTION: Print with timestamp
# =====================================================================

log() {
	echo "[$(date '+%H:%M:%S')] [FOXIS] $1"
}

# =====================================================================
# FUNCTION: Detect block devices
# =====================================================================

detect_devices() {
	log "Detecting block devices..."

	# Wait for device nodes to appear
	sleep 1

	# List available block devices
	if [ -d /sys/block ]; then
		for dev in /sys/block/mmcblk* /sys/block/sda*; do
			if [ -e "$dev" ]; then
				devname=$(basename "$dev")
				log "Found: /dev/$devname"
			fi
		done
	fi

	log "Block device detection complete."
}

# =====================================================================
# FUNCTION: Mount /system partition (EXT4)
# =====================================================================

mount_system() {
	log "Attempting to mount /system partition..."

	# Try common partition names
	SYSTEM_DEV=""
	SYSTEM_MOUNT="/mnt/system"

	# Check for mmcblk0p24 (common on A20s)
	if [ -b /dev/block/mmcblk0p24 ]; then
		SYSTEM_DEV="/dev/block/mmcblk0p24"
	elif [ -b /dev/mmcblk0p24 ]; then
		SYSTEM_DEV="/dev/mmcblk0p24"
	elif [ -b /dev/block/mmcblk0 ]; then
		SYSTEM_DEV="/dev/block/mmcblk0"
	fi

	if [ -n "$SYSTEM_DEV" ] && [ -b "$SYSTEM_DEV" ]; then
		mkdir -p $SYSTEM_MOUNT

		if mount -t ext4 -o ro $SYSTEM_DEV $SYSTEM_MOUNT; then
			log "Successfully mounted /system from $SYSTEM_DEV"
			return 0
		else
			log "WARNING: Failed to mount /system from $SYSTEM_DEV"
			return 1
		fi
	else
		log "WARNING: Could not find /system partition"
		return 1
	fi
}

# =====================================================================
# FUNCTION: Mount /data partition (EXT4 or F2FS)
# =====================================================================

mount_data() {
	log "Attempting to mount /data partition..."

	DATA_DEV=""
	DATA_MOUNT="/mnt/data"

	# Try mmcblk0p25 (common on A20s)
	if [ -b /dev/block/mmcblk0p25 ]; then
		DATA_DEV="/dev/block/mmcblk0p25"
	elif [ -b /dev/mmcblk0p25 ]; then
		DATA_DEV="/dev/mmcblk0p25"
	fi

	if [ -n "$DATA_DEV" ] && [ -b "$DATA_DEV" ]; then
		mkdir -p $DATA_MOUNT

		# Try EXT4 first
		if mount -t ext4 $DATA_DEV $DATA_MOUNT 2>/dev/null; then
			log "Successfully mounted /data (EXT4)"
			return 0
		# Try F2FS
		elif mount -t f2fs $DATA_DEV $DATA_MOUNT 2>/dev/null; then
			log "Successfully mounted /data (F2FS)"
			return 0
		else
			log "WARNING: Failed to mount /data from $DATA_DEV"
			return 1
		fi
	else
		log "WARNING: Could not find /data partition"
		return 1
	fi
}

# =====================================================================
# FUNCTION: Perform basic system integrity checks
# =====================================================================

system_integrity_check() {
	log "Performing system integrity checks..."

	SYSTEM_OK=1

	# Check /system/bin/app_process64 exists
	if [ ! -f /mnt/system/bin/app_process64 ]; then
		log "WARNING: /system/bin/app_process64 not found"
		SYSTEM_OK=0
	fi

	# Check /system/lib64/libart.so exists
	if [ ! -f /mnt/system/lib64/libart.so ]; then
		log "WARNING: /system/lib64/libart.so not found"
		SYSTEM_OK=0
	fi

	# Check /data is writable
	if [ -w /mnt/data ]; then
		log "✓ /data is writable"
	else
		log "WARNING: /data is not writable"
		SYSTEM_OK=0
	fi

	if [ $SYSTEM_OK -eq 1 ]; then
		log "✓ System integrity check PASSED"
		return 0
	else
		log "⚠ System integrity check FAILED - attempting recovery"
		return 1
	fi
}

# =====================================================================
# FUNCTION: CPU temperature check (optional monitoring)
# =====================================================================

check_cpu_temp() {
	log "Checking CPU temperature..."

	TEMP_PATH=""
	TEMP_VALUE=0

	# Try common thermal zone paths
	if [ -f /sys/class/thermal/thermal_zone0/temp ]; then
		TEMP_PATH="/sys/class/thermal/thermal_zone0/temp"
	elif [ -f /sys/devices/virtual/thermal/thermal_zone0/temp ]; then
		TEMP_PATH="/sys/devices/virtual/thermal/thermal_zone0/temp"
	fi

	if [ -n "$TEMP_PATH" ] && [ -f "$TEMP_PATH" ]; then
		TEMP_VALUE=$(cat $TEMP_PATH)
		# Convert to Celsius (usually in millidegrees)
		TEMP_C=$((TEMP_VALUE / 1000))
		log "CPU Temperature: ${TEMP_C}°C (raw: $TEMP_VALUE)"

		if [ $TEMP_C -gt 80 ]; then
			log "WARNING: CPU temperature HIGH (${TEMP_C}°C)"
		fi
	else
		log "No thermal zone found"
	fi
}

# =====================================================================
# FUNCTION: Enable SELinux in permissive mode
# =====================================================================

setup_selinux() {
	log "Setting up SELinux in permissive mode..."

	if [ -f /sys/fs/selinux/enforce ]; then
		echo 0 > /sys/fs/selinux/enforce
		log "✓ SELinux enforcing disabled (permissive mode)"
	else
		log "Note: SELinux enforce path not found (might be compiled out)"
	fi
}

# =====================================================================
# FUNCTION: Setup device nodes
# =====================================================================

setup_devices() {
	log "Setting up device nodes..."

	# Create necessary device nodes
	mknod /dev/null c 1 3
	mknod /dev/zero c 1 5
	mknod /dev/full c 1 7
	mknod /dev/random c 1 8
	mknod /dev/urandom c 1 9
	mknod /dev/console c 5 1
	mknod /dev/tty c 5 0
	mknod /dev/ttyS0 c 4 64

	# Setup framebuffer for panic messages
	if [ -c /dev/fb0 ]; then
		log "✓ Framebuffer device found"
	fi

	# Setup input devices
	if [ -d /sys/class/input ]; then
		log "✓ Input devices available"
	fi
}

# =====================================================================
# FUNCTION: Load kernel modules (optional)
# =====================================================================

load_kernel_modules() {
	log "Loading kernel modules..."

	# This would load any compiled .ko modules
	# For FOXIS OS on A20s, most drivers are built-in
	# so this is mostly a placeholder

	if [ -d /lib/modules ]; then
		log "Note: Kernel module directory found"
		# depmod -a
	fi
}

# =====================================================================
# FUNCTION: Switch root to system partition
# =====================================================================

switch_root_to_system() {
	log "Preparing to switch root to /system..."

	# Ensure /system is mounted
	if ! mountpoint -q /mnt/system; then
		log "ERROR: /system partition not mounted!"
		return 1
	fi

	# Create necessary directories if missing
	mkdir -p /mnt/system/dev
	mkdir -p /mnt/system/proc
	mkdir -p /mnt/system/sys
	mkdir -p /mnt/system/tmp

	log "Switching root to /system partition..."
	log "=========================================="
	log "Handing off to Android init..."
	log "=========================================="

	# Switch to new root
	exec switch_root /mnt/system /init
}

# =====================================================================
# MAIN EXECUTION
# =====================================================================

main() {
	log "=== FOXIS OS BusyBox Initramfs Starting ==="
	log ""

	# Setup basic infrastructure
	setup_devices
	load_kernel_modules
	setup_selinux

	log ""
	log "=== Mounting Filesystems ==="

	# Detect and mount partitions
	detect_devices
	mount_system || log "WARNING: Failed to mount /system"
	mount_data || log "WARNING: Failed to mount /data"

	log ""
	log "=== System Checks ==="

	# Perform checks
	check_cpu_temp
	system_integrity_check

	log ""
	log "=== Preparing for Kernel Init ==="

	# Switch to main system
	switch_root_to_system

	# If switch_root fails, drop to shell
	log "ERROR: switch_root failed, dropping to emergency shell"
	exec /bin/sh
}

# Run main function
main

exit 0
