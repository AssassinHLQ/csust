# 发布流程

> 最后更新：2026-11-10
> 本文记录「爱丽丝梦游长理」的发布配置、缓存策略、已知限制。

## 一、一键构建

```powershell
cd C:\Users\WY157\Desktop\GODOT\tools\selfsign
.\Build-Release.ps1
```

脚本依次做：清空 `build/` → Godot 导出 → 体积报告 → 自签名 → 完成。

只导出不签名：`.\Build-Release.ps1 -SkipSign`

## 二、当前包体

| 项 | 大小 |
|---|---|
| `arisu.exe`（单文件，pck 已内嵌） | **2577 MB（2.5 GB）** |
| 导出版本 | release, x86_64, Forward+ |

### 进包的资源

| 项 | 大小 | 说明 |
|---|---|---|
| `splatdata/campus_chunks10w/` | 1406.5 MB | 10×10 分块，校园高斯**实际使用** |
| `models/` | 607 MB | 去掉 `_wip_*` 后的模型 |
| `campus_ggs_q4.bin` | 351.6 MB | 粗层常驻 |
| `splatdata/school_playable.sogdata` | 86.6 MB | 校园场景 |
| `splatdata/room609.sogdata` | 38.8 MB | 画室 609 |
| `story/` | 38.8 MB | 剧情文本 + 语音 |
| `scenes/` `assets/` `scripts/` | 约 67 MB | |

### 被排除的（不进包）

| 项 | 大小 | 原因 |
|---|---|---|
| `campus_ggs.bin` | 1406.4 MB | 与分块同一份数据；正常流程不读，只在分块失败时兜底 |
| `models/_wip_esports_hotel` | 126.8 MB | 半成品，仅探针引用 |
| `models/_wip_hotel` | 68.0 MB | 同上 |
| `models/_wip_room` | 7.5 MB | 同上 |
| `_log/` | 139.3 MB | 测试日志 |
| `_arisu_captures/` | 203.4 MB | 出图产物 |
| `_sky_upscale/` | 35.4 MB | 代码零引用 |
| `splatdata/school_raw.sogdata` | 87.6 MB | 代码零引用 |
| `splatdata/collapse_test.sogdata` | 40.6 MB | 代码零引用 |
| `_backup/` `_tools/` `tools/` `build/` `_cache/` | 小 | 开发用 |

**相比未优化前，包体从 3.9 GB 降到 2.5 GB。**

## 三、缓存位置

### exe 同目录（可再生成，删了无损）

由 `scripts/cache_dir.gd` 统一管理：

| 目录 | 内容 | 实测大小 |
|---|---|---|
| `_cache/splat/` | SOG 解码缓存 `.gdgsrt` | 最多 2.1 GB |
| `_cache/window/` | 分块窗口双缓冲 `campus_window_a/b.bin` | 219.6 MB |

**不再占用用户 AppData。** 打包分发前记得删掉 `_cache/`。

如果 exe 目录不可写（装在 Program Files、只读介质），自动退回 `user://_cache/` 并打警告，不崩溃。

### AppData（玩家存档，**不能动**）

```
%APPDATA%\Godot\app_userdata\爱丽丝梦游长理\
├── settings.cfg          画质/操作设置
├── bank_card.cfg         银行卡余额
├── mech.cfg              机甲解锁状态
├── parkour_best.cfg      跑酷最好成绩
├── parkour_run.cfg       跑酷检查点
├── shader_cache/         引擎自己的着色器缓存（17 MB）
├── vulkan/               引擎管线缓存（47 MB）
└── logs/                 崩溃日志
```

`shader_cache/` 和 `vulkan/` 由 Godot 引擎自己写，**无法重定向**（没有对应的命令行参数或 ProjectSetting）。
合计约 64 MB，占比小，不建议关闭（关掉会让每次启动重新编译着色器，卡顿明显）。

## 四、exe 属性

| 字段 | 值 |
|---|---|
| FileDescription | 第三人称高斯泼溅校园探索 |
| ProductName | 爱丽丝梦游长理 |
| CompanyName | WY157 |
| FileVersion | 1.0.0.0 |
| ProductVersion | 1.0.0.0 |
| LegalCopyright | (c) 2026 WY157 |
| Icon | `res://icon.png`（512×512） |

## 五、发布级处理

### 1. 探针 autoload 已隔离

