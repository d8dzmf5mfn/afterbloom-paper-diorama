---
name: afterbloom-paper-diorama
description: Afterbloom 초기 2D 종이 디오라마, 96색 등각 픽셀 아트, 차량과 주민 애니메이션, Godot 렌더링 또는 동봉 예제를 재현하거나 확장하고 검토할 때 사용한다. 현재 3D 방향, Blender, 일반 게임 개발은 대상에서 제외한다. 2D 지형, 폭포와 네 방향 카메라. 종이 지구
---

# Afterbloom 종이 디오라마

기존 스킬 폴더에서 `python3 -B scripts/terrain.py --out ../atlas --download --earth`로 대서양 지도와 연결합니다. Z로 화면을 바꿉니다. 지구 공방은 오프라인에서도 작동합니다. 가구 제작에는 `$afterbloom-paper-furniture`를 사용하세요.

[2D 지형 안내서](references/terrain.ko.md)에서 대서양의 산맥, 골짜기, 협곡, 폭포와 강 유역을 네 방향으로 살펴볼 수 있습니다.

이전 미술 양식을 요청받았을 때 사용한다. 비교할 원본을 남기고 복사본에서 작업한다. 3D 버전과 비교할 때는 요청받은 쪽만 수정한다.

![해 질 무렵의 예제](references/images/study-dusk.png)

## 예제 실행

스킬 폴더에서 다음 명령을 실행한다. 첫 줄은 Python 3.10 이상으로 파일을 검증한다. 둘째 줄은 프로젝트를 복사하고 Godot에서 연다. 매번 새 출력 폴더를 지정한다.

```sh
python3 -B scripts/reproduce.py
python3 -B scripts/reproduce.py --out ../paper-view --test --view
```

**M**을 누르면 차량과 주민이 나타난다. 집 여섯 채와 다리, 숲을 고정 카메라로 보는 예제다. 동봉된 그림으로 실행할 때는 원작 게임, Aseprite, 플러그인이나 인터넷이 필요 없다. 전체 빌드는 [재현 절차](references/reproduction.ko.md)를 참조한다.

## 제작 순서

1. [미술 지침](references/taste.ko.md)에서 가장 가까운 예시를 실제 픽셀 크기로 본다. 무엇이 먼저 눈에 들어와야 하고 어디를 비워야 하는지 정한다. 마을 배율에서 길을 따라 현관까지, 강을 따라 다리 아래까지 눈길이 이어져야 한다.
2. [소재 제작](references/making.ko.md)에 따라 윤곽, 부지, 기준점, 색 단계, 용도를 보여 주는 단서를 정한다. Lua 원본과 편집 가능한 레이어, 각종 맵을 함께 보관한다.
3. [렌더링](references/rendering.ko.md)에서 픽셀 격자와 그림자, 시간을 맞춘다. [애니메이션](references/motion.ko.md)과 [조작 및 검토](references/play.ko.md)도 확인한다.
4. 새로운 실루엣, 시대, 생물군계, 재질, UI나 동작 묶음을 만들기 전에 **대표 예시 하나**를 보여 준다. 교체 작업은 같은 조건에서 전후를 비교한다. 승인된 범위에서만 확대 적용한다. 제공된 예제는 바로 재생할 수 있다.
5. 재사용한 것과 새로 만든 것, 소재 검사, 자동 테스트, 실제 화면, 동작 검토와 성능 측정을 나누어 보고한다. 확인하지 못한 부분도 밝힌다. 미술 평가는 눈으로 진행한다. 공유본에서 개인 경로, 계정, 로그와 저장 파일을 제외한다.

요청 예시 “`$afterbloom-paper-diorama`로 시대 II의 강가 빵집 한 채를 그려 주세요. 마을 배율에서 화덕과 물품 반입구가 읽히게 해 주세요.”
