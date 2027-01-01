[English](README.md) / [日本語](README.ja.md) / **한국어** / [简体中文](README.zh-CN.md)

# Afterbloom Paper Diorama

Godot에서 작은 아이소메트릭 마을을 만들어 보세요. 집 한 채를 그리고 풀밭에 물길을 낸 뒤 길을 이으면, 해 질 무렵 창문에 불이 켜집니다. 여덟 가지 독립 스킬로 첫 픽셀부터 직접 조작할 수 있는 장면까지 만들어 볼 수 있습니다.

이 작업에는 시간이 많이 듭니다. 마음에 드시면 ⭐를 남겨 주시면 감사하겠습니다.

**[통합 키트 다운로드](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/Afterbloom-Paper-Kit.zip)**　/　[19초 플레이 영상](examples/PaperTown/proof/PaperTown.mp4)　/　[스킬 여덟 개 둘러보기](docs/kit/README.md)　/　[기존 v1.1.0 버전](docs/classic/README.md)

![해 질 무렵 시냇가의 다섯 집이 중앙 광장으로 이어진 Paper Town](examples/PaperTown/proof/dusk.png)

## [종이 지구](skills/afterbloom-paper-earth/guide.ko.md) / [픽셀 가구 공방](skills/afterbloom-paper-furniture/guide.ko.md)

[지구 모델](skills/afterbloom-paper-earth/model/Atlantic.glb)과 게임의 대서양을 보여 주는 반구 카메라를 제공합니다. 가구 공방에는 예시 여섯 점과 편집용 원본 24개, Aseprite Lua 제작 도구가 들어 있습니다.

| [종이 지구](skills/afterbloom-paper-earth/guide.ko.md) | [픽셀 가구 공방](skills/afterbloom-paper-furniture/guide.ko.md) |
| --- | --- |
| ![종이 지구](skills/afterbloom-paper-earth/proof/Earth.png) | ![픽셀 가구 공방](skills/afterbloom-paper-furniture/references/images/quilt.gif) |

[지구에서 강으로 내려가는 영상](preview/Earth.mp4) · [책상 블라인드 비교](docs/field-test/README.md) · [Atlantic.glb](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/skills/afterbloom-paper-earth/model/Atlantic.glb)

기존 스킬 폴더에서 `python3 -B scripts/terrain.py --out ../atlas --download --earth`로 대서양 지도와 연결합니다. Z로 화면을 바꿉니다. 지구 공방은 오프라인에서도 작동합니다. 가구 제작에는 `$afterbloom-paper-furniture`를 사용하세요.

## Paper Town 플레이하기

**Godot 4.7.2**의 Forward+에서 `examples/PaperTown/godot/project.godot`를 열고 **F5**를 누르세요. 텍스처가 포함되어 있어 에이전트, 플러그인, 추가 팩 없이 오프라인으로 플레이할 수 있습니다. 저장소나 통합 키트의 최상위 폴더에서 다음 명령을 실행해도 됩니다.

```sh
godot --headless --path examples/PaperTown/godot --import
godot --path examples/PaperTown/godot
```

**Cottage**로 집 두 채를 더 짓고 **Road**로 길을 최대 열 칸 놓아 다섯 집을 금색 광장에 연결하세요. 대각선으로 맞닿으면 연결되지 않습니다. **G**로 지붕 아래의 길을 보고 **Z**로 실행을 취소하고 **L**로 조명을 바꿀 수 있습니다. [처음 네 칸을 놓은 모습](examples/PaperTown/proof/route.png)과 [조작 안내](examples/PaperTown/README.md)를 확인해 보세요.

| 건설 전의 낮 | 길을 완성한 뒤의 밤 |
| --- | --- |
| ![건설 전의 낮](examples/PaperTown/proof/start.png) | ![길을 완성한 뒤의 밤](examples/PaperTown/proof/night.png) |

## 네 방향에서 피오르 지형 만들기

기존 지형 아틀라스에는 피오르 폭포가 들어 있습니다. [자연경관 워크숍](skills/afterbloom-paper-wonders/README.md)에서는 설정에 따라 지형을 다시 그려 두 능선을 비교하고 높이 맵과 폭포의 시작점 및 낙수 지점 좌표를 내보낼 수 있습니다. Python, Pillow, Lua 5.4, Godot 4.7.2를 설치하면 전체 아틀라스 없이 오프라인에서 실행할 수 있습니다. 개별 설치 시 공유 소스가 포함된 워크숍 ZIP을 풀어 사용하세요.

![네 방향에서 피오르 지형 만들기](skills/afterbloom-paper-wonders/saddle.png)

## 주제 선택하기

**통합 키트** [Afterbloom-Paper-Kit.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/Afterbloom-Paper-Kit.zip)에는 독립된 스킬 폴더 여덟 개와 Paper Town 한 부가 들어 있습니다. **플레이만** 하려면 [PaperTown.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/PaperTown.zip)을 선택하세요. **한 가지 주제**만 필요하면 아래 안내를 보거나 해당 ZIP을 풀면 됩니다.

