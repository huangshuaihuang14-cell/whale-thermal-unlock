#!/system/bin/sh
# whale_thermal_unlock 档位切换
M=/data/adb/modules/whale_thermal_unlock
ID="$1"

case "$ID" in
  official|balanced|performance|extreme) ;;
  *) echo "ERROR: bad id [$ID]"; exit 1 ;;
esac

SRC="$M/profiles/$ID/enc"
[ -d "$SRC" ] || { echo "ERROR: missing $SRC"; exit 1; }
N=$(ls "$SRC"/*.conf 2>/dev/null | wc -l)
[ "$N" -ge 40 ] || { echo "ERROR: only $N conf in $ID"; exit 1; }

# 1) 覆盖模块内的 conf（nomount 的 44 条规则指向这里，覆盖即生效）
cp -f "$SRC"/*.conf "$M/odm/etc/" 2>/dev/null || { echo "ERROR: cp failed"; exit 1; }

# 2) 记下当前档位
echo "$ID" > "$M/current_profile"
chown root:root "$M/current_profile" 2>/dev/null
chmod 644 "$M/current_profile" 2>/dev/null
restorecon -R "$M/odm/etc" "$M/current_profile" 2>/dev/null

# 3) 校验：/odm 实际读到的和模块里的是否一致（验证 nomount 有没有在工作）
A=$(md5sum "$M/odm/etc/thermal-normal.conf" 2>/dev/null | cut -d' ' -f1)
B=$(md5sum /odm/etc/thermal-normal.conf 2>/dev/null | cut -d' ' -f1)
if [ -n "$A" ] && [ -n "$B" ] && [ "$A" != "$B" ]; then
  # nomount 没生效 —— 兜底 bind mount
  for f in "$M/odm/etc"/*.conf; do
    n=$(basename "$f")
    [ -f "/odm/etc/$n" ] && mount --bind "$f" "/odm/etc/$n" 2>/dev/null
  done
  echo "OK $ID (bind fallback)"
  sync
  exit 0
fi


# 4) 给老大留一份肉眼可见的档位标记（文件管理器里直接能看到）
NOTEF=/storage/emulated/0/Ayx/肥鱼/当前温控档位.txt
case "$ID" in
  official)    CN="1 官方默认" ;;
  balanced)    CN="2 均衡" ;;
  performance) CN="3 性能" ;;
  extreme)     CN="4 终极" ;;
esac
if [ -d /storage/emulated/0/Ayx/肥鱼 ]; then
  printf '当前温控档位：%s\n更新时间：%s\n生效方式：重启后由 mi_thermald 读取\n' "$CN" "$(date '+%Y-%m-%d %H:%M:%S')" > "$NOTEF" 2>/dev/null
  chmod 644 "$NOTEF" 2>/dev/null
fi

# 5) 顺手把 module.prop 的 description 改成当前档位（KSU 模块页一眼看到）
if [ -f "$M/module.prop" ]; then
  sed -i "s|^description=.*|description=当前档位：$CN · 四档温控（官方\/均衡\/性能\/终极）· WebUI 点选切换 · NoMount 无损重定向|" "$M/module.prop" 2>/dev/null
fi

sync

# 6) 热加载：踢 mi_thermald 让它重新读 /odm/etc 下的 conf，免整机重启
# （服务定义：/vendor/etc/init/hw/init.mi_thermald.rc，service 名就是 mi_thermald）
OLD_PID=$(ps -A | grep "mi_thermald" | grep -v grep | head -1 | awk '{print $1}')
stop mi_thermald 2>/dev/null
sleep 1
start mi_thermald 2>/dev/null
sleep 3
NEW_PID=$(ps -A | grep "mi_thermald" | grep -v grep | head -1 | awk '{print $1}')
if [ -n "$NEW_PID" ] && [ "$NEW_PID" != "$OLD_PID" ]; then
  echo "OK $ID (hot-reloaded, thermald pid $OLD_PID -> $NEW_PID)"
else
  echo "OK $ID (applied, thermald restart unverified - reboot to be safe)"
fi
exit 0
