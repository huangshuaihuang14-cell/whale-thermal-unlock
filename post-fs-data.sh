#!/system/bin/sh
# whale_thermal_unlock · 开机校准
# 只做一件事：确保模块 odm/etc 里的 conf == current_profile 对应那套。
# 挂载由 NoMount 的 44 条规则负责（nm rule），这里不再 mount，避免两套打架。
M=/data/adb/modules/whale_thermal_unlock
CUR=$(cat "$M/current_profile" 2>/dev/null)
case "$CUR" in official|balanced|performance|extreme) ;; *) CUR=performance; echo "$CUR" > "$M/current_profile" ;; esac
SRC="$M/profiles/$CUR/enc"
[ -d "$SRC" ] || exit 0

A=$(md5sum "$M/odm/etc/thermal-normal.conf" 2>/dev/null | cut -d' ' -f1)
B=$(md5sum "$SRC/thermal-normal.conf" 2>/dev/null | cut -d' ' -f1)
if [ -n "$B" ] && [ "$A" != "$B" ]; then
  cp -f "$SRC"/*.conf "$M/odm/etc/"
  restorecon -R "$M/odm/etc" 2>/dev/null
  sync
fi
exit 0
