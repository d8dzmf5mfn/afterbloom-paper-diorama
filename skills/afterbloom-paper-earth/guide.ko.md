# 종이 지구

정적 모델은 [Atlantic.glb](model/Atlantic.glb)를 연다. 텍스처가 포함되어 있다. 앞은 게임의 대서양이며 측량 범위 밖은 바다다. 구름이나 산의 실제 높낮이는 GLB에 포함되지 않는다.

Python 3.10 이상과 Godot 4.8에서 `python3 -B scripts/earth.py --out ../orbit --test --view --lang ko`를 실행한다. 육지를 클릭하면 다가가며 드래그는 기울기, Z는 역방향, Esc는 궤도 복귀, Home은 초기화, 스페이스는 날씨 정지다. 오프라인 예제는 고정 지표와 움직이는 대기를 사용한다.

기존 스킬 폴더에서 `python3 -B scripts/terrain.py --out ../atlas --site alder --download --earth`를 실행하면 실제 지형과 연결된다. 384 × 384 대서양만 지원한다. 지점을 추가할 때 같은 투영과 역투영을 쓰고 바다와 하늘, 뒷면은 제외한다. (114,225)와 (307,115)에서 확인한다. [상세 안내](README.md)

`--view --pin 114,225`로 지점을 표시합니다. W로 물빛을 전환하고 `--film`으로 강변과 물결의 변화를 검사합니다.

라이선스 범위는 [README의 라이선스 절](README.md#licenses)을 참고하세요.
