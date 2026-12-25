# 小籠包上島 IslandPet

住在 iPhone 靈動島上的小寵物。你一打開別家 AI，它就吃醋、開始計時。

![畫面](https://raw.githubusercontent.com/jasoncheng627/IslandPet/pictures/gallery2.png)

- 社群角色：Claude 御姐、大肥魚、GPT 白龍、Grok 小惡魔
- 另外 13 個自己畫的角色、5 種配件、10 種背景（也可以跟著天氣自己換）
- 吃醋時可以「哄哄他」或「不管他」，平常可以「餵一口」「戳一下」，都有小動畫；心夠多關係會升級
- 自己選主 AI 是誰、對誰吃醋：打開主 AI 它開心，打開別家它吃醋
- 每個角色有自己的聲音，全部用程式合成（`Tools/make_sounds.py`，MIT），可以關
- 五十幾種食物，每個角色有自己的最愛
- 認得 Claude、ChatGPT、Gemini、豆包、DeepSeek、Grok、Kimi 等 十幾家，每家有自己的台詞；也可以自己寫
- 繁體中文、简体中文、English
- 天氣可以選世界上任何城市
- 今天去了別家幾次、待了多久；待太久會通知你（可以關）
- 沒有帳號、沒有追蹤，紀錄只留在手機。天氣來自 [Open-Meteo](https://open-meteo.com)

需要 iOS 17 以上。靈動島要 iPhone 14 Pro 以上，其他機型會顯示在鎖定畫面。

## 安裝（不用 Mac，不用越獄）

還沒上架 App Store，所以要自己簽名安裝。免費 Apple ID 同時只能裝 3 個，每 7 天要刷新一次。

**A. 已經有 AltStore 或 SideStore**

在「來源」加入這個網址，之後點一下就能裝、能更新：

```
https://github.com/jasoncheng627/IslandPet/releases/download/latest/apps.json
```

**B. 用 Windows 或 Mac**

1. 下載 [IslandPet.ipa](https://github.com/jasoncheng627/IslandPet/releases/download/latest/IslandPet.ipa)
2. 安裝 [Sideloadly](https://sideloadly.io)，iPhone 接上電腦
3. 把 .ipa 拖進去，填 Apple ID，按 Start（建議用另外申請的 Apple ID）
4. iPhone：設定 › 一般 › VPN 與裝置管理 › 信任；再到 隱私權與安全性 打開「開發者模式」

## 讓它自動吃醋

iPhone 不讓 App 自己建立自動化，所以要在「捷徑」手動做，App 裡也有教學：

| 什麼時候 | 動作 |
| --- | --- |
| ChatGPT、Gemini、豆包… 已打開，立即執行 | 我打開 AI 了，選是哪一家；每家一條，主 AI 也做（想震動再加「震動裝置」） |
| 同樣那幾個 App 已關閉，立即執行 | 我回來了 |
| 每天 06:00、13:30、21:00，立即執行 | 把寵物放到靈動島（系統一次只給 8 小時，這樣就整天都在） |

## 自己改

改完 push 到 `main`，GitHub Actions 會用雲端 Mac 編出沒簽名的 .ipa，放到 Releases。Fork 之後請把 `project.yml` 裡的 bundle id 換成自己的。

- 台詞：`Shared/PetLines.swift`
- 角色：`Shared/PetView.swift`
- 背景：`Shared/BackdropView.swift`

程式和自己畫的角色是 MIT 授權。四個社群角色的圖是 **CC BY-NC-SA 4.0**（不能商用），作者和條款見 [ART-LICENSE.md](ART-LICENSE.md)。
