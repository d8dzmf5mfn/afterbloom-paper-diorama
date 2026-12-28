# 소재 제작

빵집이라면 현관과 하역 위치를 알아볼 수 있는지 먼저 묻는다. 부지, 정면, 원화 크기, 기준점, 가동 범위, 시대와 지방의 건축법을 정한다. 이웃과 단색 윤곽을 비교하고 주택처럼 보이면 간판보다 옆채나 벽의 후퇴를 먼저 바꾼다.

## 건물

1. [두 지역의 주택](../assets/aseprite/scripts_iso/build_iso_atlantic_cottages.lua)과 [두 번째 설계](../assets/aseprite/scripts_iso/architecture/houses.lua)를 본다. 2 × 2 부지는 80 × 80 원화에 32 × 32 지역 단위로 들어간다. 중심은 (40,58), 앞 끝은 (40,74), 북쪽은 (40,42)다. 가장자리에 한 픽셀을 두고 높이는 발을 고정한 채 위로 늘린다.
2. [건물 라이브러리](../assets/aseprite/scripts_iso/iso_bldg_lib.lua)의 투영식은 `x=ox+u-v`, `y=oy+floor((u+v)/2)-z`다. 높이 한 단위는 한 픽셀이다. [면 그리기](../assets/aseprite/scripts_iso/architecture/planes.lua)는 깊이에 따라 색, 법선, 빛을 함께 기록한다.
3. 계단과 문, 통로, 도구, 발코니, 처마 순으로 자리를 잡는다. [지붕](../assets/aseprite/scripts_iso/architecture/roof.lua)의 엇갈린 줄과 [부속물](../assets/aseprite/scripts_iso/architecture/fittings.lua)의 들어간 면을 살핀다. 앞 난간이 주민 몸을 가려야 한다.
4. 두 라이브러리에서 96색을 이름으로 가져온다. 기와에는 `#8C3A28 → #A34730 → #C85F40 → #DF7B57`을 써 본다. 기와 밑은 어둡고 돌출된 모서리만 밝다. 모르타르보다 입구의 대비가 강해야 한다.
5. `day`, `normal`, `emit`의 크기를 맞춘다. 법선은 +X 오른쪽, +Y 위, +Z 카메라 쪽이다. 윤곽의 법선은 인접 면에서 가져온다. 드러난 창만 빛나게 하고 유리를 가리는 기둥 아래는 발광도 지운다.
6. 숨긴 원본 레이어를 보존한다. [마무리](../assets/aseprite/scripts_iso/finish_iso_buildings.lua)는 첫 주택의 옆채와 정원, 돌출창 및 다리 두 방향의 석재를 정리한다. 매번 숨긴 밑그림에서 다시 시작한다. 밑그림이 바뀌면 먼저 재생성한다. 두 번째 설계는 자체 마감 단계를 쓴다.

## 나무와 강변

[단풍 생성기](../assets/aseprite/scripts_iso/build_iso_maples.lua)에서 [가지](../assets/aseprite/scripts_iso/maples/boughs.lua), [잎 묶음](../assets/aseprite/scripts_iso/maples/sprays.lua), [강조점](../assets/aseprite/scripts_iso/maples/accents.lua), [칸별 그리기](../assets/aseprite/scripts_iso/woodland/paint.lua)를 따라간다. 나무 끝을 중심에서 비켜 놓고 그늘, 겹친 부채꼴, 끊기는 빛의 능선, 붙어 있는 잎 끝 순으로 그린다. 점은 아래층을 보이고 숫자는 색 단계를 고른다.

단풍 원본은 448 × 64다. 64 × 64 크기의 일곱 칸을 뒤 가지 1, 몸통 0, 잎 2~6 순으로 (32,56)에 포갠다. 48 × 64 칸을 쓰는 수종도 있다. [잎 끝 처리](../assets/aseprite/scripts_iso/iso_leaf_tips.lua)에서 무풍 0행, 오른쪽 1·2행, 왼쪽 3·4행을 만든다. 같은 칸에서 좌우 한 픽셀씩만 교환한다. 법선과 눈 맵에 똑같이 적용한다. 겨울에는 뒤 가지부터 그리고 몸통을 겹친다.

칸마다 다섯 자세에서 공통으로 불투명한 점을 구한 다음 모든 칸의 결과를 합친다. 중심부가 상하좌우로 연결되고 선택적 가장자리 픽셀이 그 중심부에 닿는지 확인한다. 바람 행을 섞을 때만 떨어지는 잎 끝을 찾는 방법이다.

[지형 생성기](../assets/aseprite/scripts_iso/build_iso_diorama_canvas.lua)는 픽셀 중심을 격자 좌표로 되돌린다. 초지, 석회암과 흙 단면을 연속으로 그린다. 교대 밑은 강의 굴곡을 줄이고 강바닥을 물가 아래로 연장한다. 공통 마스크에서 외곽선을 뺀다. 길보다 경사를 먼저 잡는다. 회전하는 게임은 방향별 지형이 필요하다.

## 한 가지 변형 시도

[작업 복사본](reproduction.ko.md)의 루트에서 실행한다. 생성 결과를 덮어쓰므로 수작업은 따로 보관한다.

```sh
aseprite -b --script aseprite/scripts_iso/architecture/houses.lua
godot --headless --path godot --import
godot --headless --path godot --script res://checks.gd
godot --path godot
```

시대 II 알가르브 주택은 `houses.lua`의 `elseif E==2 then` 안에서 `if east then`을 찾는다. 문과 발코니, 기준점을 유지하고 기와 처마 위의 전면 장식을 바꾼다. 생성기는 두 번째 설계 열 채를 모두 다시 쓴다. `bldg_return_e2_cottage_algarve`로 시작하는 그림 세 장을 검사하고 실행 후 **2**를 눌러 다른 지역과 비교한다. 단풍만 바꿨다면 `build_iso_maples.lua`만 실행한다. 전체 순서는 [재현 스크립트](../scripts/reproduce.py)의 `STAGES`에 있다. 스킬 폴더에서 `python3 -B scripts/check_art.py ../paper-copy/godot/assets/iso`로 변경 결과를 검사한다. 기준 해시는 수정하지 않은 예제에만 적용한다.
