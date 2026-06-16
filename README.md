# Naoki 時短Mac セットアップ

新しいメンバーのMacを、Naokiと同じ「時短環境」にワンクリックで揃えるためのパッケージ。

## 使い方（メンバー向け）

1. このフォルダ `team-mac-setup` をまるごと相手のMacに渡す（AirDrop / zip / Git clone どれでも）
2. **`setup.command` をダブルクリック**
3. 画面の指示に従う（パスワード・App Storeログインを求められたら入力）
4. 終わったら **手動の残作業**（アクセシビリティ許可など）を画面の案内通りにやる

> ⚠️ 初回はmacOSが「開発元未確認」で止めることがある。
> その場合は `setup.command` を **右クリック →「開く」** で実行。

## 入るもの

### アプリ（Homebrew / App Store 経由）
| アプリ | 役割 |
|---|---|
| Alfred | ランチャー |
| Clipy | クリップボード履歴＋スニペット |
| BetterSnapTool | 画面分割（Ctrl+L=左 / Ctrl+R=右） ※有料App Storeアプリ |
| Karabiner-Elements | 左⌘=英数 / 右⌘=かな ※**USキーボードの人だけ**（実行中にy/nで選択） |
| ImageOptim | 画像圧縮 |
| The Unarchiver | 解凍 |
| Google日本語入力 | IME |

### システム設定（Naokiの実測値を完全コピー）
- マウス／トラックパッド速度：**最速**
- スクロール速度：1.7
- キーリピート：**激速**（KeyRepeat=2 / InitialKeyRepeat=15）
- フルキーボードアクセス：ON
- Dock：自動非表示・小さめアイコン・拡大表示・scale最小化
- アニメーション：視差効果オフ・透明度オフ（メモリ節約）
- Finder：隠しファイル表示・パスバー・カラム表示
- ホットコーナー右下：クイックメモ
- スクショ保存先：~/Documents
- 3本指ドラッグ：オフ／タップでクリック：オン

## 自動化できないもの（手動）
- **BetterSnapTool**：有料App Storeアプリ。事前にApp Storeへサインイン＋購入が必要
- **アクセシビリティ／入力監視の許可**：OSのセキュリティ上、手で許可する必要あり

## 元に戻したいとき
- Karabiner設定：`~/.config/karabiner/karabiner.json.bak.*` を戻す
- システム設定：各 `defaults write` を `defaults delete` で消すか、システム設定アプリで戻す

## 導入したあとは
アプリを入れただけでは速くならない。**`GUIDE.md`（時短Mac 教科書）** を見ながら
使い方を体に染み込ませること。7日間の習慣化プログラム＋チートシート付き。

## フォルダ構成
```
team-mac-setup/
├── setup.command   ← ① これをダブルクリックして環境構築
├── GUIDE.md        ← ② 使い方の教科書（習慣化プログラム付き）
├── Brewfile        ← 入れるアプリ一覧
├── README.md
├── configs/        ← ホットキー設定（Karabiner / BST / Clipy）
└── images/         ← GUIDE用スクショ置き場（撮影チェックリストあり）
```
