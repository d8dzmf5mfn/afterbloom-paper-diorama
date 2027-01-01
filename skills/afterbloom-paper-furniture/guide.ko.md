# 픽셀 가구 공방

[가구 비율](references/images/scale.png)과 [열린 서랍의 네 방향](references/images/drawer.png)을 본다. 한 모델을 네 방향으로 돌린다. 바닥 한 칸은 20단위다. 가로는 s, 사람 쪽은 f, 높이는 h다. 회전한 u와 v를 x = 112 + u − v, y = 104 + (u + v)/2 − h로 투영한다.

이 폴더에서 `python3 -B scripts/workbench.py --out ../piece --build`를 실행한다. 복사본의 `design.lua`를 수정한 뒤 그 폴더에서 `aseprite -b --script "$PWD/build.lua"`를 실행한다. 돌아와서 `python3 -B scripts/check_piece.py ../piece`로 확인한다. Python 3.10 이상, Pillow, Lua를 지원하는 Aseprite가 필요하다. 원본만 보려면 `--build`를 빼고 `--piece window` 등을 지정한다.

찻상 높이는 22, 의자 좌판은 약 24다. 앉아서 쓰는 작업면은 38~42를 기준으로 잡고 무릎 공간을 높이 29 이상, 너비 약 36으로 비운다. 깊은 서랍은 옆으로 옮긴다. `post`는 선반으로 깎은 다리, `boards`는 판재, `crest`는 곡선 등판, `tray`는 바닥과 옆판, 손잡이가 함께 움직이는 서랍이다. 용도를 보여 주는 윤곽과 생활 소품을 정한다. 뒷면도 짜임이 읽히게 하고 나뭇결과 상감을 표면에 고정한다.

찻상은 기존의 굵은 픽셀을 유지한다. 찻잔은 탁자와 확대 화면에서 같은 40프레임을 쓴다. 이불은 모서리부터 접고 창은 잠금장치를 푼 뒤 차례로 연다. TV는 올라간 뒤 켠다. 회전과 역재생 시 현재 프레임을 유지한다. 접지, 그림자, 간섭과 가려진 면을 확인하고 한 작품의 네 방향과 동작을 승인받은 뒤 확장한다. [부품과 동작 규격](references/furniture.md) · [오프라인 보기](gallery.html)

라이선스 범위는 [README의 라이선스 절](README.md#licenses)을 참고하세요.
