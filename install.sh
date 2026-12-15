#!/usr/bin/env bash
# dotfiles のブートストラップスクリプト
# mise -> chezmoi の順にインストールし、`chezmoi init --apply` を実行する
#
# 使い方:
#   curl -fsSL https://raw.githubusercontent.com/<owner>/<repo>/main/install.sh | bash -s -- <owner or owner/repo or URL>
#   ./install.sh <owner or owner/repo or URL>
#
# 引数は `chezmoi init` にそのまま渡される
#   <owner>        -> https://github.com/<owner>/dotfiles
#   <owner>/<repo> -> https://github.com/<owner>/<repo>
#   URL            -> そのままクローン
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "usage: $0 <github-owner | owner/repo | repository-url>" >&2
  exit 1
fi
repo="$1"

export PATH="$HOME/.local/bin:$PATH"

# chezmoi init には git、mise のインストールには curl が必要
if ! command -v git >/dev/null 2>&1 || ! command -v curl >/dev/null 2>&1; then
  sudo apt-get update
  sudo DEBIAN_FRONTEND=noninteractive apt-get install -y git curl ca-certificates
fi

if ! command -v mise >/dev/null 2>&1; then
  curl -fsSL https://mise.run | sh
fi

# chezmoi は mise で管理する (`mise use -g` は管理対象の config.toml と衝突するため使わない)
mise exec chezmoi@latest -- chezmoi init --apply "$repo"

# install.sh を実行したターミナルでも zsh に切り替える
# (子プロセスは親シェルを置き換えられないため、zsh を起動して引き継ぐ。zsh を抜けると元のシェルに戻る)
# 端末に接続されていない場合 (CI など) は何もしない
for brew in /home/linuxbrew/.linuxbrew/bin/brew /opt/homebrew/bin/brew; do
  zsh_path="$(dirname "$brew")/zsh"
  if [[ -x "$zsh_path" && -t 1 ]] && ( : </dev/tty ) 2>/dev/null; then
    exec "$zsh_path" -l </dev/tty
  fi
done