`_capture.gd` / `_pose_shots.gd` / `_play_shots.gd` 三个截图工具挂在 autoload 上，
`_ready()` 里加了：

```gdscript
if not OS.has_feature("editor") and not OS.has_feature("debug"):
    return
```

发布版（release 导出）里它们**立即返回**，即使玩家误设 `ARISU_CAPTURE=1` 也不会触发。

### 2. 分块清单自检

`campus_ggs.gd::_load_manifest()` 现在会检查每个非空块文件是否真的存在。
缺失时 `push_error` 并返回 false，**不会静默地让校园缺一块**。

因为发布版不再打包 `campus_ggs.bin`，分块失败时会明确提示：
```
[campus_ggs] 分块清单加载失败，且回退的全量 bin 也不在（res://campus_ggs.bin）。
发布版不打包 campus_ggs.bin，所以这里只能回退 GDGS 泼溅。
检查 pck 里 splatdata/campus_chunks10w/ 是否完整。
```

### 3. 开发机路径隔离

`BIN_DEV`（`C:/Users/WY157/Desktop/GODOT/_arisu_captures/campus_ggs.bin`）和
`COARSE_BIN_DEV` 现在只在 `_is_dev_build()`（编辑器或 debug 构建）下才会被查询。
发布版里这些死路径完全不会碰。

## 六、代码签名

自签名证书方案见 `tools/selfsign/README.md`。

### 已完成（2026-11-10）

| 项 | 值 |
|---|---|
| 证书主题 | `CN=WY157 Local Dev Code Signing` |
| 指纹 | `A30AE50C781DA49A89757C17AD80E15889FC8139` |
| 有效期 | 2026-11-10 ~ 2036-11-10（10 年） |
| 位置 | `CurrentUser\My` + `LocalMachine\Root` |

`build/arisu.exe` 已签名，`Get-AuthenticodeSignature` 返回 **Valid**。

### 换电脑 / 重装后

`.pfx` 和 `.pwd.txt` 是私钥，丢了只能重新生成。备份放在：
```
tools/selfsign/code-signing.pfx
tools/selfsign/code-signing.pwd.txt
```

新机器上：
```powershell
# 管理员
cd tools\selfsign
.\Run-As-Admin-Cert.ps1     # 自动弹 UAC 并安装证书
```

### 每次构建后

`Build-Release.ps1` 会自动调 `Sign-Exe.ps1`。手动签名：
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -Command "& '.\Sign-Exe.ps1' -Exe '<exe 路径>'"
```

⚠️ 自签名只在**本机**有效。给别人必须买正式代码签名证书（OV/EV）。

## 七、已知问题

| 问题 | 状态 |
|---|---|
| `window/size/mode=2` 启动最大化 | **设计如此**，玩家可在设置里改（`game_settings.gd` 的 `window_mode`） |
| `vulkan/` `shader_cache/` 仍在 AppData | 引擎限制，无法重定向，约 64 MB |
| pck 未加密 | 有意为之 |
| 首次启动要解码 SOG（约 21 秒） | 缓存命中后 1 秒 |
| `assets/sky/_orig_4096/` UID 冲突 | **已解决**：移到 `_backup/sky_orig_4096_20261110/`（与原图字节相同，零引用） |

### 关于 logs/ 目录

release 版启动时偶发 `ERROR: Failed to open 'user://logs/...'`。
不影响运行（日志是可选的），且目录建立后就不再报。

## 八、分发前检查清单

- [ ] `build/` 里只有 `arisu.exe`，没有残留的 `.pck`
- [ ] 删除 `_arisu_learn/_cache/`（别把测试缓存塞进压缩包）
- [ ] 运行一次新 exe，确认校园高斯正常显示、没有 `[campus_ggs]` 报错
- [ ] 确认 exe 属性里的版本号、公司名正确
- [ ] `Get-AuthenticodeSignature` 返回 `Valid`
- [ ] 压缩包里写一份 README（最低配置、操作说明、已知问题）

## 九、并行会话注意

`%APPDATA%\Godot\app_userdata\爱丽丝梦游长理\logs\` 是**多个会话共用**的。
别的会话跑 `--script` 自检时，输出会混进 `godot.log`。
**排查启动问题时**用 `--user-data-dir <临时目录>` 隔离，避免误判。

同理，同时开两个 `arisu.exe` 会抢同一个 `user://` 目录（存档可能互相覆盖）。
