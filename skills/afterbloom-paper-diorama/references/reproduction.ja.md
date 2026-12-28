# 再現と検証

展開後、`SKILL.md` のあるフォルダーで実行する。Codex で使うなら `afterbloom-paper-diorama` フォルダーを丸ごと `~/.codex/skills/` に置き、新しいセッションで `$afterbloom-paper-diorama` を指定する。コマンドは単独でも使える。

| 目的 | コマンド |
| --- | --- |
| 配布ファイルを照合 | `python3 -B scripts/reproduce.py` |
| 画素の規則を検査 | `python3 -B scripts/reproduce.py --lint` |
| 作業用コピーだけ作る | `python3 -B scripts/reproduce.py --out ../paper-copy` |
| 既存の絵を表示 | `python3 -B scripts/reproduce.py --out ../paper-view --test --view` |
| 絵と原稿を再生成 | `python3 -B scripts/reproduce.py --out ../paper-art --rebuild` |
| 画面なしで検証 | `python3 -B scripts/reproduce.py --out ../paper-test --test` |

以下は全素材を生成し、クラスを読み込み、テストしてから実機ウィンドウで3枚撮影する手順。

```sh
python3 -B scripts/reproduce.py --out ../paper-proof --rebuild --lint --test --capture
```

Python 3.10 以上が必要。確認した環境は macOS、Python 3.13.5、Pillow 12.1.0、Aseprite 1.3.18.6-dev、Godot 4.8 stable の Forward+ と Metal。他の環境では改めて確認する。Windows では `py -3` も使える。画素検査と異なる PNG 符号化の比較には Pillow が必要。仮想環境で `python3 -m pip install Pillow==12.1.0` を実行できる。実行ファイルが見つからなければ `--godot`、`--aseprite` にパスを指定するか、環境変数 `GODOT`、`ASEPRITE` を設定する。各ツールは別途用意する。

## 結果の見方

- `SHA256SUMS` にある配布ファイルを検証する。出力先はスキル外の未作成フォルダーを指定。再生成時には見本の PNG をコピーしない。PNG 120枚、編集用原稿41点が基準。基準環境では PNG が全てバイト単位で一致した。符号化が異なるときは寸法と全 RGBA 画素の一致が必要。原稿は名前、ヘッダー、フレーム数、レイヤー構造を調べる。
- `Bank checks: 3489 passed, 0 failed` と `Motion: 281 samples, 0 failures` を確認。4方向の逆投影、乾いた地盤、橋の位置、時代、光、風、解放後のノードを検査する。終了値がゼロでもスクリプトやシェーダーのエラー、検査の省略、集計の欠落は失敗。
- 新しい `godot/` の画像を[昼](images/study-day.png)、[夕暮れ](images/study-dusk.png)、[夜](images/study-night.png)と比べる。第I時代、静止、時刻ゼロ、1280 × 720、2倍。自動検査は寸法と3枚が異なることを確認する。GPU 等による見え方の差は目で判断する。
- `godot/project.godot` を開くか `godot --path ../paper-proof/godot` を実行。**L** で光、**1〜5** で時代、**M** で[動き](motion.ja.md)、**スペース**で停止。第I時代は2種類の間取りを混ぜ、以後は両地方の第2案を使う。

`aseprite/palettes/` と `aseprite/scripts_iso/` に色と生成器があり、原稿は `aseprite/iso/` にできる。画像は `godot/assets/iso/`、制御と検査は `godot/bank.gd` と `godot/checks.gd`、5本のシェーダーと投影は `godot/shaders/iso/` と `godot/scripts/iso/` にある。

照合失敗時は再展開する。手動テストはインポート後に行う。画面がなければ `--capture` と `--view` を省く。制限下の macOS で証明書照会やユーザーディレクトリ作成に失敗したら、通常のデスクトップで別の出力先を使う。証明書の変更は不要。

作例は旧来の 14 × 14 の島、後期の家屋や木、専用制御を組み合わせた固定視点の教材。反射は簡略化している。都市経済、セーブ、音声、天候一式、都市 UI は含まない。
