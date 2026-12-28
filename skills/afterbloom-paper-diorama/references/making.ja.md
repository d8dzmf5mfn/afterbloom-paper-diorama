# 素材の作り方

パン屋なら「玄関と搬入場所が分かるか」を先に決める。敷地、正面、枠、基準点、機械の可動域、時代、土地の建て方を書き出す。隣家と単色の輪郭で比較し、住宅に見えるなら看板を描く前に棟や奥行きを変える。

## 家屋

1. [地域別の家](../assets/aseprite/scripts_iso/build_iso_atlantic_cottages.lua)と[第2案](../assets/aseprite/scripts_iso/architecture/houses.lua)を参照。2 × 2 区画は 80 × 80 の原稿内で局所座標 32 × 32 を占める。中心 (40,58)、手前 (40,74)、北端 (40,42)。縁に1画素空け、高さは足元を保って上へ延ばす。
2. [建築ライブラリ](../assets/aseprite/scripts_iso/iso_bldg_lib.lua)の式は `x=ox+u-v`、`y=oy+floor((u+v)/2)-z`。高さ1で1画素上がる。[面の描画](../assets/aseprite/scripts_iso/architecture/planes.lua)では奥行きに従い、色、法線、光を一緒に書く。
3. 段、戸口、路地、道具、バルコニー、軒の順で場所を取る。[屋根](../assets/aseprite/scripts_iso/architecture/roof.lua)の目地と[造作](../assets/aseprite/scripts_iso/architecture/fittings.lua)のくぼみを見る。手前の手すりは住民より前に描く。
4. 両ライブラリとも96色を名前で引ける。瓦なら `#8C3A28 → #A34730 → #C85F40 → #DF7B57`。瓦の下を最も暗くし、露出した端だけを明るくする。目地の明暗差は玄関より小さくする。
5. `day`、`normal`、`emit` は同寸。法線は +X が右、+Y が上、+Z が手前。輪郭の法線は隣の面から取る。見える窓だけ光らせ、柱がガラスを覆う部分は発光も消す。
6. 非表示の下絵を保つ。[仕上げ](../assets/aseprite/scripts_iso/finish_iso_buildings.lua)は元の家の側棟、庭、ドーマーと橋の両方向の石を整える。毎回下絵からやり直し、加筆の累積を避ける。下絵を変えたら先に再生成する。第2案は独自に仕上げる。

## 木と岸辺

[カエデ](../assets/aseprite/scripts_iso/build_iso_maples.lua)から[骨格](../assets/aseprite/scripts_iso/maples/boughs.lua)、[葉の束](../assets/aseprite/scripts_iso/maples/sprays.lua)、[光点](../assets/aseprite/scripts_iso/maples/accents.lua)、[分割描画](../assets/aseprite/scripts_iso/woodland/paint.lua)をたどる。梢を中心から外す。暗い下面、重なる扇、途切れる明部、つながった葉先の順に描く。ピリオドは下層を残し、数字は色の段階を表す。

カエデの原稿は 448 × 64。64 × 64 の7枠を、奥の枝1、幹0、葉2〜6の順で (32,56) に合わせて重ねる。他の樹種には 48 × 64 の枠もある。[葉先処理](../assets/aseprite/scripts_iso/iso_leaf_tips.lua)で無風の0行、右風の1・2行、左風の3・4行を作る。同じ枠内の横隣の画素を入れ替え、法線と雪にも同じ処理を施す。冬木は奥の枝、幹の順。

枠ごとに5姿勢すべてに共通する不透明画素を取り、全枠分を重ねる。芯は上下左右でつながり、動く外縁は芯に接すること。違う風の行を混ぜたときだけ浮く画素を見つけられる。

[地形](../assets/aseprite/scripts_iso/build_iso_diorama_canvas.lua)は画素中心からマスを逆算する。草地、石灰岩、土層を連続して描く。橋台の下は蛇行を抑え、岸の奥まで河床を延ばす。共通マスクから外枠の線を除く。勾配を決めてから道を描く。回転可能な街には各方向の地形が必要。

## 一案だけ試す

[作業コピー](reproduction.ja.md)のルートで実行する。生成済みのファイルは上書きされるので手直しは退避する。

```sh
aseprite -b --script aseprite/scripts_iso/architecture/houses.lua
godot --headless --path godot --import
godot --headless --path godot --script res://checks.gd
godot --path godot
```

第II時代のアルガルヴェなら `houses.lua` の `elseif E==2 then` 内の `if east then` を探す。玄関、バルコニー、基準点を保ち、瓦の軒の上の正面飾りを変える。この生成器は第2案の全10棟を書き直す。`bldg_return_e2_cottage_algarve` で始まる3枚を確認し、起動後 **2** で別の地方と比較する。カエデだけなら `build_iso_maples.lua` を実行。全順序は[再現スクリプト](../scripts/reproduce.py)の `STAGES` にある。スキルのフォルダーで `python3 -B scripts/check_art.py ../paper-copy/godot/assets/iso` を実行して検査する。基準ハッシュは未変更の見本専用。
