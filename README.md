# DP&E 2026 포트폴리오 [아홉 번째 이야기]

아주대학교 건축학과 사진소학회 DP&E의 온라인 전시 사이트입니다.

- `index.html` : 사이트 전체 (About · Profile · Exhibition · History · Review)
- `img/` : 대표 사진, 도구(WHATEVER KIT), 필름 아이콘, History 사진
- `sp/` : 작가별 책 펼침면 이미지 (s07–s82)

GitHub Pages: Settings → Pages → Branch `main` / `(root)` 로 배포합니다.

---

## 답사지도 (`archmap/`)

건축인을 위한 여행 지도 시제품입니다. `archmap/index.html` 하나와 지도 윤곽 데이터 `archmap/land-50m.json`으로 되어 있습니다.

- 지도에서 건축물 보기 · 유형/지역/검색으로 고르기
- 건축물 추가(지도에서 위치 찍기), 사진 올리기, 별점 후기
- 가고 싶어요 · 답사 코스 만들기(순서 바꾸기, 거리 계산, 경로 표시)
- 지금은 각자 브라우저에만 저장됩니다. 여럿이 함께 쌓으려면 서버(DB)를 붙여야 합니다.
