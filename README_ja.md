# SC-AwesomeWM Rice

<p align="center">
  <a href="./README.md">
    <img src="[https://cdnjs.cloudflare.com/ajax/libs/flag-icon-css/3.5.0/flags/4x3/gb.svg](https://cdnjs.cloudflare.com/ajax/libs/flag-icon-css/3.5.0/flags/4x3/gb.svg)" alt="English" width="40">
  </a>
  &nbsp;&nbsp;|&nbsp;&nbsp;
  <a href="./README_tr.md">
    <img src="[https://cdnjs.cloudflare.com/ajax/libs/flag-icon-css/3.5.0/flags/4x3/tr.svg](https://cdnjs.cloudflare.com/ajax/libs/flag-icon-css/3.5.0/flags/4x3/tr.svg)" alt="Türkçe" width="40">
  </a>
  &nbsp;&nbsp;|&nbsp;&nbsp;
  <a href="./README_ja.md">
    <img src="[https://cdnjs.cloudflare.com/ajax/libs/flag-icon-css/3.5.0/flags/4x3/jp.svg](https://cdnjs.cloudflare.com/ajax/libs/flag-icon-css/3.5.0/flags/4x3/jp.svg)" alt="日本語" width="40">
  </a>
</p>

<p align="center">
  <img src="[https://img.shields.io/badge/OS-Arch%20Linux-1793D1?logo=arch-linux&logoColor=white](https://img.shields.io/badge/OS-Arch%20Linux-1793D1?logo=arch-linux&logoColor=white)" alt="Arch Linux">
  <img src="[https://img.shields.io/badge/WM-AwesomeWM-535d6c?logo=lua&logoColor=white](https://img.shields.io/badge/WM-AwesomeWM-535d6c?logo=lua&logoColor=white)" alt="AwesomeWM">
  <img src="[https://img.shields.io/badge/GUI-Java%20Swing-ED8B00?logo=openjdk&logoColor=white](https://img.shields.io/badge/GUI-Java%20Swing-ED8B00?logo=openjdk&logoColor=white)" alt="Java">
</p>

ゼロから構築された、超低メモリ消費（約108 MB RSS / 約6.5 MB Luaヒープ）かつ高パフォーマンスな **AwesomeWM** 設定（Rice）リポジトリです。ダークインターフェース（`#111111`）、ネオンオレンジのアクセント（`#FF8800`）、そして **Courier Prime / Noto Sans JP** フォントを中心に設計され、美観を損なうことなくシステムリソース（RAM/CPU）を最大限に効率化します。

---

## 1. AwesomeWMとは？

AwesomeWMは、X Window System (X11) 向けに開発された、極めてカスタマイズ性の高い動的タイル型ウィンドウマネージャ（Tiling Window Manager）です。

- 他の肥大化したデスクトップ環境とは異なり、不要なバックグラウンドサービスを一切持ちません。
- 設定や拡張はすべて **Lua** で記述されており、レゴブロックのように必要なモジュールだけを組み合わせて独自のUIを構築できます。

---

## 2. 主な特徴

標準的なAwesomeWMの枠を超え、独自のデスクトップウィジェット、メモリリークを完全に防ぐキャッシュ機構、および外部管理ツールを統合しています。

- **Tag #1 スマート休止アーキテクチャ（バックグラウンド負荷ゼロ）：** すべてのデスクトップウィジェット、アニメーション、ハードウェア監視は **Tag #1 がアクティブな時のみ** 動作します。Tag #2〜#9 に切り替えた瞬間、すべてのタイマー（`gears.timer`）が停止し、GIFフレームバッファがRAMから解放され、`cava` も非表示になります。
- **ハードウェアモニター (`desktop_sysmon.lua`)：** CPU、RAM（正確な `MemAvailable` 計算）、ディスク、温度を円形チャート（`arcchart`）で表示。80°C以上の警告表示および100°Cを超える **「Meltdown（炉心融解）」** モードを搭載。
- **Pure Lua + Pango/Cairo マトリックス・デジタルレイン (`desktop_matrix.lua`)：** 外部ターミナルを使わずCairoキャンバスに直接描画される、11x38グリッドの日本語カタカナ・ひらがなマトリックスアニメーション。
- **記念日対応GIFエンジン (`desktop_gif.lua`)：** `Awesome-JSONs/special_days.json` を参照し、特定の日付（正月や記念日など）には特別なGIFを、通常日はデフォルトのGIFを再生します。
- **JSONショートカット管理 & Java Swing GUI (`ShortcutManager.java`)：** `rc.lua` 内の複雑なキーバインドを廃止し、`Awesome-JSONs/shortcuts.json` に分離。付属の **Java Swing GUI** を使って、キーキャプチャや重複チェック（`Check Conflicts`）を視覚的に行えます。
- **2島構造のWibar & 折りたたみ式システムトレイ：** トップバーを左右2つのアイランドに分割。システムトレイは普段は隠れており、通知時にオレンジ色で知らせ、`>` ボタンで展開できます。
- **サブプロセス不要（Zero-Fork）のステータスウィジェット：** Wi-Fi（`/proc/net/wireless`）、バッテリー（`/sys/class/power_supply/BAT0/capacity`）、稼働時間（`/proc/uptime`）をシェル（`bash`）を介さずLuaのファイルI/Oで直接読み取り、アイコンはCairoキャッシュ（`icon_cache`）に保持します。
- **SC-Rofi コントロールセンター：** カフェインモード（スリープ防止）、ネットワーク・音声管理、動的壁紙チェンジャーを統合した半透明メニュー（`Super + Shift + D`）。

---

## 3. インストール方法

