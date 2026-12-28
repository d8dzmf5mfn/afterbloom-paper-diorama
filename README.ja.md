[English](README.md) · **日本語** · [한국어](README.ko.md) · [简体中文](README.zh-CN.md)

# Afterbloom ペーパージオラマ

Godot で 2:1 のアイソメトリックなドット絵を作る Codex スキルです。Aseprite の Lua と96色のパレットで描き、木の葉や水面、影、乗り物、住民に動きを加えます。

**[スキルをダウンロード · 日本語](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/releases/latest/download/afterbloom-paper-diorama-ja.zip)**　[渡し船の映像](examples/Tidepost/proof/Tidepost.mp4)　[乗り物と住民の動き](preview/study.mp4)

![Tidepost — 北の砂嘴](examples/Tidepost/proof/dusk.png)

| [昼](examples/Tidepost/proof/day.png) | [夜](examples/Tidepost/proof/night.png) |
| --- | --- |
| ![昼](examples/Tidepost/proof/day.png) | ![夜](examples/Tidepost/proof/night.png) |

## 使い方

使いたい言語の ZIP を展開し、`afterbloom-paper-diorama` フォルダーごと `~/.codex/skills/` に入れ、新しいセッションを開きます。4言語ともスキル ID は共通なので、インストールするのは1言語だけにしてください。

> `$afterbloom-paper-diorama` で川沿いのパン屋を1軒描いてください。街を見渡す倍率で、窯と搬入口の位置が分かるようにしてください。

Codex がなくても試せます。Python 3.10 以上と Godot 4.8 を用意し、展開したスキルのフォルダーで実行します。**M** で住民と乗り物、**L** で光、**1〜5** で時代を切り替えます。**スペース** で一時停止します。

```sh
python3 -B scripts/reproduce.py
python3 -B scripts/reproduce.py --out ../paper-view --test --view
```

PNG 120枚と編集用原稿41点を生成するには、Lua 対応の Aseprite と Pillow も必要です。出力先には新しいフォルダー名を指定します。検証には Aseprite 1.3.18.6-dev と Pillow 12.1.0 を使いました。

```sh
python3 -B scripts/reproduce.py --out ../paper-proof --rebuild --lint --test --capture
```

[美術指針](skills/afterbloom-paper-diorama/references/taste.ja.md) · [素材制作](skills/afterbloom-paper-diorama/references/making.ja.md) · [描画処理](skills/afterbloom-paper-diorama/references/rendering.ja.md) · [アニメーション](skills/afterbloom-paper-diorama/references/motion.ja.md) · [操作と講評](skills/afterbloom-paper-diorama/references/play.ja.md) · [再現手順](skills/afterbloom-paper-diorama/references/reproduction.ja.md)

## [2D 地形アトラス](skills/afterbloom-paper-diorama/references/terrain.ja.md)

全言語版に地形エンジンを収録しました。共通データを一度ダウンロードするか、展開したスキル内で次のコマンドを実行してください。編集用原稿は任意です。

[共通地形データ · 413 MB](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/releases/download/v1.1.0/Terrain-Data.zip) · [編集用地形素材 · 239 MB](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/releases/download/v1.1.0/Terrain-Art.zip)

```sh
python3 -B scripts/terrain.py --out ../atlas --download --view
```

従来の川辺の作例は固定視点です。地形ビューアは4方向に回転できます。 左右キーで場所を変更。左ドラッグで移動、右クリックで90度回転、Alt と右クリックで逆回転。中央ボタンのドラッグでも回転できます。ホイールで1〜4倍、Home で中央に戻り、L で光、W で冬、スペースで停止。クリックでマスを調べ、水面に波紋を出せます。

## [Tidepost — 北の砂嘴](examples/Tidepost/README.ja.md)

[Tidepost と比較ビューアをダウンロード](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/releases/latest/download/Tidepost.zip)。展開後に `comparison/index.html` を開くと、二つの場面を同じ倍率で比べられます。

別のエージェントがこのスキルを使い、島、灯台、桟橋、外輪船を描きました。家屋、木、住民の歩行、描画の仕組みは同梱のものです。固定カメラで船の往復を16秒間収めました。編集可能な原稿は19点です。次のコマンドはリポジトリのルートで実行します。

```sh
godot --headless --path examples/Tidepost/godot --import
godot --path examples/Tidepost/godot
```

## 4言語の配布版を作る

Python の標準ライブラリだけで、4言語のスキル ZIP、Tidepost.zip と SHA-256 チェックサムを `dist/` に出力します。スキルの説明、制作ガイド、表示名を翻訳しました。コード、コンソール出力、画像は各言語で共通です。

```sh
python3 -B tools/package.py
```
