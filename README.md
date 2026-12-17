# DouyinAntiRecall

一款面向 iOS Rootless（无根越狱）环境的开源抖音（Aweme）私信防撤回插件。支持在线文字/图片/表情包全类型拦截，并通过 **跨进程 APNs 通知扩展（`AwemeNotificationService`）+ 共享 App Group** 突破“杀后台离线撤回”限制，还原离线被撤回的文字消息。

> [!WARNING]
> **免责声明**：本项目完全开源，仅用于 iOS 逆向工程与 Theos/Logos 插件开发技术学习与交流，严禁用于任何商业或违规用途。使用本插件产生的一切风险由使用者自行承担。

---

## 核心特性

- **在线全类型防撤回**：拦截私聊与群聊中的文字、加密图片（`type=27`）、表情包（`type=5/8/51`）撤回指令，同时拦截本地附件硬删除与气泡不可用标记，原消息气泡保持完整、退出重进或重启抖音均不丢失。
- **杀后台离线文字防撤回（跨进程 APNs 还原）**：
  - 当抖音被彻底划掉关闭时，对方发来私信会由系统唤醒抖音后台通知扩展 `AwemeNotificationService`；
  - 插件在通知到达瞬间将消息文本写入共享 App Group 缓存（并忽略后续撤回覆盖推送），同时自动清洗 `私信了你：`、`xxx私信了你：` 等推送前缀；
  - 重新打开抖音拉取到被服务端抹空成 `Recall Content Hided` / `{}` 的离线撤回占位包时，自动还原真实文字气泡并补发居中撤回提示。
- **三行居中防撤回提示 + 点击定位高亮**：
  - 在原消息流下方插入持久化原生系统提示消息（第 1 行时间 / 第 2 行 `已拦截 <真实昵称/备注> 撤回的消息` / 第 3 行暖橙黄色可点击原文或类型摘要）；
  - 点击第 3 行可自动滚动定位到被撤回的原气泡并触发高亮闪动反馈（原气泡已在当前屏内时同样触发高亮）。
- **零误报、零刷屏、支持自己正常撤回**：
  - 严格基于扩展字段撤回白名单键拦截，绝不误判视频点赞/表情回应等普通 `type=50002` 更新包；
  - 精准追踪本人主动发起的撤回操作，自己发错消息依然可以正常撤回与重新编辑；
  - 离线图片或无推送记录的历史撤回自动保持原生撤回提示，绝不产生空白气泡。

---

## 环境要求

- **系统版本**：iOS 15.0 及以上（实测环境：iPhone 14 Pro Max / iOS 16.5 / Dopamine Rootless）
- **越狱环境**：Rootless 无根越狱（Dopamine、palera1n 等）
- **适配抖音版本**：抖音 `41.3.0`（其他相近版本可按需微调）
- **离线文字还原前提**：iOS 系统允许抖音推送通知，且抖音内开启了通知显示消息详情

---

## 技术实现简述

1. **主进程拦截层（`DARMainAppGroup` -> `com.ss.iphone.ugc.Aweme`）**
   - 在 `TIMXPullerMessageHandler` / `TIMXPullerInserter` / `TIMXNewMessageStore` 拦截带撤回标记的 `type=50002` 与 `type=40001` 控制包，并保护 `updateSavedMessage:`、`hardDeleteFilesBelongToMessage:InConversation:` 及 `AWEIMMessage` 不可用状态；
   - 通过 `AWEIMMessageAddLocalMessageInteractor` 与 `AWEIMNoticeMessage` 构造并持久化三行居中提示，利用 `AWEIMMessage` 原生按 UID 查询显示名方法获取真实昵称/备注，借助 `YYTextHighlight` + `AWEIMMessageListDataComponent` 实现点击定位与高亮。
2. **通知扩展捕获层（`DARNotificationExtensionGroup` -> `com.ss.iphone.ugc.Aweme.PushNotificationAttachment`）**
   - 通过 Logos `%group` 与 `%ctor` 按进程分流加载，扩展进程零多余内存开销；
   - Hook `AWEExtensionNotificationService -didReceiveNotificationRequest:withContentHandler:`，捕获 APNs 原始与富通知文本并写入共享容器 `group.com.ss.iphone.ugc.Aweme.extension`，在主进程拉取离线空壳时按精确 ID / `msg_index` / 会话时间窗匹配还原。

---

## 安装方式

### 方式一：直接下载 Release 安装（推荐）
1. 前往本仓库 [Releases](https://github.com/LL-opop/DouyinAntiRecall/releases) 页面下载最新 `com.llopop.douyinantirecall_x.x.x_iphoneos-arm64.deb`；
2. 通过 Sileo / Zebra / Filza 安装，安装后会自动重启抖音进程。

### 方式二：自行通过 Theos 编译

```bash
git clone https://github.com/LL-opop/DouyinAntiRecall.git
cd DouyinAntiRecall

# 编译正式版 Rootless .deb（关闭调试日志）
make package FINALPACKAGE=1

# 或直接编译并安装到已连接 SSH 的越狱设备
make package install FINALPACKAGE=1
```

> 若需要开启无隐私元数据诊断日志用于二次开发调试，去掉 `FINALPACKAGE=1` 直接执行 `make package install` 即可。

---

## 卸载方式

在 Sileo / Zebra 中搜索 `DouyinAntiRecall` 卸载，或在终端执行：

```bash
dpkg -r com.llopop.douyinantirecall
killall Aweme AwemeNotificationService 2>/dev/null || true
```

---

## 开源协议

本项目基于 [MIT License](LICENSE) 开源。
