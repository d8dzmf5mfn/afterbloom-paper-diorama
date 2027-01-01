[English](README.md) / **日本語** / [한국어](README.ko.md) / [简体中文](README.zh-CN.md)

# Afterbloom Paper Diorama

Godot で小さな等角投影の町を作ってみましょう。家を描き、草地に川を通し、道をつなぐと、夕暮れには窓に明かりがともります。8 つのスキルを使って、絵作りから操作できるシーンまでを順に試せます。

この制作にはかなりの時間がかかっています。気に入っていただけたら、⭐ を残していただけると嬉しいです。

**[キットをダウンロード](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/Afterbloom-Paper-Kit.zip)**　/　[19 秒のプレイ動画](examples/PaperTown/proof/PaperTown.mp4)　/　[8 つのスキルを見る](docs/kit/README.md)　/　[従来の v1.1.0 版](docs/classic/README.md)

![夕暮れの Paper Town。川沿いの 5 軒の家が広場につながる様子](examples/PaperTown/proof/dusk.png)

## [紙の地球](skills/afterbloom-paper-earth/guide.ja.md) / [紙の家具工房](skills/afterbloom-paper-furniture/guide.ja.md)

[地球の立体モデル](skills/afterbloom-paper-earth/model/Atlantic.glb)と、ゲームの大西洋をたどる半球カメラを収録。家具工房では6点の作例、24点の編集可能な原稿、Aseprite Lua の制作ツールを使えます。

| [紙の地球](skills/afterbloom-paper-earth/guide.ja.md) | [紙の家具工房](skills/afterbloom-paper-furniture/guide.ja.md) |
| --- | --- |
| ![紙の地球](skills/afterbloom-paper-earth/proof/Earth.png) | ![紙の家具工房](skills/afterbloom-paper-furniture/references/images/quilt.gif) |

[地球から川への映像](preview/Earth.mp4) · [机のブラインド比較](docs/field-test/README.md) · [Atlantic.glb](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/skills/afterbloom-paper-earth/model/Atlantic.glb)

従来版のフォルダーで `python3 -B scripts/terrain.py --out ../atlas --download --earth` を実行すると大西洋から飛び立ちます。Z で表示を切り替えます。地球工房はオフラインでも使えます。家具の制作には `$afterbloom-paper-furniture` を使います。

## Paper Town を遊ぶ

**Godot 4.7.2** の Forward+ で `examples/PaperTown/godot/project.godot` を開き、**F5** を押します。テクスチャは同梱されているので、エージェントやプラグイン、追加パックなしでオフラインで遊べます。リポジトリまたはキットのルートから次のコマンドでも起動できます。

```sh
godot --headless --path examples/PaperTown/godot --import
godot --path examples/PaperTown/godot
```

**Cottage** で 2 軒の家を建て、**Road** で 10 マス以内の道を敷いて、5 軒すべてを金色の広場につなぎます。斜めに接するだけではつながりません。**G** で屋根の下の道を表示し、**Z** で取り消し、**L** で光を切り替えます。[最初の 4 マスの例](examples/PaperTown/proof/route.png)と[操作ガイド](examples/PaperTown/README.md)もご覧ください。

| 建設前の昼景 | 道がつながった後の夜景 |
| --- | --- |
| ![建設前の昼景](examples/PaperTown/proof/start.png) | ![道がつながった後の夜景](examples/PaperTown/proof/night.png) |

## 4 方向からフィヨルドを造形する

従来の地形アトラスにもフィヨルドの滝が収録されています。[自然の絶景ワークショップ](skills/afterbloom-paper-wonders/README.md)では、レシピから地形を描き直し、2 種類の稜線を比較して、高さマップと滝の始点・着水点の座標を書き出せます。Python、Pillow、Lua 5.4、Godot 4.7.2 があれば、アトラス全体を入手せずにオフラインで試せます。単独で導入する場合は、共有ソースを含む個別 ZIP を展開してください。

![4 方向からフィヨルドを造形する](skills/afterbloom-paper-wonders/saddle.png)

## テーマを選ぶ

**一括**の [Afterbloom-Paper-Kit.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/Afterbloom-Paper-Kit.zip) には、独立した 8 つのスキルフォルダーと Paper Town が 1 部入っています。**プレイのみ**なら [PaperTown.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/PaperTown.zip) を選びます。**テーマ別**に、次のガイドを読むか、個別の ZIP を展開することもできます。