Arch Linux および Arch系ディストリビューション向けに設計されています。

### A. 依存パッケージのインストール

公式リポジトリ（`pacman`）からインストール：

```bash
sudo pacman -S alacritty awesome brightnessctl cava earlyoom fcitx5 file-roller gvfs jdk-openjdk playerctl picom rofi spectacle thunar tumbler udiskie wireplumber xautolock yazi zram-generator
```

AURヘルパー（`yay` または `paru`）からロック画面をインストール：

```bash
yay -S betterlockscreen
```

### B. テーマの適用

```bash
# 既存の設定をバックアップ
mv ~/.config/awesome ~/.config/awesome.bak

# リポジトリをクローンして配置
git clone https://github.com/SametCirik/SC-AwesomeWM.git ~/SC-AwesomeWM
mv ~/SC-AwesomeWM ~/.config/awesome
```

`Super + Ctrl + R` でAwesomeWMをリロードするとテーマが有効になります。

---

## 4. カスタムモジュールの使い方

### A. ショートカットマネージャー (Java Swing GUI & JSON)

ショートカットをGUIで編集するには、以下のコマンドを実行します：

```bash
cd ~/.config/awesome
javac ShortcutManager.java
java ShortcutManager
```

- **Add / Edit / Delete:** グローバルおよびクライアントショートカットの追加・編集・削除。
- **Capture Key:** キーボードのキーを押して直接バインドを取得。
- **Check Conflicts:** 重複しているショートカットを自動検出。

### B. 記念日GIFの設定 (`special_days.json`)

`Awesome-JSONs/special_days.json` を `"MM-DD": "ファイル名.gif"` の形式で編集することで、特定の日付に再生するGIF（`~/.config/awesome/Awesome-GIFs/` 内）を指定できます：

```json
{
  "01-01": "ascii-donut.gif",
  "10-10": "ascii-fire.gif"
}
```

---

## 5. RAM & カーネル最適化ガイド（推奨）

ZRAMやスワップ領域を使用する環境で、早期のスワップ発生によるI/Oフリーズを防ぐため、`/etc/sysctl.d/99-swappiness.conf` の設定を推奨します：

```bash
sudo nano /etc/sysctl.d/99-swappiness.conf
```

以下を記述して保存します：

```ini
vm.swappiness=15
vm.vfs_cache_pressure=50
vm.page-cluster=0
```

設定を即座に反映させます：

```bash
sudo sysctl --system
```

また、`~/.config/cava/config` にて `framerate = 30` を設定し、`pkill -USR1 cava` を実行することで描画負荷を大幅に削減できます。

---

## 6. 主なキーボードショートカット

メイン修飾キーは `Super (Mod4 / Windows)` です。

| ショートカット | 機能 | スコープ |
| :--- | :--- | :--- |
| `Super + Return` | ターミナルを起動 | Global |
| `Super + D` | Rofi アプリランチャーを起動 | Global |
| `Super + Shift + D` | SC-Rofi コントロールセンターを起動 | Global |
| `Super + E` | Thunar ファイルマネージャー (GUI) を起動 | Global |
| `Super + Shift + E` | Yazi ファイルマネージャー (TUI) を起動 | Global |
| `Print` / `Super + F12` | スクリーンショット撮影 (`spectacle`) | Global |
| `F1` | ショートカット一覧（ヘルプ）を表示 | Global |
| `F9` / `F10` / `F11` | ミュート / 音量下げ / 音量上げ | Global |
| `Super + F6` / `Super + F8` | 画面輝度を下げる / 上げる (`brightnessctl`) | Global |
| `Super + Ctrl + Shift + J` | 日本語入力切り替え (`fcitx5-remote -t`) | Global |
| `Super + 1..9` | タグ #1 〜 #9 を表示 | Global |
| `Super + F` | フルスクリーン切り替え | Client |
| `Super + Shift + C` | アクティブウィンドウを閉じる | Client |
| `Super + Ctrl + R` | AwesomeWM をリロード | Global |
| `Super + Shift + Q` | AwesomeWM を終了 | Global |

---

## 7. ライセンス & スクリーンショット

本プロジェクトは **MIT License** の下で公開されています。詳細は `LICENCE` ファイルをご確認ください。

<p align="center">
  <img width="1920" height="1080" alt="Screenshot 1" src="[https://github.com/user-attachments/assets/d0500c7b-a700-48da-9af7-12c1be61f1d5](https://github.com/user-attachments/assets/d0500c7b-a700-48da-9af7-12c1be61f1d5)" />
  <br>
  <img width="1920" height="1080" alt="Screenshot 2" src="[https://github.com/user-attachments/assets/afd23489-85a3-467b-a1ef-ce62828bf441](https://github.com/user-attachments/assets/afd23489-85a3-467b-a1ef-ce62828bf441)" />
  <br>
  <img width="1920" height="1080" alt="Screenshot 3" src="[https://github.com/user-attachments/assets/81fa8476-a72d-41bc-a43a-00730ab34293](https://github.com/user-attachments/assets/81fa8476-a72d-41bc-a43a-00730ab34293)" />
  <br>
  <img width="1920" height="1080" alt="Screenshot 4" src="[https://github.com/user-attachments/assets/859f0faf-98ae-49ab-96bc-881ab32f8cdd](https://github.com/user-attachments/assets/859f0faf-98ae-49ab-96bc-881ab32f8cdd)" />
  <br>
  <img width="1920" height="1080" alt="Screenshot 5" src="[https://github.com/user-attachments/assets/f12f3853-b382-4730-ba65-98a29d916c3d](https://github.com/user-attachments/assets/f12f3853-b382-4730-ba65-98a29d916c3d)" />
</p>
