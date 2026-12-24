# rimoenic's dotfiles

Nix と Home Manager（Flakes）で管理する dotfiles。従来の symlink ベースから宣言的な Nix 設定への移行期にある。

## セットアップ

### Windows から始める場合

WSL・PowerShell 7 の導入から WSL 内のセットアップまでをまとめて行う。PowerShell で実行する（標準の 5.1 でよい）。

```powershell
Invoke-WebRequest -UseBasicParsing https://raw.githubusercontent.com/rimoenic/dotfiles/main/doc/bootstrap.ps1 -OutFile "$env:TEMP\bootstrap.ps1"
powershell -ExecutionPolicy Bypass -File "$env:TEMP\bootstrap.ps1"
```

途中で止まったら、最後に表示される「次にやること」（Ubuntu のユーザー作成や再起動など）を済ませて再実行すると、続きから進む。詳細は [windows/README.md](windows/README.md) を参照。

### WSL / Linux だけの場合

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/rimoenic/dotfiles/main/doc/installer.sh)
```

> 今後 `bootstrap.sh` としてルート直下に移動予定。

## 構成

```
nix/
  flake.nix     # Flakes 設定
  home.nix      # Home Manager メイン設定
git/            # Git 設定（Windows/WSL 共通。include で読む）
zsh/            # Zsh 設定（レガシー）
nvim/           # Neovim 設定（レガシー）
windows/        # WSL / Windows Terminal 設定
doc/
  bootstrap.ps1 # Windows 起点のブートストラップ
  installer.sh  # WSL / Linux 側のブートストラップ
  nix-patterns.md
  migration.md
```

## ドキュメント

- [Nix/Home Manager 設定パターン](doc/nix-patterns.md)
- [移行ロードマップ・クリーンアップ候補](doc/migration.md)