| ガイド | オフラインでできること | 個別 ZIP |
| --- | --- | --- |
| [紙の地球](skills/afterbloom-paper-earth/guide.ja.md) | 大西洋を選択して移動し、GLB を書き出します。 | [afterbloom-paper-earth.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/afterbloom-paper-earth.zip) |
| [紙の家具工房](skills/afterbloom-paper-furniture/guide.ja.md) | 家具1点を設計し、4方向で動きを確認します。 | [afterbloom-paper-furniture.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/afterbloom-paper-furniture.zip) |
| [アートとモデル](skills/afterbloom-paper-art/README.md) | 家のレイヤーを編集し、色、法線、発光の画像を合わせます。 | [afterbloom-paper-art.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/afterbloom-paper-art.zip) |
| [地形と描画](skills/afterbloom-paper-terrain/README.md) | 連続した川岸、対応する 5 枚の画像と 5 つのシェーダーを調べます。 | [afterbloom-paper-terrain.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/afterbloom-paper-terrain.zip) |
| [自然の絶景](skills/afterbloom-paper-wonders/README.md) | 片側の尾根を低くし、水流の幅を変えて水面の反射を確かめます。 | [afterbloom-paper-wonders.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/afterbloom-paper-wonders.zip) |
| [UI と操作感](skills/afterbloom-paper-ui/README.md) | ビットマップ文字の間隔、ツールの状態、時計の逆再生を確認します。 | [afterbloom-paper-ui.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/afterbloom-paper-ui.zip) |
| [建設の手順](skills/afterbloom-paper-construction/README.md) | 敷地を判定し、道がつながらない原因を調べ、編集を取り消します。 | [afterbloom-paper-construction.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/afterbloom-paper-construction.zip) |
| [音楽制作](skills/afterbloom-paper-music/README.md) | オリジナルのループ曲の依頼文とクロスフェードを設計します。文章のみです。 | [afterbloom-paper-music.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/afterbloom-paper-music.zip) |

[10 個の ZIP のチェックサム](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/SHA256SUMS) / [v1.4.0](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/blob/main/CHANGELOG.md)

## Codex にインストールする

`skills/` から必要なフォルダーを選び、個人用の `~/.agents/skills/` またはプロジェクト内の `.agents/skills/` にコピーします。個別 ZIP は展開直後のフォルダーをそのまま使います。各フォルダーの直下に `SKILL.md` があることを確認してください。すでに `~/.codex/skills/` を読み込む環境ではそちらを利用し、二重に配置しないでください。新しいセッションで次の依頼を試せます。

> `$afterbloom-paper-art` で 2 × 2 マスのパン屋を設計してください。2 倍表示で入口が見え、夜にどの窓が光るか分かるようにしてください。

新しい2工房の導入手順は4言語に対応します。詳細な技術資料とゲーム画面は英語です。

## クリックから描画まで

トレイでツールを選ぶと、ポインター位置がマスに変換されます。盤面が敷地全体と道の接続を判定し、描画側がモデル、影、明かり、水面の反射を更新します。同じ位置の[プレビュー](examples/PaperTown/proof/placement.png)、[配置後](examples/PaperTown/proof/placed.png)、[取り消し後](examples/PaperTown/proof/undo.png)を比較できます。

[アートの再生成](examples/PaperTown/BUILD.md) / [ファイルの出典](examples/PaperTown/SOURCES.md) / [変更点](CHANGELOG.md)

## 配布ファイルの作成と検証

リポジトリのルートで Python 3.10 以降を使います。パッケージの作成と検証には標準ライブラリのみを使います。

```sh
python3 -B tools/package.py
python3 -B tools/check_packages.py dist --legacy
```

Linux で編集可能な原稿 14 点と画像 28 枚を再生成し、ヘッドレステスト 283 件が通りました。同じソフトウェア Vulkan ドライバーで撮影した 11 枚の画像がバイト単位で一致しました。実機 GPU の性能と Aseprite 本体は未検証です。 [検証手順と制約](docs/verification.md)

## v1.1.0 をお使いの方へ

既存の `afterbloom-paper-diorama` はそのまま使えます。従来の 4 言語版は ID が共通なので、1 つだけ導入してください。川岸の作例、地形アトラス、Tidepost は Godot 4.8 向けです。別配布の Terrain-Data は地形アトラスにのみ必要です。Terrain-Art は任意です。

[従来の日本語版 ZIP](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/releases/download/v1.4.0/afterbloom-paper-diorama-ja.zip) / [地形アトラス](skills/afterbloom-paper-diorama/references/terrain.ja.md) / [Tidepost](examples/Tidepost/README.ja.md) / [車両と歩行者](preview/study.mp4)

川岸の絵、アトラスの技法、家のモデル、シェーダーは従来の制作手法を受け継いでいます。Paper Town は独自ルールの小さな建設パズルです。本編のシミュレーション、非公開マップ、サウンドトラック、新しい試作版は含みません。[対象コードは MIT](docs/verification.md#licenses)、指定のアートと映像は [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) です。Banana / Afterbloom Project のクレジットと変更内容を明記してください。
