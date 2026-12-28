[English](README.md) · **日本語** · [한국어](README.ko.md) · [简体中文](README.zh-CN.md)

# Tidepost — 北の砂嘴

![夕暮れ](proof/dusk.png)

[16秒の映像](proof/Tidepost.mp4) · [昼](proof/day.png) · [夜](proof/night.png)

灯台の緑の扉から出た灯台守が、曲がり道を歩いて東の船着き場へ向かう。外輪が止まるのを待ち、灯台に戻る。船は片道6秒、両岸で2秒ずつ停泊する。

## 起動

このフォルダーで Godot 4.8、Forward+、1280 × 720 を使う。テクスチャは同梱済み。

```sh
godot --headless --path godot --import
godot --path godot
```

スペースで風、水、光、交通を止める。L で夕、夜、昼を切り替え、R で冒頭に戻る。

## 再現と編集

```sh
godot --headless --path godot --script res://checks.gd
godot --path godot -- --proof
godot --path godot -- --sequence
ffmpeg -framerate 24 -i proof/frame_%03d.png -an -map_metadata -1 -c:v libx264 -crf 12 -pix_fmt yuv420p -movflags +faststart proof/replay.mp4
```

385時点で4,389項目が合格。7枚のうち昼・夕・夜は3.15秒、出発、接近、東岸、帰路は0、4.75、6.5、10.25秒。連番は384枚で、`--from=154` のように開始フレームを追加できる。録画用フレームレートであり、実行性能は未測定。

原稿19点は `aseprite/iso/` にある。Aseprite を PATH に追加するか `ASEPRITE` を設定。コピーで `python3 -B rebuild.py` と `python3 -B check_art.py` を実行する。原稿と PNG は上書きされる。Aseprite 1.3.18.6-dev と Pillow 12.1.0 で確認。実行用テクスチャ61枚のうち60枚はスキルの画素検査を通し、水深データを別途検証した。

| 対象 | 生成器 | 基準 |
| --- | --- | --- |
| 灯台 | `build_light.lua` | 80 × 140、軸 (40,120) |
| 外輪船 | `build_packet.lua` | 80 × 56 を8コマ、軸 (40,43)、距離に応じて外輪を回す |
| 桟橋 | `build_pier.lua` | 96 × 84、局所軸 (18,30)、手前の手すりは別 |
| 入り江 | `build_spit.lua` | 15 × 15 マス、512 × 320、中心 (256,144) |

地形、灯台、船、桟橋、経路、信号は新作。パレット、描画ライブラリ、3軒、10種の木、歩行、5本のシェーダーはスキルから流用。桟橋は水際を分割して反射させ、灯台の光には強弱のある2回の明滅を加えた。他の反射は縦に縮めた投影。固定視点で音声、経路探索、経済は含まない。
