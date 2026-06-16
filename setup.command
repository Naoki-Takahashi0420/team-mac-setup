#!/bin/bash
# ============================================================
#  Naoki 時短Mac セットアップ（ダブルクリックで実行）
#  - Homebrewで効率化アプリを導入
#  - macOSのシステム設定をNaokiと同じ値に変更
#  - Karabiner / BetterSnapTool / Clipy のホットキーを移植
# ============================================================
set -uo pipefail

# このスクリプトがある場所（configs/ を相対で見つける）
cd "$(dirname "$0")" || exit 1
ROOT="$(pwd)"
CONF="$ROOT/configs"

BOLD=$'\033[1m'; GREEN=$'\033[32m'; YELLOW=$'\033[33m'; RED=$'\033[31m'; NC=$'\033[0m'
say()  { echo "${BOLD}${GREEN}==>${NC} $*"; }
warn() { echo "${BOLD}${YELLOW}!  ${NC} $*"; }
err()  { echo "${BOLD}${RED}x  ${NC} $*"; }

echo "============================================================"
echo "  Naoki 時短Mac セットアップ"
echo "============================================================"
echo "これからアプリの導入とシステム設定の変更を行います。"
echo "途中でパスワード入力やApp Storeログインを求められることがあります。"
read -r -p "続行しますか？ [Enter=実行 / Ctrl+C=中止] " _

# ------------------------------------------------------------
# 1. Homebrew
# ------------------------------------------------------------
if ! command -v brew >/dev/null 2>&1; then
  say "Homebrew をインストールします"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  # Apple Silicon / Intel どちらでも brew をPATHに通す
  if [ -x /opt/homebrew/bin/brew ]; then eval "$(/opt/homebrew/bin/brew shellenv)"; fi
  if [ -x /usr/local/bin/brew ];   then eval "$(/usr/local/bin/brew shellenv)"; fi
else
  say "Homebrew は導入済み"
fi

# ------------------------------------------------------------
# 2. アプリ導入（Brewfile）
# ------------------------------------------------------------
say "効率化アプリを導入します（Brewfile）"
warn "BetterSnapTool は有料App Storeアプリです。先にApp Storeへサインインし、一度購入しておいてください。"
brew bundle --file="$ROOT/Brewfile" || warn "一部のアプリ導入に失敗しました（BetterSnapTool未購入など）。ログを確認してください。"

# ------------------------------------------------------------
# 3. システム設定（Naokiの実測値を完全コピー）
# ------------------------------------------------------------
say "システム設定を適用します"

## マウス・トラックパッド
defaults write -g com.apple.mouse.scaling -float 3        # マウス速度 最速
defaults write -g com.apple.trackpad.scaling -float 3     # トラックパッド速度 最速
defaults write -g com.apple.scrollwheel.scaling -float 1.7 # スクロール速度
defaults write com.apple.AppleMultitouchTrackpad TrackpadThreeFingerDrag -bool false
defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true   # タップでクリック

## キーボード（激速リピート）
defaults write -g KeyRepeat -int 2
defaults write -g InitialKeyRepeat -int 15
defaults write -g AppleKeyboardUIMode -int 2   # フルキーボードアクセス

## Dock
defaults write com.apple.dock autohide -bool true        # 自動非表示
defaults write com.apple.dock tilesize -int 34           # アイコン小さめ
defaults write com.apple.dock magnification -bool true   # 拡大表示
defaults write com.apple.dock mineffect -string scale    # 最小化エフェクト（軽い）

## アニメーション / メモリ節約
defaults write com.apple.universalaccess reduceMotion -bool true
defaults write com.apple.universalaccess reduceTransparency -bool true

## Finder
defaults write com.apple.finder AppleShowAllFiles -bool true   # 隠しファイル表示
defaults write com.apple.finder ShowPathbar -bool true         # パスバー
defaults write com.apple.finder FXPreferredViewStyle -string clmv  # カラム表示

## ホットコーナー（右下＝クイックメモ）
defaults write com.apple.dock wvous-br-corner -int 14
defaults write com.apple.dock wvous-br-modifier -int 0

## スクショ保存先（Documents）
mkdir -p "$HOME/Documents"
defaults write com.apple.screencapture location -string "$HOME/Documents/"

# ------------------------------------------------------------
# 4. アプリ設定ファイルの移植（ホットキー類）
# ------------------------------------------------------------
say "アプリのホットキー設定を移植します"

## Karabiner（左⌘=英数 / 右⌘=かな）= USキーボード専用なので任意
echo
warn "Karabinerの「左⌘=英数 / 右⌘=かな」はUSキーボード向けの設定です。"
warn "JIS（日本語）キーボードを使っている場合は不要です。"
read -r -p "  USキーボードを使っていて、この設定を入れますか？ [y/N] " _kara
if [[ "$_kara" =~ ^[Yy]$ ]]; then
  say "Karabiner-Elements を導入します"
  brew install --cask karabiner-elements || warn "Karabiner導入に失敗"
  if [ -f "$CONF/karabiner.json" ]; then
    mkdir -p "$HOME/.config/karabiner"
    if [ -f "$HOME/.config/karabiner/karabiner.json" ]; then
      cp "$HOME/.config/karabiner/karabiner.json" "$HOME/.config/karabiner/karabiner.json.bak.$$"
      warn "既存のKarabiner設定を .bak に退避しました"
    fi
    cp "$CONF/karabiner.json" "$HOME/.config/karabiner/karabiner.json"
    say "Karabiner設定を適用（左⌘=英数 / 右⌘=かな）"
  fi
else
  say "Karabinerはスキップしました"
fi

## BetterSnapTool（Ctrl+L/R 画面分割）
if [ -f "$CONF/com.hegenberg.BetterSnapTool.plist" ]; then
  defaults import com.hegenberg.BetterSnapTool "$CONF/com.hegenberg.BetterSnapTool.plist" \
    && say "BetterSnapToolのホットキーを適用（Ctrl+L=左 / Ctrl+R=右）"
fi

## Clipy（クリップボード履歴のホットキー）
if [ -f "$CONF/com.clipy-app.Clipy.plist" ]; then
  defaults import com.clipy-app.Clipy "$CONF/com.clipy-app.Clipy.plist" \
    && say "Clipyの設定を適用"
fi

# ------------------------------------------------------------
# 5. 反映（関連プロセス再起動）
# ------------------------------------------------------------
say "設定を反映します（Dock / Finder 再起動）"
killall Dock 2>/dev/null || true
killall Finder 2>/dev/null || true
killall SystemUIServer 2>/dev/null || true

# ------------------------------------------------------------
# 6. 手動で必要な残作業
# ------------------------------------------------------------
echo
echo "============================================================"
echo "  ${GREEN}自動セットアップ完了${NC}"
echo "============================================================"
echo "${BOLD}■ 手動で必要な残作業（重要）${NC}"
echo "  1) アクセシビリティ許可を与える："
echo "     システム設定 > プライバシーとセキュリティ > アクセシビリティ で"
echo "     [BetterSnapTool] を ON にする（Karabinerを入れた人は[Karabiner-Elements]も）"
echo "  2) （Karabiner導入時のみ）起動して入力監視の許可を与える"
echo "  3) Google日本語入力を使う場合：システム設定 > キーボード > 入力ソース で追加"
echo "  4) Alfred / Clipy / BetterSnapTool を一度起動 → ログイン時に自動起動を許可"
echo
echo "  ※ KeyRepeat等の一部設定は ${BOLD}再ログイン後${NC} に完全反映されます。"
echo "============================================================"
read -r -p "Enterで終了 " _
