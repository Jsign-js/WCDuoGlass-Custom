# GlassSwitch-Custom（WCDuoGlass 定制版）

在**非 iPhone Duo 的直板机**上，用数据层方式打开微信 8.0.81 的液态玻璃（Liquid Glass）界面。
**不注入 dylib、不重签微信、不越狱** —— 只改微信自己留在本地的实验缓存文件。

本仓库基于 [PIE-xu/WCDuoGlass](https://github.com/PIE-xu/WCDuoGlass)（GPL-3.0）修改，新增：

- **QQ 灰度说明模块**：明确提示 QQ 液态玻璃依赖腾讯服务端灰度，本地开关不保证生效
- **关于 / 版权页**：开源仓库跳转、作者信息与交流群
- **GitHub Actions 云端构建**：自动产出未签名 IPA

> 本仓库为二次开发版，原作者版权声明（GPL-3.0）完整保留。原版说明见 [README.upstream.md](README.upstream.md)。

---

## 功能

| Tab | 说明 |
|---|---|
| 诊断 | 检测沙盒能力、定位微信实验目录 |
| 开关 | 写入/还原微信液态玻璃实验开关（`clicfg_ios26_redesign_enabled`）|
| 备份 | 自动备份与还原实验缓存 |
| QQ | QQ 灰度提示与排查指引（不支持强制开启）|
| 关于 | 版权、开源仓库、作者 QQ、交流群 |

微信部分完全复用原版数据层实现（PBCoder 实验缓存读写、`worse_query` 沙盒扩展）。

### 关于 QQ

QQ 的液态玻璃由**服务端灰度下发 + 本地开关**双重控制，开关位于 QQ 的 MMKV
（`_mmkv.UnitedConfig.storage`，key `qq_liquid_glass_enabled_key_switch`），
并带 `grayEnabled / userEnabled / grayValue` 三层门控。账号不在腾讯灰度名单时，
本地写入不会生效。本工具**不提供强制开启**，QQ 页仅作状态说明与排查指引。

---

## 云端构建（GitHub Actions）

推送到 `main` 或在 Actions 页手动触发 `Build IPA` 工作流，即可在 `Artifacts`
下载 `GlassSwitch-Custom-ipa`。

- 免费 macOS runner 无开发者证书，产出的是**未签名 IPA**。
- 请用 **AltStore / SideStore / TrollStore / 爱思助手** 等工具重签后安装。

## 本地构建

需要 macOS + Xcode + [XcodeGen](https://github.com/yonaskolb/XcodeGen)：

```bash
xcodegen generate
open WCDuoGlass.xcodeproj   # 选自己的开发者团队签名
```

侧载时务必保留 **App Groups** 能力（`group.com.jisuwl.app`，Bundle ID 为 `com.jisuwl.app`）——
这是 `worse_query` 沙盒扩展工作的前提，Bundle ID 与 App Group 需保持配套，不要单独改动。

> 依赖 `worse_query`（`container_query` 沙盒扩展），仅在 **iOS 27.3 beta 1 及以下**可用；
> 更高版本系统已修补该漏洞。

---

## 目录结构

```
Sources/
  App.swift            入口
  ContentView.swift    5 个 Tab（诊断/开关/备份/QQ/关于）
  AppModel.swift       状态与业务逻辑
  QQModuleView.swift   QQ 灰度说明（新增）
  AboutView.swift      关于/版权页（新增）
  ExptStore.{h,m}      微信实验缓存读改写
  ExptInsert.{h,m}     PBCoder 插入实现
  WCSandbox.{h,m}      沙盒扩展 + 容器定位
  PBWire.{h,m}         protobuf 底层
  worse_query.{h,m}    沙盒逃逸（forcequitOS，GPL-3.0）
.github/workflows/build.yml  云端构建
project.yml           XcodeGen 工程定义
```

---

## 版权与许可

- 基于 **PIE-xu/WCDuoGlass**（GPL-3.0）修改，原作者版权保留
- `worse_query` 来自 **forcequitOS/worse_query**（GPL-3.0）
- 本项目遵循 **GPL-3.0**，衍生分发请同样开源并保留原版权声明

**作者 QQ：35671081 · 交流群：692397089**（App 关于页可一键跳转加群）

---

## 免责声明

本项目仅用于**个人技术研究与学习**。改写第三方 App 私有数据可能违反其用户协议，
可能导致账号风控、数据丢失或设备保修失效。请勿用于非法用途、批量操作或规避风控，
由此产生的一切风险由使用者自行承担。
