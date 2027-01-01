#!/system/bin/sh
# 卸载时把 NoMount 的 44 条温控规则摘掉，/odm/etc 自动回官方原档
NM=/data/adb/modules/nomount/bin/nm
if [ -x "$NM" ]; then
  for v in $(ls /odm/etc/thermal-*.conf 2>/dev/null); do
    $NM rule del "$v" 2>/dev/null
  done
fi
rm -f /data/adb/modules/whale_thermal_unlock/current_profile 2>/dev/null
exit 0
