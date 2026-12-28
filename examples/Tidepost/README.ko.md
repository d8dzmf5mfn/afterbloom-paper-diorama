[English](README.md) · [日本語](README.ja.md) · **한국어** · [简体中文](README.zh-CN.md)

# Tidepost — 북쪽 모래톱

![해 질 무렵](proof/dusk.png)

[16초 영상](proof/Tidepost.mp4) · [낮](proof/day.png) · [밤](proof/night.png)

등대 아래 초록 문에서 나온 등대지기가 굽은 길을 따라 동쪽 부두로 향한다. 외륜이 멎을 때까지 기다렸다가 등대로 돌아간다. 배는 편도 6초가 걸리고 양쪽에서 2초씩 정박한다.

## 실행

이 폴더에서 Godot 4.8, Forward+, 1280 × 720을 사용한다. 텍스처는 동봉되어 있다.

```sh
godot --headless --path godot --import
godot --path godot
```

스페이스는 바람, 물, 빛과 교통을 멈춘다. L은 석양, 밤, 낮을 전환하고 R은 첫 순간으로 돌아간다.

## 재현과 편집

```sh
godot --headless --path godot --script res://checks.gd
godot --path godot -- --proof
godot --path godot -- --sequence
ffmpeg -framerate 24 -i proof/frame_%03d.png -an -map_metadata -1 -c:v libx264 -crf 12 -pix_fmt yuv420p -movflags +faststart proof/replay.mp4
```

385개 시점에서 4,389개 검사를 통과한다. 스틸 일곱 장 중 낮, 석양, 밤은 3.15초이며 서쪽, 접근, 동쪽, 귀환은 0, 4.75, 6.5, 10.25초다. 연속 그림은 384장이다. `--from=154`처럼 시작 프레임을 덧붙여 재개할 수 있다. 녹화 속도는 실시간 성능 측정값과 다르다.

원본 19개는 `aseprite/iso/`에 있다. PATH에 Aseprite를 추가하거나 `ASEPRITE`를 설정한다. 복사본에서 `python3 -B rebuild.py`와 `python3 -B check_art.py`를 실행한다. 원본과 PNG가 덮어써진다. Aseprite 1.3.18.6-dev와 Pillow 12.1.0으로 검증했다. 실행 텍스처 61개 중 60개는 스킬의 그림 검사를 통과했고 수심 데이터는 따로 확인했다.

| 대상 | 생성기 | 규격 |
| --- | --- | --- |
| 등대 | `build_light.lua` | 80 × 140, 축 (40,120) |
| 외륜선 | `build_packet.lua` | 80 × 56 여덟 자세, 축 (40,43), 거리에 따라 외륜 회전 |
| 부두 | `build_pier.lua` | 96 × 84, 지역 기준점 (18,30), 앞 난간 분리 |
| 만 | `build_spit.lua` | 15 × 15칸, 512 × 320, 중심 (256,144) |

지형과 등대, 배, 부두, 경로, 신호는 새로 만들었다. 팔레트, 그리기 라이브러리, 주택 세 채, 나무 열 종류, 주민 보행과 셰이더 다섯 개는 스킬에서 가져왔다. 부두는 물 경계마다 나눠서 반사하고 등대는 강도가 다른 두 섬광을 보낸다. 다른 반사는 세로로 압축한 투영이다. 고정 카메라이며 소리, 길 찾기, 경제 시스템은 없다.
