#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#
"""OTA steps for gtanotexllte (SM-P585 / SM-P585Y): uses dynamic-LBA
ota/gtanotexl-ota.sh so regional PIT sizes are supported, and flashes
vbmeta.img at the end of the non-A/B install.
"""

import common

OTA_SH = "/tmp/install/bin/gtanotexl-ota.sh"


def FullOTA_InstallBegin(info):
  info.script.AppendExtra('package_extract_dir("install", "/tmp/install");')
  info.script.AppendExtra(
      'set_metadata_recursive("/tmp/install", "uid", 0, "gid", 0, '
      '"dmode", 0755, "fmode", 0755);')
  info.script.AppendExtra(
      'run_program("/system/bin/sh", "%s", "check") == 0 || '
      'abort("E3004: gtanotexllte: the partition table is not migrated, '
      'install the repartition package first");' % OTA_SH)
  info.script.AppendExtra(
      'run_program("/system/bin/sh", "%s", "prepare") == 0 || '
      'abort("E3004: gtanotexllte: no room for the addon backup, see '
      '/tmp/gtaxl-ota.log");' % OTA_SH)


def FullOTA_InstallEnd(info):
  data = info.input_zip.read("IMAGES/vbmeta.img")
  common.ZipWriteStr(info.output_zip, "vbmeta.img", data)
  info.script.AppendExtra(
      'package_extract_file("vbmeta.img", "/dev/block/by-name/vbmeta");')
  info.script.AppendExtra('run_program("/system/bin/sh", "%s", "finish");' % OTA_SH)
