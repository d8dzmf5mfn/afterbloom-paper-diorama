# 紙の地球

静止モデルは [Atlantic.glb](model/Atlantic.glb) を開く。テクスチャは内蔵。正面はゲームの大西洋で、測量範囲外は海。雲や標高の凹凸は GLB に含まない。

Python 3.10 以上と Godot 4.8 で `python3 -B scripts/earth.py --out ../orbit --test --view --lang ja` を実行。陸をクリックして接近、ドラッグで傾け、Z で反転、Esc で軌道に戻り、Home でリセット、スペースで天候を止める。オフライン版は固定の地表と動く大気を使う。

旧版スキルのフォルダーで `python3 -B scripts/terrain.py --out ../atlas --site alder --download --earth` を実行すると実際の地形と連動する。384 × 384 の大西洋のみ対応。目印の追加時は同じ投影と逆投影を使い、海、空、裏側を除く。(114,225) と (307,115) を検証に使える。[詳しい説明](README.md)

`--view --pin 114,225` で目印を出します。W で水面の光を切り替え、`--film` で岸と波の違いを検査します。

ライセンスの範囲は [README のライセンス欄](README.md#licenses) を参照してください。
