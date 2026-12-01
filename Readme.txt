# KiwiChat

> **⚠️ Disclaimer:** This addon was generated with AI. Please review the code and use it at your own caution.

**KiwiChat** is a lightweight World of Warcraft addon that displays a high-contrast, pulsing visual alert box on your screen whenever you receive a **Whisper**, **Group** message, or **Guild** message—so you never miss important chats while your main chat window is flooded with loot, trade spam, or combat logs.

---

## ✨ What This Addon Does

* **Priority Alert Banner:** Pops up a pulsing yellow-and-blue notification frame (`Whisper!`, `Group!`, or `Guild!`) near the upper-right of your screen when someone messages you.
* **Smart Priority System:**
  1. **Whisper** (Highest priority — overrides Group and Guild alerts)
  2. **Group** (Party, Raid, Raid Warning, and Battleground/Instance chat — overrides Guild alerts)
  3. **Guild** (Guild, Officer, and Guild Achievements — shows only when no Whisper or Group alert is active)
* **Ignores Your Own Messages:** Automatically filters out messages sent by your own character so you don't trigger alerts on yourself.
* **Auto-Dismiss on Chat Click:** Clicking anywhere inside your chat window (`ChatFrame1`) or chat tab bar automatically clears the active alert.
* **Manual Dismiss & Repositioning:**
  * **Left-Click** the alert box to dismiss it immediately.
  * **Right-Click + Drag** the alert box anywhere on your screen to reposition it.

---

## 💬 Recommended Chat Tabs Setup

While KiwiChat listens directly to WoW's internal chat events (so alerts will trigger regardless of your chat window settings), **the addon works best when you separate your social channels into dedicated chat tabs** so you can click a tab to immediately read the message and dismiss the alert:

1. **General (Default Tab):** Keep your standard General, Trade, Say, Yell, and System/Loot messages here.
2. **Whisper Tab:**
   * Right-click the **General** tab -> **Create New Window** -> Name it `Whisper`.
   * Right-click the **Whisper** tab -> **Settings** -> Uncheck everything except **Whisper** and **Battle.net Whisper**.
3. **Group Tab:**
   * Create a tab named `Group`.
   * In its **Settings**, enable only **Party**, **Party Leader**, **Raid**, **Raid Leader**, **Raid Warning**, and **Instance / Battleground** channels.
4. **Guild Tab:**
   * Create a tab named `Guild`.
   * In its **Settings**, enable only **Guild**, **Officer**, and **Guild Achievement** messages.

*(Tip: Uncheck Whispers, Group, and Guild from your noisy **General** tab so your main window stays clean, and let KiwiChat notify you whenever one of your dedicated tabs gets a new message!)*

---

## 🛠️ Slash Commands (Testing)

You can test the alert styles and position anytime in-game using `/kiwichat`:

* `/kiwichat whisper` — Preview the **Whisper!** alert
* `/kiwichat group` — Preview the **Group!** alert
* `/kiwichat guild` — Preview the **Guild!** alert
* `/kiwichat hide` (or `/kiwichat clear`) — Manually hide the active alert

---

## 📦 Installation

1. Download or clone this repository into a folder named `KiwiChat` (if downloading as a ZIP from GitHub, extract it and rename `KiwiChat-main` to `KiwiChat`).
2. Move the `KiwiChat` folder into your WoW AddOns directory:
   * **Classic / SoD / Era:** `World of Warcraft\_classic_era_\Interface\AddOns\KiwiChat` (or `_classic_`)
   * **Retail:** `World of Warcraft\_retail_\Interface\AddOns\KiwiChat`
3. Restart WoW or type `/reload` in-game.
