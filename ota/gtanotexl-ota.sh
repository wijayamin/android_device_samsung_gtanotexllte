#!/system/bin/sh
#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#
# Dynamic-LBA OTA helper for SM-P585 / SM-P585Y (gtanotexllte) and SM-T585/T580.
# Unlike gtaxl-ota.sh (which hardcodes SM-T580 USERDATA_FIRST=8300544), this
# verifies dynamically that super, vbmeta, metadata, misc exist and USERDATA
# starts immediately after misc — supporting every regional SM-P585Y PIT.

LOG=/tmp/gtaxl-ota.log
BK_MNT=/tmp/gtaxl-bk
BK_DEV=/dev/block/by-name/USERDATA
MISC_DEV=/dev/block/by-name/misc
SCRATCH=/tmp/gtaxl-ota-scratch
OTA_DEV=/dev/block/by-name/OTA

log() { echo "gtanotexl-ota: $*" | tee -a "$LOG"; }
die() { log "ERROR: $*"; exit 1; }

backup_store() {
	mkdir -p $BK_MNT /tmp/backupdir
	if ! mount -t ext4 $BK_DEV $BK_MNT 2>>"$LOG"; then
		[ "$(head -c 4096 $BK_DEV | tr -d '\000' | head -c 1 | wc -c)" = 0 ] || return 1
		touch $SCRATCH
		mke2fs -F -q -t ext4 $BK_DEV >>"$LOG" 2>&1 || return 1
		mount -t ext4 $BK_DEV $BK_MNT 2>>"$LOG" || return 1
	fi
	mkdir -p $BK_MNT/gtaxl-addon-backup && mount -o bind $BK_MNT/gtaxl-addon-backup /tmp/backupdir
}

ota_sector_restore() {
	[ "$(head -c 8 $OTA_DEV 2>/dev/null)" = GXSEED01 ] || return 0
	dd if=/dev/zero of=$OTA_DEV bs=512 count=1 2>>"$LOG" && log "OTA: old entropy seed erased"
}

backup_store_release() {
	grep -q " $BK_MNT " /proc/mounts || return 0
	umount /tmp/backupdir 2>/dev/null
	rm -rf $BK_MNT/gtaxl-addon-backup
	umount $BK_MNT
	[ -e $SCRATCH ] && dd if=/dev/zero of=$BK_DEV bs=1048576 count=1 2>>"$LOG"
	rm -f $SCRATCH
	sync
}

case $1 in
check)
	part=$(readlink -f $BK_DEV)
	misc=$(readlink -f $MISC_DEV)
	[ -e /dev/block/by-name/super ] && [ -e /dev/block/by-name/vbmeta ] 		&& [ -e /dev/block/by-name/metadata ] && [ -n "$part" ] && [ -n "$misc" ] 		|| die "partition table not migrated (missing super/vbmeta/metadata/misc), nothing written"
	ud_start=$(cat /sys/class/block/${part##*/}/start 2>/dev/null)
	misc_start=$(cat /sys/class/block/${misc##*/}/start 2>/dev/null)
	misc_size=$(cat /sys/class/block/${misc##*/}/size 2>/dev/null)
	[ -n "$ud_start" ] && [ -n "$misc_start" ] && [ -n "$misc_size" ] 		&& [ "$ud_start" = "$((misc_start + misc_size))" ] 		|| die "partition table layout mismatch (USERDATA=$ud_start, misc=$misc_start+$misc_size), nothing written"
	log "partition table: migrated (USERDATA_FIRST=$ud_start)"
	;;
prepare)
	for m in /data /sdcard /cache /metadata; do
		umount "$m" 2>/dev/null
	done
	backup_store || die "no room on USERDATA for the addon backup, nothing written"
	;;
finish)
	backup_store_release
	ota_sector_restore
	;;
*)
	die "usage: $0 check|prepare|finish"
	;;
esac
exit 0
