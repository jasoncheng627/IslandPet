<div align="center">

[English](README.md) · [简体中文](README.zh-Hans.md) · **繁體中文**

<img src="App/Assets.xcassets/AppIcon.appiconset/icon.png" width="110" alt="小籠包上島的圖示">

# 小籠包上島 IslandPet

**住在 iPhone 靈動島上、會吃醋的小寵物。**<br>
打開你的主 AI，它就開心；打開別家，它就吃醋、開始計時。

[**下載最新版**](https://github.com/jasoncheng627/IslandPet/releases/tag/latest) · [怎麼安裝](#安裝)

![靈動島展開的樣子](docs/island.png)

</div>

## 它會做什麼

- **吃醋**：自己選主 AI 是誰、對誰吃醋。認得 Claude、ChatGPT、Gemini、豆包、DeepSeek、Grok、Kimi 等十幾家，每家的台詞都不一樣，也可以自己寫
- **互動**：在島上就能哄它、餵它、戳它，都有小動畫。心夠多，關係會升級
- **吃東西**：五十幾種食物，每個角色有自己的最愛
- **聲音**：每個角色一種柔和的樂器聲，靜音時不會響，也可以關掉
- **背景和天氣**：10 種背景，可以跟著天氣自己換；天氣可以選世界上任何城市
- **紀錄**：今天去了別家幾次、待了多久；待太久可以通知你
- **語言**：繁體中文、简体中文、English

沒有帳號、沒有追蹤，紀錄只留在手機裡。只有查天氣會連網，用的是 [Open-Meteo](https://open-meteo.com)。

## 17 個角色

![全部角色](docs/pets.png)

13 個小寵物是自己畫的，還可以戴聖誕帽、皇冠、蝴蝶結、派對帽、墨鏡。Claude 御姐、大肥魚、GPT 白龍、Grok 小惡魔來自社群，作者見[授權](#授權)。

## App 裡面

![App 畫面](docs/app.png)

## 安裝

需要 iOS 17 以上。想顯示在靈動島，要用有靈動島的機型（iPhone 14 Pro 以後大多有），其他機型會顯示在鎖定畫面。

不用 Mac，不用越獄。因為還沒上架 App Store，要自己簽名安裝；免費 Apple ID 同時只能裝 3 個，每 7 天要重新簽一次。

**用電腦（Windows 或 Mac）**

1. 下載 [IslandPet.ipa](https://github.com/jasoncheng627/IslandPet/releases/download/latest/IslandPet.ipa)
2. 安裝 [Sideloadly](https://sideloadly.io)，iPhone 接上電腦
3. 把 .ipa 拖進去，填 Apple ID，按 Start（建議用另外申請的 Apple ID）
4. iPhone：設定 › 一般 › VPN 與裝置管理 › 信任；再到 隱私權與安全性 打開「開發者模式」

更新時，用同一個 Apple ID 直接蓋上去，愛心和設定會留著。

**用 AltStore 或 SideStore**

在「來源」加入這個網址（還沒在每個 iOS 版本上試過）：

```
https://github.com/jasoncheng627/IslandPet/releases/download/latest/apps.json
```

## 讓它自動反應

iPhone 不讓 App 自己建立自動化，所以要在「捷徑」› 自動化 做一次，App 裡也有教學。全部選「立即執行」。

| 什麼時候 | 動作 |
| --- | --- |
| 某個 AI 的 App「已打開」（每家一條，主 AI 也做） | 我打開 AI 了，選是哪一家 |
| 那些 App「已關閉」（全部選在一條） | 我回來了 |
| 每天 06:00、13:30、21:00 | 把寵物放到靈動島 |

最後一條是因為系統一次只讓它待 8 小時，定時重放就整天都在。想要震動，就在第一種裡再加「震動裝置」。

**小提醒**：長按靈動島會展開，點一下是打開 App。過一下自己收起來是系統規定的，鎖定畫面上則一直是大的。

## 自己改

Fork 之後，把 `project.yml` 裡的 bundle id 換成自己的，push 到 `main`，GitHub Actions 就會用雲端 Mac 編出沒簽名的 .ipa，放到 Releases。

| 想改什麼 | 檔案 |
| --- | --- |
| 台詞、認得哪些 AI | `Shared/PetLines.swift` |
| 角色和帽子 | `Shared/PetView.swift` |
| 背景 | `Shared/BackdropView.swift` |
| 食物 | `Shared/Food.swift` |
| 聲音 | `Tools/make_sounds.py`，改完執行一次 |

## 授權

- 程式、聲音和自己畫的 13 個角色：[MIT](LICENSE)
- 四個社群角色的圖：[CC BY-NC-SA 4.0](ART-LICENSE.md)，**不能商用**。立繪來自 [CrossPet](https://github.com/lokicorvus/crosspet)；設定來自 B 站 ZipZipPipe、上善無形和社群。上面的畫面圖裡有這些角色，也適用同樣的授權

非官方同人作品。Claude、ChatGPT、DeepSeek、Grok 等名稱是各自公司的商標，和本專案無關。
