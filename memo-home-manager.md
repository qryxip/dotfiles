# Home Manager

Git と Neovim の設定はそれぞれ [git/config](common/ln/homedir/.config/git/config) と
[nvim/init.lua](common/ln/homedir/.config/nvim/init.lua) を編集する。
Git が使う delta、GitHub CLI、GnuPG もインストールする。GitHub の認証と署名鍵の準備は各環境で行う。

## Arch Linux

`ryo`（`x86_64-linux`）用。設定を変更したらリポジトリのルートで実行する。

```sh
export NIX_CONFIG='extra-experimental-features = nix-command flakes'
nix flake check
home-manager switch --flake .#ryo
```

### 初回のみ

初回は `home-manager` コマンドも含めてビルドする。旧セットアップのリンクがあれば
`.before-home-manager` に退避する。`~/.config/git/ignore` はそのまま残る。

```sh
(
  set -e
  export NIX_CONFIG='extra-experimental-features = nix-command flakes'
  generation=$(nix build --no-link --print-out-paths .#homeConfigurations.ryo.activationPackage)
  for rel in git/config nvim; do
    file="$HOME/.config/$rel"
    if [ -L "$file" ] && [ "$file" -ef "common/ln/homedir/.config/$rel" ]; then
      mv -T --update=none-fail "$file" "$file.before-home-manager"
    fi
  done
  "$generation/activate"
)
```

移行後は旧スクリプトで Neovim のリンクを作り直さない。

## Neovim のプラグイン

lazy.nvim が `~/.config/nvim/lazy-lock.json` を更新できるよう、ファイルがないときだけ
リポジトリからコピーする。更新結果を共有するときは次のコマンドで書き戻す。

```sh
cp ~/.config/nvim/lazy-lock.json common/ln/homedir/.config/nvim/lazy-lock.json
```

## NixOS

ホスト側の flake でこのリポジトリを `dotfiles` として読み込み、
`nixpkgs.lib.nixosSystem` の `modules` に共通設定を組み込む。
`ryo` のユーザー定義と disko のディスク構成はホスト側に置く。

```nix
{
  modules = [
    # ホスト固有のモジュールと disko の設定をここに追加する。
    home-manager.nixosModules.home-manager
    {
      home-manager.useGlobalPkgs = true;
      home-manager.useUserPackages = true;
      home-manager.users.ryo = dotfiles.homeModules.default;
    }
  ];
}
```
