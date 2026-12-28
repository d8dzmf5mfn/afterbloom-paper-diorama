[English](README.md) · [日本語](README.ja.md) · **한국어** · [简体中文](README.zh-CN.md)

# Afterbloom 종이 디오라마

Godot에서 2:1 등각 투영 픽셀 장면을 만드는 Codex 스킬입니다. Aseprite Lua와 96색 팔레트로 그림을 그리고 나뭇잎, 물결, 그림자, 차량과 주민에 움직임을 더합니다.

**[스킬 다운로드 · 한국어](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/releases/latest/download/afterbloom-paper-diorama-ko.zip)**　[나룻배 영상](examples/Tidepost/proof/Tidepost.mp4)　[차량과 주민 동작 영상](preview/study.mp4)

![Tidepost — 북쪽 모래톱](examples/Tidepost/proof/dusk.png)

| [낮](examples/Tidepost/proof/day.png) | [밤](examples/Tidepost/proof/night.png) |
| --- | --- |
| ![낮](examples/Tidepost/proof/day.png) | ![밤](examples/Tidepost/proof/night.png) |

## 스킬 사용법

원하는 언어의 ZIP을 풀고 `afterbloom-paper-diorama` 폴더 전체를 `~/.codex/skills/` 아래에 놓은 뒤 새 세션을 엽니다. 네 언어판은 스킬 ID가 같으므로 하나만 설치하세요.

> `$afterbloom-paper-diorama`로 강가의 빵집 한 채를 그려 주세요. 마을 전체를 보는 배율에서도 화덕과 물품 반입구가 보이게 해 주세요.

Codex 없이도 예제를 실행할 수 있습니다. Python 3.10 이상과 Godot 4.8을 준비하고 압축을 푼 스킬 폴더에서 실행하세요. **M**은 주민과 차량, **L**은 조명, **1~5**는 시대 전환, **스페이스**는 일시 정지입니다.

```sh
python3 -B scripts/reproduce.py
python3 -B scripts/reproduce.py --out ../paper-view --test --view
```

PNG 120개와 편집용 원본 41개를 다시 만들려면 Lua를 지원하는 Aseprite와 Pillow도 필요합니다. 출력 폴더는 새 이름으로 지정합니다. 검증에는 Aseprite 1.3.18.6-dev와 Pillow 12.1.0을 썼습니다.

```sh
python3 -B scripts/reproduce.py --out ../paper-proof --rebuild --lint --test --capture
```

[미술 지침](skills/afterbloom-paper-diorama/references/taste.ko.md) · [소재 제작](skills/afterbloom-paper-diorama/references/making.ko.md) · [렌더링](skills/afterbloom-paper-diorama/references/rendering.ko.md) · [애니메이션](skills/afterbloom-paper-diorama/references/motion.ko.md) · [조작과 검토](skills/afterbloom-paper-diorama/references/play.ko.md) · [재현 절차](skills/afterbloom-paper-diorama/references/reproduction.ko.md)

## [2D 지형 지도](skills/afterbloom-paper-diorama/references/terrain.ko.md)

모든 언어판에 지형 엔진이 들어 있습니다. 공통 데이터를 한 번 받거나 압축을 푼 스킬 폴더에서 다음 명령을 실행하세요. 편집용 원본은 선택 사항입니다.

[공통 지형 데이터 · 413 MB](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/releases/download/v1.1.0/Terrain-Data.zip) · [편집용 지형 원본 · 239 MB](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/releases/download/v1.1.0/Terrain-Art.zip)

```sh
python3 -B scripts/terrain.py --out ../atlas --download --view
```

기존 강변 예제는 고정 시점입니다. 별도의 지형 뷰어에서는 네 방향으로 돌려 볼 수 있습니다. 좌우 방향키로 장소를 바꿉니다. 왼쪽 드래그로 이동하고 오른쪽 클릭으로 90도 회전합니다. Alt와 오른쪽 클릭은 역회전이며 가운데 버튼 드래그도 가능합니다. 휠은 1~4배, Home은 중심 복귀, L은 빛, W는 겨울, 스페이스는 정지입니다. 클릭하면 칸을 확인하거나 물결을 만들 수 있습니다.

## [Tidepost — 북쪽 모래톱](examples/Tidepost/README.ko.md)

[Tidepost와 오프라인 비교 도구 다운로드](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/releases/latest/download/Tidepost.zip). 압축을 풀고 `comparison/index.html`을 열면 두 장면을 같은 배율로 비교할 수 있습니다.

독립된 에이전트가 이 스킬로 섬과 등대, 부두, 외륜선을 그렸습니다. 집, 나무, 주민 보행 동작과 렌더링 도구는 스킬에 포함된 것을 사용했습니다. 고정 카메라로 왕복 16초를 담았으며 편집 가능한 원본 19개를 제공합니다. 다음 명령은 저장소 최상위 폴더에서 실행하세요.

```sh
godot --headless --path examples/Tidepost/godot --import
godot --path examples/Tidepost/godot
```

## 4개 언어판 빌드

Python 표준 라이브러리만으로 `dist/`에 언어별 스킬 ZIP 네 개, Tidepost.zip과 SHA-256 체크섬을 만듭니다. 스킬 지침과 제작 안내서, 표시 이름은 번역했으며 코드와 콘솔 메시지, 그림은 공통입니다.

```sh
python3 -B tools/package.py
```
