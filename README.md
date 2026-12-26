# 「きりのはのべる」のブログ

[![deploy](https://github.com/Kirinoha-Novel/kirinoha-novel-blog/actions/workflows/deploy.yaml/badge.svg?branch=main)](https://github.com/Kirinoha-Novel/kirinoha-novel-blog/actions/workflows/deploy.yaml) [![test](https://github.com/Kirinoha-Novel/kirinoha-novel-blog/actions/workflows/test.yaml/badge.svg?branch=main)](https://github.com/Kirinoha-Novel/kirinoha-novel-blog/actions/workflows/test.yaml) [![Zola](https://img.shields.io/badge/Zola-000000?logo=zola&logoColor=white)](https://www.getzola.org/) [![Cloudflare Workers](https://img.shields.io/badge/Cloudflare%20Workers-F38020?logo=cloudflareworkers&logoColor=white)](https://workers.cloudflare.com/) [![Nix](https://img.shields.io/badge/Nix-5277C3?logo=nixos&logoColor=white)](https://nixos.org/)

このレポジトリは、「きりのはのべる」のブログとして機能します。

ブログは、zola という SSG(静的サイトジェネレータ)を使用しています。

## 環境の Setup

### Windows ユーザーの場合

```cmd
winget install getzola.zola
```

### MacOS ユーザーの場合

```shell
brew install zola
```

### Nix ユーザーの場合 (flake を利用できる場合)

```shell
nix develop -c $SHELL
```

### その他のユーザーの場合

以下を参考に zola をインストールしてください。

https://www.getzola.org/documentation/getting-started/installation/

## commit 前の自動チェック

[lefthook](https://lefthook.dev/) で、`git commit` のたびに以下を実行します (設定は [`lefthook.yml`](lefthook.yml))。
失敗すると commit は中止されるので、表示されたエラーを直してから、もう一度 commit してください。

| 名前 | 内容 | 対象 |
| ---- | ---- | ---- |
| `fmt` | `nixfmt` で整形 (整形結果は自動で commit に含まれます) | commit する `*.nix` |
| `shellcheck` | シェルスクリプトの確認 | commit する `*.sh` |
| `actionlint` | GitHub Actions の workflow の確認 | commit する `.github/workflows/*.yaml` |
| `build` | `zola check` (外部リンクは除く) と `zola build` | 毎回 |
| `gitleaks` | パスワードや API キーなどが含まれていないかの確認 | 毎回 |

### 準備

- Nix ユーザーの場合: `nix develop` (または direnv) で環境に入ると、自動で有効になります。commit も、その環境の中で行ってください (外で実行すると、`zola` などが見つからず失敗することがあります)。
- 非 Nix ユーザーの場合: 使わなくても構いません (記事のチェックは CI でも実行されます)。使う場合は、zola に加えて lefthook・gitleaks をインストールして `lefthook install` を実行してください。`*.nix`・`*.sh`・workflow を変更するときは、nixfmt・shellcheck・actionlint も必要です。

### 手動での実行・スキップ

```shell
# commit せずに実行 (git add した変更が対象)
lefthook run pre-commit

# チェックせずに commit (急ぎのときだけ)
git commit --no-verify
```

## 記事を書くときのルール

1. 適当に作成するディレクトリ名で branch を切ってから、作業に取りかかってください。
2. 記事の追加方法は、以下の「記事の追加方法」を参照してください。

## 記事の追加方法

適当なディレクトリを`content`配下に作成し、その中に`index.md`を作成する。

`index.md`のテンプレート

```md
+++
title = "タイトル"
date = 2000-01-01
authors = ["執筆者"]
[taxonomies]
tags = ["キービジュアル", "メインヒロイン"]
+++
```

> [!WARNING]
> タグ名の表記揺れを防ぐために、`TAG_LIST.md`を確認して、存在しないタグを付けたい場合は、`TAG_LIST.md`にタグ名を追記してください。
>
> **※すでに存在しているタグの別名表記を追加するのは、やめてください。**
>
> [TAG_LIST.mdのリンク](TAG_LIST.md)

> [!WARNING]
> すでに存在するディレクトリ名は使用できません。

> [!NOTE]
> ディレクトリ名が記事の URI を識別する際の名前になります。

> [!NOTE]
> 画像などは作成したディレクトリに配置してください。

## 「きりのはのべる」のブログ特有の記法

### Code Block の各言語一覧

https://www.getzola.org/documentation/content/syntax-highlighting/

#### 例

````
```rs
fn main() {
    println!("Hello, world!");
}
```
````

![codeblock](assets/codeblock.png)

### 画像

```
{{ <image path="/content/記事のディレクトリ/画像" /> }}
```

image は、`width={int}`,`height={int}`,`caption="String"`をそれぞれオプションで追加できます。(Blog の sample ページを参照)

> [!NOTE]
>
> `width`や`height`に非常に大きな自然数を入れた場合は、Markdown の結果が表示される DOM の範囲まで大きくなります。
>
> (css のレイアウトを壊そうとしても、壊せないようにしているということです。)

#### `width`,`height`,`caption`を全て適用した例

```
{{ <image path="/content/sample/image.jpg" width={1000} height={200} caption="captionの例" /> }}
```

![image](assets/image.png)

> [!NOTE]
> 画像は自動で webp に変換されるはずなので、画像サイズは気にしなくて良いです。

### katex

```
$$
#この中に数式を書く
$$
```

#### 例

```
$$
\frac{dy}{dx} + p(x) y^2 + q(x) y + r(x) = 0
$$
```

![katex](assets/katex.png)

### mermaid

```
{% <mermaid> %}
#この中に mermaid のコードを書く
{% </mermaid> %}
```

#### 例

```
{% <mermaid> %}
flowchart LR
rdb["PostgreSQL (RDB)"] <--> server["server (main)"]
graphdb["Neo4j (GraphDB)"] <--> server["server (main)"]
meilisearch["Meilisearch (検索エンジン)"] <--> server["server (main)"]
cloudflare["Cloudflare R2 (画像保存)"] <--> image-server["image-server (画像専用)"]
server["server (main)"] <--> client["client"]
image-server["image-server (画像専用)"] <--> client["client"]
{% </mermaid> %}
```

![marmaid](assets/marmaid.png)

### note

```
{% <note> %}
# ここに note の内容を書く
{% </note> %}
```

#### 例

```
{% <note> %}
これは note です。
{% </note> %}
```

![note](assets/note.png)

### tip

```
{% <tip> %}
# ここに tip の内容を書く
{% </tip> %}
```

#### 例

```
{% <tip> %}
これは tip です。
{% </tip> %}
```

![tip](assets/tip.png)

### important

```
{% <important> %}
# ここに important の内容を書く
{% </important> %}
```

#### 例

```
{% <important> %}
これは important です。
{% </important> %}
```

![important](assets/important.png)

### warning

```
{% <warning> %}
# ここに warning の内容を書く
{% </warning> %}
```

#### 例

```
{% <warning> %}
これは warning です。
{% </warning> %}
```

![warning](assets/warning.png)

### caution

```
{% <caution> %}
# ここに caution の内容を書く
{% </caution> %}
```

#### 例

```
{% <caution> %}
これは caution です。
{% </caution> %}
```

![caution](assets/caution.png)

## 使用した SSG

zola 0.23.6

## 依存関係の自動更新

依存関係は、Renovate と `flake-update` workflow が自動で更新します。
`test` workflow の `check` ジョブが成功した更新だけが `main` に入り、そのまま本番にデプロイされます。

仕組み・必要な GitHub の設定・手動の対応が必要な場合については、[WORKFLOW.md](.github/WORKFLOW.md) を参照してください。

## レスポンシブ対応

対応済み

## templates の構造

以下、疑似的な html で表現している。
ヘッダーとフッターは全ページ共通で `base.html` に書かれている。

### トップページ (記事一覧ページを兼ねている)

```
<base.html>
  <index.html>
    <post-list.html>
      <meta.html></meta.html>
      <tags.html></tags.html>
    </post-list.html>
  </index.html>
</base.html>
```

### タグ一覧ページ

```
<base.html>
  <taxonomy_list.html></taxonomy_list.html>
</base.html>
```

### 特定のタグ一覧ページ

```
<base.html>
  <taxonomy_single.html>
    <post-list.html></post-list.html>
  </taxonomy_single.html>
</base.html>
```

### 記事ページ

```
<base.html>
  <blog-template.html>
    <meta.html></meta.html>
    <tags.html></tags.html>
    <toc> (components.html の目次コンポーネント)
  </blog-template.html>
</base.html>
```

### 404 ページ

```
<base.html>
  <404.html></404.html>
</base.html>
```

## shortcodes (components) を置く場所

`/templates/components.html`に追記してください

## References

https://www.getzola.org/documentation/getting-started/overview/#content

https://swaits.com/adding-mermaid-js-to-zola/

https://sippo.work/blog/20231105-deploy-zola-with-cloudflare-pages/

https://zenn.dev/com4dc/scraps/c6c0f5fb87a1f9
