<div align="center">

[English](README.md) · **简体中文** · [繁體中文](README.zh-Hant.md)

<img src="App/Assets.xcassets/AppIcon.appiconset/icon.png" width="110" alt="小笼包上岛的图标">

# 小笼包上岛 IslandPet

**住在 iPhone 灵动岛上、会吃醋的小宠物。**<br>
打开你的主 AI，它就开心；打开别家，它就吃醋、开始计时。

[**下载最新版**](https://github.com/jasoncheng627/IslandPet/releases/tag/latest) · [怎么安装](#安装)

![灵动岛展开的样子](docs/island.png)

</div>

## 它会做什么

- **吃醋**：自己选主 AI 是谁、对谁吃醋。认得 Claude、ChatGPT、Gemini、豆包、DeepSeek、Grok、Kimi 等十几家，每家的台词都不一样，也可以自己写
- **互动**：在岛上就能哄它、喂它、戳它，都有小动画。心够多，关系会升级
- **吃东西**：五十几种食物，每个角色有自己的最爱
- **声音**：每个角色一种柔和的乐器声，静音时不会响，也可以关掉
- **背景和天气**：10 种背景，可以跟着天气自己换；天气可以选世界上任何城市
- **记录**：今天去了别家几次、待了多久；待太久可以通知你
- **语言**：简体中文、繁體中文、English

没有账号、没有跟踪，记录只留在手机里。只有查天气会联网，用的是 [Open-Meteo](https://open-meteo.com)。

## 17 个角色

![全部角色](docs/pets.png)

13 个小宠物是自己画的，还可以戴圣诞帽、皇冠、蝴蝶结、派对帽、墨镜。Claude 御姐、大肥鱼、GPT 白龙、Grok 小恶魔来自社区，作者见[授权](#授权)。

## App 里面

![App 画面](docs/app.png)

## 安装

需要 iOS 17 以上。想显示在灵动岛，要用带灵动岛的机型（iPhone 14 Pro 以后大多有），其他机型会显示在锁屏。

不用 Mac，不用越狱。因为还没上架 App Store，要自己签名安装；免费 Apple ID 同时只能装 3 个，每 7 天要重新签一次。

**用电脑（Windows 或 Mac）**

1. 下载 [IslandPet.ipa](https://github.com/jasoncheng627/IslandPet/releases/download/latest/IslandPet.ipa)
2. 安装 [Sideloadly](https://sideloadly.io)，iPhone 接上电脑
3. 把 .ipa 拖进去，填 Apple ID，按 Start（建议用另外申请的 Apple ID）
4. iPhone：设置 › 通用 › VPN 与设备管理 › 信任；再到 隐私与安全性 打开“开发者模式”

更新时，用同一个 Apple ID 直接盖上去，爱心和设置会留着。

**用 AltStore 或 SideStore**

在“来源”加入这个网址（还没在每个 iOS 版本上试过）：

```
https://github.com/jasoncheng627/IslandPet/releases/download/latest/apps.json
```

## 让它自动反应

iPhone 不让 App 自己建立自动化，所以要在“快捷指令”› 自动化 做一次，App 里也有教学。全部选“立即运行”。

| 什么时候 | 动作 |
| --- | --- |
| 某个 AI 的 App“已打开”（每家一条，主 AI 也做） | 我打开 AI 了，选是哪一家 |
| 那些 App“已关闭”（全部选在一条） | 我回来了 |
| 每天 06:00、13:30、21:00 | 把宠物放到灵动岛 |

最后一条是因为系统一次只让它待 8 小时，定时重放就整天都在。想要震动，就在第一种里再加“设备振动”。

**小提醒**：长按灵动岛会展开，点一下是打开 App。过一下自己收起来是系统规定的，锁屏上则一直是大的。

## 自己改

Fork 之后，把 `project.yml` 里的 bundle id 换成自己的，push 到 `main`，GitHub Actions 就会用云端的 Mac 编出没签名的 .ipa，放到 Releases。

| 想改什么 | 文件 |
| --- | --- |
| 台词、认得哪些 AI | `Shared/PetLines.swift` |
| 角色和帽子 | `Shared/PetView.swift` |
| 背景 | `Shared/BackdropView.swift` |
| 食物 | `Shared/Food.swift` |
| 声音 | `Tools/make_sounds.py`，改完运行一次 |

## 授权

- 程序、声音和自己画的 13 个角色：[MIT](LICENSE)
- 四个社区角色的图：[CC BY-NC-SA 4.0](ART-LICENSE.md)，**不能商用**。立绘来自 [CrossPet](https://github.com/lokicorvus/crosspet)；设定来自 B 站 ZipZipPipe、上善无形和社区。上面的画面图里有这些角色，也适用同样的授权

非官方同人作品。Claude、ChatGPT、DeepSeek、Grok 等名称是各自公司的商标，和本项目无关。
