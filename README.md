# dotfiles

[chezmoi](https://www.chezmoi.io/) で管理している dotfiles です。

## セットアップ

```bash
./install.sh <owner | owner/repo | repository-url>
```

`mise` と `chezmoi` をインストールし、`chezmoi init --apply` を実行します。
完了後、zsh が使える環境ならそのターミナルで zsh に切り替わります (`exit` で元のシェルに戻ります)。

## Docker での動作確認

`install.sh` の動作は、Ubuntu のコンテナで確認できます。

```bash
make build   # イメージをビルドする
make run     # コンテナを起動する
```

Ubuntu のバージョンは `UBUNTU_VERSION` で変更できます (既定は `26.04`)。
イメージはバージョンごとに別のタグ (`dotfiles-test:<バージョン>`) で作られます。

```bash
make build UBUNTU_VERSION=24.04
make run UBUNTU_VERSION=24.04
```

コンテナ内で `./install.sh <owner | owner/repo | repository-url>` を実行します。
コンテナは `--rm` で起動するため、終了すると破棄されます。

## Git のコミット署名 (GPG)

コミットとタグは GPG で署名します。署名鍵は端末ごとに別の鍵を使い、秘密鍵は端末間でコピーしません。
鍵の作成と GitHub への登録は手動で行います。

### 1. 鍵を作成する

`install.sh` を実行する前に、端末ごとに一度だけ行います。
パスフレーズ入力が必要なので、Claude Code などの `!` 経由ではなく、通常のターミナルで実行してください。

```bash
export GPG_TTY=$(tty)
gpg --quick-generate-key "<GitHub ユーザー名> <GitHub の noreply メールアドレス>" ed25519 sign 2y
```

- uid のメールアドレスは `user.email` と同じにします。一致しないと GitHub で Verified になりません。
- パスフレーズは必ず設定します。
- 有効期限は 2 年です。期限が切れたら延長するか、新しい鍵に切り替えます。

### 2. 鍵 ID を確認する

```bash
gpg --list-secret-keys --keyid-format=long
```

`sec   ed25519/XXXXXXXXXXXXXXXX` の `XXXXXXXXXXXXXXXX` が鍵 ID です。

### 3. 公開鍵を GitHub に登録する

```bash
gpg --armor --export <鍵 ID>
```

出力全体 (`-----BEGIN PGP PUBLIC KEY BLOCK-----` から `END` まで) を、GitHub の Settings → SSH and GPG keys → New GPG key に貼り付けます。
GPG 鍵は複数登録できるので、端末ごとに追加します。

### 4. 鍵 ID を chezmoi に渡す

`chezmoi init` の実行中に「Git 署名用 GPG 鍵 ID」と聞かれるので、2 で確認した ID を入力します。
入力値は `~/.config/chezmoi/chezmoi.toml` の `[data]` に保存されます。

```toml
[data]
    gpgSigningKey = "XXXXXXXXXXXXXXXX"
```

- 空のまま Enter を押すと署名は無効になります (`commit.gpgsign` も設定されないので、コミットは失敗しません)。
- 鍵を作成してから設定する場合は、上記を `chezmoi.toml` に直接書き、`chezmoi apply` を実行します。
- `curl ... | bash` で実行すると stdin が端末ではないため、質問されずに署名が無効になります。署名を使う場合は `install.sh` をダウンロードして実行するか、後から `chezmoi.toml` に追記してください。

### 5. 動作を確認する

```bash
git commit --allow-empty -S -m "test"
git log --show-signature -1
```

`Good signature` と表示されれば成功です。`Inappropriate ioctl for device` で失敗する場合は、`export GPG_TTY=$(tty)` を `~/.zshrc` に追加します。
