#!/system/bin/sh
# whale_thermal_unlock · 开机自动注册 NoMount 规则（幂等，已存在则跳过）
# 依赖：nomount 元模块（/data/adb/modules/nomount/bin/nm）
MODDIR=${0%/*}
NM=/data/adb/modules/nomount/bin/nm
[ -x "$NM" ] || exit 0

# 等 nomount 内核模块就绪（最多 30s）
i=0
until "$NM" rule list >/dev/null 2>&1; do
  [ $i -ge 30 ] && exit 0
  sleep 1; i=$((i+1))
done

# 等 /odm/etc 温控文件出现（等 vendor 挂载完）
i=0
until [ -f /odm/etc/thermal-normal.conf ]; do
  [ $i -ge 30 ] && exit 0
  sleep 1; i=$((i+1))
done

# 逐条注册：/odm/etc/thermal-<name>.conf -> 模块内对应文件
ADDED=0
for v in /odm/etc/thermal-*.conf; do
  name=$(basename "$v")
  real="$MODDIR/odm/etc/$name"
  [ -f "$real" ] || continue
  if ! "$NM" rule list | grep -qF "thermal-$name.conf -> $real"; then
    "$NM" rule add "$v" "$real" 2>/dev/null && ADDED=$((ADDED+1))
  fi
done

# 首次安装时补齐模块 odm/etc（zip 里不带运行态 conf）
CUR=$(cat "$MODDIR/current_profile" 2>/dev/null)
case "$CUR" in official|balanced|performance|extreme) ;; *) CUR=performance; echo "$CUR" > "$MODDIR/current_profile" ;;
esac
[ -f "$MODDIR/odm/etc/thermal-normal.conf" ] || {
  SRC="$MODDIR/profiles/$CUR/enc"
  [ -d "$SRC" ] && cp -f "$SRC"/*.conf "$MODDIR/odm/etc/" && restorecon -R "$MODDIR/odm/etc" 2>/dev/null
}
exit 0
