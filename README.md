<div align="center">

**English** · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md)

<img src="App/Assets.xcassets/AppIcon.appiconset/icon.png" width="110" alt="IslandPet icon">

# IslandPet

**A jealous little pet that lives on your iPhone's Dynamic Island.**<br>
Open your main AI and it is happy. Open another one and it sulks and starts a timer.

[**Download**](https://github.com/jasoncheng627/IslandPet/releases/tag/latest) · [Install](#install)

![The opened island](docs/island.png)

</div>

## What it does

- **Jealousy**: choose your main AI and whom the pet minds. It knows Claude, ChatGPT, Gemini, Doubao, DeepSeek, Grok, Kimi and more, with lines for each. You can add your own
- **Play**: cheer it up, feed it or poke it right on the island. Enough hearts and your bond grows
- **Food**: over fifty snacks, and each pet has a favorite
- **Sounds**: a soft instrument for each character, quiet in silent mode, and you can turn them off
- **Places and weather**: 10 backdrops that can follow the weather of any city in the world
- **The day**: how often and how long you were with other AIs, with optional reminders
- **Languages**: English, 繁體中文, 简体中文

No account and no tracking. Your records stay on the phone. Only the weather goes online, through [Open-Meteo](https://open-meteo.com).

## 17 characters

![All characters](docs/pets.png)

Thirteen are drawn for this app and can wear a Santa hat, a crown, a bow, a party hat or shades. Claude Lady, Big Fat Fish, GPT Dragon and Grok Imp come from the community; see [License](#license).

## Inside the app

![The app](docs/app.png)

## Install

You need iOS 17 or later. The island needs a model that has one (most since the iPhone 14 Pro); other models show the pet on the Lock Screen.

No Mac and no jailbreak. It is not on the App Store, so you sign it yourself. A free Apple ID allows 3 such apps at a time, for 7 days each.

**With a computer (Windows or Mac)**

1. Download [IslandPet.ipa](https://github.com/jasoncheng627/IslandPet/releases/download/latest/IslandPet.ipa)
2. Install [Sideloadly](https://sideloadly.io) and connect the iPhone
3. Drop the .ipa in, enter an Apple ID (a spare one is best) and press Start
4. On the iPhone, trust the profile in Settings › General › VPN & Device Management, then turn on Developer Mode in Privacy & Security

To update, install the new version over the old one with the same Apple ID. Hearts and settings stay.

**With AltStore or SideStore**, add this source (not yet tried on every iOS version):

```
https://github.com/jasoncheng627/IslandPet/releases/download/latest/apps.json
```

## Make it react by itself

iOS does not let an app create automations, so set these up once in Shortcuts › Automation, each with Run Immediately.

| When | Action |
| --- | --- |
| An AI's app Is Opened (one for each, your main one too) | I opened an AI, then choose which one |
| Those apps Is Closed (all in one) | I'm back |
| Daily at 06:00, 13:30 and 21:00 | Put the pet on the Dynamic Island |

iOS lets it stay for 8 hours at a time, so the last one keeps it there all day. For a buzz, add “Vibrate Device” to the first one.

**Tip**: touch and hold the island to open it; a tap opens the app. It closes by itself after a moment, which iOS decides. On the Lock Screen it stays large.

## Build your own

Fork it, change the bundle id in `project.yml` and push to `main`. GitHub Actions builds an unsigned .ipa on a cloud Mac and puts it on Releases.

| To change | File |
| --- | --- |
| Lines, and which AIs it knows | `Shared/PetLines.swift` |
| Pets and hats | `Shared/PetView.swift` |
| Backdrops | `Shared/BackdropView.swift` |
| Food | `Shared/Food.swift` |
| Sounds | `Tools/make_sounds.py`, then run it once |

## License

- Code, sounds and the 13 drawn pets: [MIT](LICENSE)
- The four community characters: [CC BY-NC-SA 4.0](ART-LICENSE.md), **no commercial use**. Pictures by [CrossPet](https://github.com/lokicorvus/crosspet), designs by ZipZipPipe, 上善无形 and the community. The screenshots here show them, so the same terms apply

An unofficial fan work, not linked to Anthropic, OpenAI, DeepSeek, xAI or any other company named here.
