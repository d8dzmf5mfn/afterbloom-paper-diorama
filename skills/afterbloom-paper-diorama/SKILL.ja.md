---
name: afterbloom-paper-diorama
description: Afterbloom 旧版の 2D 紙模型風ジオラマ、96色の等角ドット絵、車両と住民の動き、Godot 描画、付属の作例を再現・拡張・講評するときに使う。現行の 3D 版、Blender、一般的なゲーム開発は対象外。 2D 地形、滝、4方向のカメラ. 紙の地球
---

# Afterbloom ペーパージオラマ

従来版のフォルダーで `python3 -B scripts/terrain.py --out ../atlas --download --earth` を実行すると大西洋から飛び立ちます。Z で表示を切り替えます。地球工房はオフラインでも使えます。家具の制作には `$afterbloom-paper-furniture` を使います。

[2D 地形ガイド](references/terrain.ja.md)で大西洋の地形、山脈、谷、峡谷、滝、河川を4方向から確認できます。

旧版の表現を指定されたときに使う。原本を比較用に残して複製で作業する。3D 版と比較する場合は指定された側だけを変更する。

![夕暮れの作例](references/images/study-dusk.png)

## 作例を動かす

スキルのフォルダーで次のコマンドを実行する。1行目は Python 3.10 以上で整合性を確認し、2行目は新規の作業用フォルダーを作って Godot を起動する。出力先には毎回新しい名前を使う。

```sh
python3 -B scripts/reproduce.py
python3 -B scripts/reproduce.py --out ../paper-view --test --view
```

**M** で住民と乗り物を表示する。家6軒、橋と木立を固定カメラで見る作例。既製の画像で遊ぶには原作ゲーム、Aseprite、プラグイン、ネット接続は不要。素材を一から生成する場合は[再現手順](references/reproduction.ja.md)を参照。

## 制作の流れ

1. [美術指針](references/taste.ja.md)の近い作例を実寸で見る。最初に読ませる形と、描き込みを抑える面を決める。街を見渡したとき、道をたどって玄関へ、水面をたどって橋の下へ視線が届くか確かめる。
2. [素材制作](references/making.ja.md)に沿って輪郭、敷地、基準点、色の段階、用途を示す細部を決める。Lua、編集可能な原稿、各種マップを一緒に保つ。
3. [描画処理](references/rendering.ja.md)に沿って絵、影、時間をそろえる。[動き](references/motion.ja.md)と[操作・検証](references/play.ja.md)も参照する。
4. 新しい輪郭、時代、植生、材質、UI、動きの系列はまず**代表例を1点**見せる。差し替え時は同条件の比較を添える。承認後に展開し、既存の承認は対象範囲内だけで使う。同梱例はそのまま再生できる。
5. 流用と新作、素材検査、自動テスト、実機画像、動きの目視、性能測定を区別し、未確認事項も伝える。美術の合否は画面を見て判断する。公開物に個人のパス、アカウント、ログ、セーブを入れない。

依頼例「`$afterbloom-paper-diorama` で第II時代の川沿いのパン屋を1軒。街の倍率で窯と搬入口が分かるように」
