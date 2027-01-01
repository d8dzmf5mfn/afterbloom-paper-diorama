# ドット絵の家具工房

[家具の寸法](references/images/scale.png)と[引き出しの四方向](references/images/drawer.png)を見る。一つの形を4方向に回す。床1マスは20単位。横を s、手前を f、高さを h とする。回転後の座標 u、v を x = 112 + u − v、y = 104 + (u + v)/2 − h に投影する。

このフォルダーで `python3 -B scripts/workbench.py --out ../piece --build` を実行。複製の `design.lua` を編集し、複製先で `aseprite -b --script "$PWD/build.lua"` を実行する。元のフォルダーで `python3 -B scripts/check_piece.py ../piece` として確認する。Python 3.10 以上、Pillow、Lua 対応の Aseprite を使う。原稿だけ見る場合は `--build` を省き、例えば `--piece window` を指定する。

茶卓は高さ22、椅子の座面は約24。座って使う作業面は38〜42を目安にし、膝の空間を高さ29以上、幅約36空ける。深い引き出しは脇に寄せる。`post` は挽物の脚、`boards` は板張り、`crest` は曲線の背板、`tray` は底と側板と取っ手が一緒に動く箱。用途を表す輪郭と使い手の気配が分かる小物を決める。背面も造作を見せ、木目や象嵌を面に定着させる。

茶卓は粗い原画の粒度を保つ。カップの卓上と拡大は同じ40コマを使う。掛け布団は角からめくり、窓は施錠を解いて順に開き、テレビは上昇後に点灯。回転と逆再生で現在のコマを保つ。脚、影、干渉、隠れる面を見て、1点の四方向と動画を見せてから展開する。[部品と動きの仕様](references/furniture.md) · [オフライン表示](gallery.html)

ライセンスの範囲は [README のライセンス欄](README.md#licenses) を参照してください。
