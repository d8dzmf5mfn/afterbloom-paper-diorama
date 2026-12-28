# 재현과 검증

압축을 풀고 `SKILL.md`가 있는 폴더에서 실행한다. Codex에서 사용하려면 `afterbloom-paper-diorama` 폴더 전체를 `~/.codex/skills/`에 넣고 새 세션에서 `$afterbloom-paper-diorama`를 선택한다. 아래 명령은 단독으로도 동작한다.

| 목적 | 명령 |
| --- | --- |
| 배포 파일 확인 | `python3 -B scripts/reproduce.py` |
| 픽셀 규칙 검사 | `python3 -B scripts/reproduce.py --lint` |
| 작업용 복사본만 생성 | `python3 -B scripts/reproduce.py --out ../paper-copy` |
| 기존 그림으로 실행 | `python3 -B scripts/reproduce.py --out ../paper-view --test --view` |
| 원본과 텍스처 재생성 | `python3 -B scripts/reproduce.py --out ../paper-art --rebuild` |
| 창 없이 테스트 | `python3 -B scripts/reproduce.py --out ../paper-test --test` |

다음 명령은 모든 소재를 생성하고 Godot 클래스를 불러온 뒤 테스트를 실행한다. 마지막에 실제 창을 잠시 열어 화면 세 장을 저장한다.

```sh
python3 -B scripts/reproduce.py --out ../paper-proof --rebuild --lint --test --capture
```

Python 3.10 이상이 필요하다. 검증 환경은 macOS, Python 3.13.5, Pillow 12.1.0, Aseprite 1.3.18.6-dev, Godot 4.8 stable의 Forward+와 Metal이다. 다른 환경은 별도 확인한다. Windows에서는 `py -3`도 가능하다. 픽셀 검사나 인코딩이 다른 PNG 비교에는 Pillow가 필요하다. 가상 환경에서 `python3 -m pip install Pillow==12.1.0`을 실행할 수 있다. 프로그램을 찾지 못하면 `--godot`, `--aseprite`에 실행 경로를 지정하거나 `GODOT`, `ASEPRITE` 환경 변수를 설정한다. 편집기는 별도 설치한다.

## 결과 읽기

- `SHA256SUMS`에 적힌 파일을 확인한다. 출력 폴더는 스킬 밖의 새 경로여야 한다. 재생성 모드에서는 기존 PNG를 복사하지 않는다. 결과는 PNG 120개와 편집용 원본 41개다. 검증 환경에서는 PNG가 모두 바이트 단위로 일치했다. 인코딩 차이가 있으면 크기와 RGBA 픽셀이 모두 일치해야 한다. 원본은 파일 이름, 헤더, 프레임 수, 레이어 구조를 확인한다.
- `Bank checks: 3489 passed, 0 failed`와 `Motion: 281 samples, 0 failures`를 확인한다. 네 방향 역투영, 마른 지반, 다리, 시대 전환, 빛, 바람, 노드 해제를 검사한다. 반환 코드가 0이어도 스크립트나 셰이더 오류, 누락된 검사나 요약이 있으면 실패로 본다.
- 새 `godot/`의 그림을 [낮](images/study-day.png), [해 질 무렵](images/study-dusk.png), [밤](images/study-night.png)과 비교한다. 시대 I, 정지, 셰이더 시간 0, 1280 × 720, 2배율이다. 자동으로는 크기와 세 장이 서로 다른지 검사한다. GPU나 드라이버에 따른 색 차이는 눈으로 판단한다.
- `godot/project.godot`을 열거나 `godot --path ../paper-proof/godot`을 실행한다. **L**은 빛, **1~5**는 시대, **M**은 [동작](motion.ko.md), **스페이스**는 정지다. 시대 I에서는 두 설계를 섞고 나머지 시대에서는 두 지역의 두 번째 설계를 쓴다.

팔레트와 생성기는 `aseprite/palettes/` 및 `aseprite/scripts_iso/`에 있고 원본은 `aseprite/iso/`에 생성된다. `godot/assets/iso/`에는 텍스처가 있다. 제어와 검사는 `godot/bank.gd`와 `godot/checks.gd`, 셰이더와 투영은 `godot/shaders/iso/` 및 `godot/scripts/iso/`에 있다.

체크섬이 다르면 다시 압축을 푼다. 수동 테스트 전에는 클래스를 불러온다. 디스플레이가 없으면 `--capture`와 `--view`를 뺀다. 제한된 macOS 환경에서 인증서 조회나 사용자 폴더 생성이 실패하면 일반 데스크톱 세션에서 새 출력 폴더로 재시도한다. 인증서를 변경할 필요는 없다.

이 예제는 초기 14 × 14 섬에 후기 지역별 건물, 나무와 전용 제어 코드를 결합했다. 고정 카메라와 단순화한 반사를 사용한다. 도시 경제, 저장, 오디오, 전체 날씨 시스템과 도시 UI는 포함하지 않는다.