| 안내 | 오프라인으로 해 볼 일 | 개별 ZIP |
| --- | --- | --- |
| [종이 지구](skills/afterbloom-paper-earth/guide.ko.md) | 대서양 지구본에서 육지를 선택하고 GLB를 내보냅니다. | [afterbloom-paper-earth.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/afterbloom-paper-earth.zip) |
| [픽셀 가구 공방](skills/afterbloom-paper-furniture/guide.ko.md) | 가구 한 점을 설계하고 네 방향에서 움직임을 확인합니다. | [afterbloom-paper-furniture.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/afterbloom-paper-furniture.zip) |
| [아트와 모델](skills/afterbloom-paper-art/README.md) | 집의 레이어를 편집하고 색상, 노멀, 발광 맵을 맞춥니다. | [afterbloom-paper-art.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/afterbloom-paper-art.zip) |
| [지형과 렌더링](skills/afterbloom-paper-terrain/README.md) | 연속된 강둑, 같은 좌표에 맞춘 이미지 다섯 장, 셰이더 다섯 개를 살펴봅니다. | [afterbloom-paper-terrain.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/afterbloom-paper-terrain.zip) |
| [자연경관](skills/afterbloom-paper-wonders/README.md) | 한쪽 능선을 낮추고 물줄기 폭을 바꿔 수면에 비친 모습을 살펴봅니다. | [afterbloom-paper-wonders.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/afterbloom-paper-wonders.zip) |
| [UI와 상호작용](skills/afterbloom-paper-ui/README.md) | 비트맵 글자 간격, 도구 선택 상태, 시계 애니메이션의 방향 전환을 확인합니다. | [afterbloom-paper-ui.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/afterbloom-paper-ui.zip) |
| [건설 과정](skills/afterbloom-paper-construction/README.md) | 부지를 검사하고 끊긴 길의 원인을 찾아 편집을 되돌립니다. | [afterbloom-paper-construction.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/afterbloom-paper-construction.zip) |
| [음악 제작](skills/afterbloom-paper-music/README.md) | 창작 루프의 제작 요청서와 크로스페이드 계획을 작성합니다. 텍스트만 제공합니다. | [afterbloom-paper-music.zip](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/afterbloom-paper-music.zip) |

[ZIP 10개의 체크섬](https://raw.githubusercontent.com/d8dzmf5mfn/afterbloom-paper-diorama/main/downloads/v1.4.0/SHA256SUMS) / [v1.4.0](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/blob/main/CHANGELOG.md)

## Codex에 설치하기

`skills/`에서 필요한 폴더를 골라 개인용 `~/.agents/skills/` 또는 프로젝트의 `.agents/skills/`로 복사하세요. 개별 ZIP은 압축을 풀면 스킬 폴더가 바로 나옵니다. 각 스킬 폴더 바로 아래에 `SKILL.md`가 있어야 합니다. 이미 `~/.codex/skills/`를 읽는 환경이라면 그 위치를 사용하고 중복 설치는 피하세요. 새 세션을 시작해 다음과 같이 요청해 보세요.

> `$afterbloom-paper-art`로 2 × 2칸 부지에 들어갈 빵집을 그려 주세요. 2배 확대에서 정문이 잘 보이고 밤에 어느 창문에 빛이 들어올지 표시해 주세요.

새 공방 두 개의 시작 안내는 네 언어를 지원하며 상세 기술 문서와 게임 UI는 영어입니다.

## 클릭 한 번이 화면에 반영되는 과정

도구를 고르면 포인터 위치가 격자 좌표로 바뀝니다. 보드가 부지 전체를 검사하고 연결된 도로를 갱신한 뒤 렌더러가 모델, 그림자, 조명, 수면 반사를 다시 그립니다. 같은 위치의 [미리 보기](examples/PaperTown/proof/placement.png), [배치 직후](examples/PaperTown/proof/placed.png), [실행 취소 후](examples/PaperTown/proof/undo.png)를 비교해 보세요.

[아트 다시 만들기](examples/PaperTown/BUILD.md) / [파일별 출처](examples/PaperTown/SOURCES.md) / [변경 내역](CHANGELOG.md)

## 배포 파일 만들기와 검증

저장소의 최상위 폴더에서 Python 3.10 이상으로 실행하세요. 패키지 생성과 검증에는 표준 라이브러리만 사용합니다.

```sh
python3 -B tools/package.py
python3 -B tools/check_packages.py dist --legacy
```

Linux에서 편집 가능한 원본 14개와 이미지 28장을 재생성했고 헤드리스 검사 283개를 통과했습니다. 같은 소프트웨어 Vulkan 드라이버에서 캡처한 11장이 바이트 단위로 일치했습니다. 실제 GPU 성능과 Aseprite 앱은 검증하지 않았습니다. [검증 절차와 한계](docs/verification.md)

## 이미 v1.1.0을 사용하고 있다면

기존 `afterbloom-paper-diorama`를 그대로 사용하세요. 기존 네 언어 버전은 ID가 같으므로 하나만 설치합니다. 원래의 강둑 예제, 지형 아틀라스, Tidepost는 Godot 4.8용입니다. 별도 Terrain-Data 파일은 지형 아틀라스에만 필요합니다. Terrain-Art는 선택 사항입니다.

[기존 한국어 ZIP](https://github.com/d8dzmf5mfn/afterbloom-paper-diorama/releases/download/v1.4.0/afterbloom-paper-diorama-ko.zip) / [지형 아틀라스](skills/afterbloom-paper-diorama/references/terrain.ko.md) / [Tidepost](examples/Tidepost/README.ko.md) / [차량과 보행자](preview/study.mp4)

강둑 아트, 아틀라스 기법, 집 모델, 셰이더는 기존 제작 방식에서 가져왔습니다. Paper Town은 독립적인 규칙을 적용한 작은 건설 퍼즐입니다. 본편 시뮬레이션, 비공개 지도, 사운드트랙과 신규 프로토타입은 포함하지 않습니다. [명시된 코드는 MIT](docs/verification.md#licenses), 선택된 아트와 영상은 [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)을 따릅니다. Banana / Afterbloom Project를 표기하고 변경 사항을 밝혀 주세요.
