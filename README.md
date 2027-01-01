# 温控档位 (whale_thermal_unlock)

为 **Redmi Turbo 3 / POCO F6 (peridot)** 定制的 KernelSU 温控档位模块。

## 功能

四档温控切换，KernelSU WebUI 点选，免重启热加载：

| 档位 | 行为 |
|---|---|
| 1 官方默认 | 小米原厂温控，37°C 起逐档压制 |
| 2 均衡 | 45°C 以下满频 / 47°C 降一档 / 50°C+ 大幅限制 |
| 3 性能 | 45°C 以下满频 / 47°C 轻微 / 50°C+ 中度 |
| 4 终极 | 50°C 以下完全不限 / 50–52°C 轻微 / 55°C+ 大限制 |

## 依赖

- KernelSU 或其分支（SukiSU 等）
- **NoMount (nomount) 元模块**：本模块的挂载由 nomount 的 44 条 VFS 重定向规则实现。需先安装 nomount 并用 `nm rule add /odm/etc/thermal-<name>.conf <module路径>/odm/etc/thermal-<name>.conf` 逐条添加（安装后首次重启由安装脚本自动完成）。

## 工作原理

1. 小米温控配置为 AES-128-CBC 加密（key=IV=`thermalopenssl.h`），存于 `/odm/etc/thermal-*.conf`（44 个）
2. 本模块内置四档解密→修改→重加密的完整配置（每档 44 个 conf，plain 为明文参考、enc 为实际部署用密文）
3. 切档 = 覆盖模块 `odm/etc/` 下的 conf → nomount 规则即时重定向 `/odm/etc` 读取 → `stop/start mi_thermald` 热加载
4. 不动任何原分区，卸载即还原

## 安装

KernelSU 刷入 zip 即可。装完重启，然后在 nomount 里确认 44 条 thermal 规则已生成。

## 使用

- KernelSU → 模块 → WebUI 打开「温控档位」，点选档位 → 应用（立即热生效）
- 切换后当前档位会在三处标出：WebUI 顶部 / module.prop description / `/storage/emulated/0/Ayx/肥鱼/当前温控档位.txt`

## 免责

仅适用于 peridot（HyperOS 4 / Android 17）实测环境，其他机型请自行评估。改温控的后果（过热降频保护失效）自担。
