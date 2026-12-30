## 작은 글자 · 줄표 훑기 (2026-12-31, iOS · visionOS 빌드 통과 · 위젯과 화면 4개 찍어 확인)
- [x] 앱과 위젯의 작은 글자 43곳을 본문 크기로
- [x] 위젯: 두 휴무일 위젯은 여백을 줄여 네 줄을 그대로 담고, 둘째 줄은 자리가 모자라면 날짜만. 일요일 위젯은 그림을 줄임. 잠금 화면 칸은 날짜 줄을 뺌
- [x] 번역 25개 언어와 스토어 글의 줄표를 걷어 냄
- [ ] 달력 칸 숫자 · 요일 머리, 공유 카드 그림, 원형 컴플리케이션의 작은 글자는 그대로 둠

## 손끝의 작은 연출 — LeeoKit 4.5 (2026-12-30, 빌드만 확인)

- [ ] 실기기에서 눈으로 확인: 후원 감사 카드 뒤 흐린 막, 식당 가져오기 실패 때 칸 흔들림, 무료 한도 숫자 · 알림 시간 · 달력 연월이 굴러 바뀌는지

## 스토어 첫 화면 — 노출 대비 다운로드 1% 미만 (2026-11-25)

진단: 아이콘(장바구니 금지 표시)과 "돈꼬마트"라는 이름 · 첫 장 "마트 가기 전, 딱 3초" 어디에도 "마트 쉬는 날 알림"이 바로 안 읽히고, 프로모션은 곁가지(단골 식당)로 시작했다. 영어권 문구는 한국 마트 앱이라는 걸 말하지 않았다(허브 11/23 기준 0%).

- [x] 부제 ko "의무휴업일 D-Day와 위젯으로 헛걸음 끝" → "대형마트 의무휴업일, 오늘 여는지 바로", en · en-GB → "When Korean supermarkets close"
- [x] 키워드 ko: 이름 · 부제와 겹치는 말(마트휴무 · 대형마트 · 휴무 · 휴업 등) 빼고 식당휴무 · 단골식당 · 휴무달력 · 위젯 · 오늘영업 · 휴일 · 주말 추가. en · en-GB: supermarket(부제) · closure · bank holiday 빼고 expat · seoul · calendar 등
- [x] 프로모션 ko · en · en-GB: 오늘 여는지 · 의무휴업일 달력 · 위젯 · 알림 · 무료를 앞에, 식당은 뒤로
- [x] 설명 첫 줄 ko · en · en-GB: 무엇을 해 주는 무료 앱인지 한 문장
- [x] 스크린샷 1 · 2장 캡션 ko · en · en-GB 다시 쓰고 `scripts/make_marketing_screenshots.py ko en en-GB` 로 다시 그림 (1장 "마트 쉬는 날, 미리 알려 드려요" / "Know when Korean supermarkets close")
- [x] 글자 수 검사 24개 언어 통과
- [ ] App Store Connect 반영: ko · en · en-GB 부제 · 키워드 · 프로모션 · 설명 · 스크린샷 01 · 02 (다음 배포 때 DeployBar 로, 또는 프로모션만 지금 바로)
- [ ] 허브에서 노출이 어느 나라에서 오는지 확인 — 한국 밖 노출이 대부분이면 0% 는 문구보다 대상 문제(추측)
- [ ] 아이콘 검토(제안): 장바구니 금지 표시는 "쇼핑 금지 · 광고 차단"처럼 읽힌다. 달력 위 장바구니 + 빨간 "휴무" 도장처럼 "쉬는 날"이 보이는 쪽
- [ ] 이름 검토(제안): "돈꼬마트"는 뜻이 안 읽혀 부제목이 일을 다 한다. 이름 뒤쪽을 "마트 쉬는 날 · 의무휴업일 알림"으로 바꾸는 것 검토 (30자 안)
- [ ] 다른 21개 언어는 그대로 — 한국에 사는 사람만 쓸 수 있는 앱이라 우선순위 낮음

# 아이폰 듀오 대응 (2026-10-30, 듀오 시뮬레이터 빌드 성공 · 화면 캡처는 못 함 · 실기기 확인 안 함)

- [x] 루트에 `.foldAware()` (LeeoKit 3.26 Fold). 시트 · 알림창이 접힌 선을 비킨다
- [x] 펴면 고르는 쪽(가로면 왼쪽, 세로면 아래)에 지금 화면, 결과 쪽(오른쪽, 위)에 휴무일 캘린더 (`ClosedDaysView.foldCalendarPane`). 시트로 열던 그 캘린더를 그대로 세우고, 펼친 동안은 '휴무일 캘린더 보기' 버튼을 숨긴다
- [x] `FoldSplitView` 로 나눠 고르는 쪽이 같은 뷰로 남는다. 후원 감사 연출도 고르는 쪽 판 안에 둬 접힌 선 위에 서지 않게
- [x] 글자만 있던 툴바 버튼(완료 · 취소 · 추가 · 저장 · 닫기)에 아이콘. 새 문자열 없음
- [ ] 시뮬레이터 화면 캡처로 펼친 배치 · 접힌 상태 그대로인지 눈으로 확인 (이번엔 기기 부하로 앱 실행이 멈춰 못 봄)
- [ ] 가로로 편 화면 · 실기기 확인
- 확인 방법: `-FoldPretend` 로 실행하면 폰 시뮬레이터 창을 펼친 화면으로 본다. 접힌 상태는 인자 없이 보통 아이폰 시뮬레이터로. ⚠️ Xcode 27.1 로 빌드해야 듀오에서 펼친 배치가 켜진다

---

# 공유 업그레이드 2 — 정보 많은 카드 + 인스타 규격 + 동영상 (2026-10-06)

- [x] 카드 정보: 실제 날짜 달력 배지(이모지 📅 는 늘 JUL 17 로 보여 교체) + 휴무 마트 칩 + 2주 휴무 달력(휴무일 빨간 원·마트 색 점·오늘 테두리) + 다가오는 휴무 3건(스토리) + 💡 장보기 팁(전날까지 장보기 / 오늘 휴무면 다시 여는 날) + '앱스토어에서 돈꼬마트 검색'
- [x] 인스타 규격: 게시물 4:5(1080×1350) / 스토리 9:16(1080×1920) 선택
- [x] 동영상: 카드가 차례로 나타나는 7초 MP4(H.264 30fps, 애니메이션 4초 + 정지 3초), 미리보기도 같은 애니메이션 반복(동작 줄이기 켜면 정지)
- [x] '인스타그램에 올리기': 매체만 담은 공유 시트 → 인스타 게시물·스토리·릴스·DM. Meta 앱 ID 를 넣으면 스토리 편집기로 바로(이미지 배경/동영상 배경)
- [x] NSPhotoLibraryAddUsageDescription 추가 (공유 시트 '동영상 저장' 크래시 방지), 다국어 21개
- [x] 빌드 + 전체 테스트 SUCCEEDED, 카드·동영상 프레임 렌더링 눈으로 확인
- [ ] 사람 작업(선택): Meta 개발자 앱 ID 발급 → ShareCardSheet.metaAppID 에 입력하면 스토리 직행
- [ ] 실기기에서 공유 시트 → 인스타 스토리/릴스 업로드 확인

---

# 단골 식당 정기휴무 + 7일 점 표시 + 위젯 (2026-10-06)

- [x] Restaurant 모델(앱·위젯 공용) — 마트와 같은 ClosurePattern 재사용, ClosurePattern.matches(날짜) 즉시 판정
- [x] 빠르게 가져오기: 네이버지도 공유 텍스트/링크 붙여넣기 → naver.me 리다이렉트에서 플레이스 ID → m.place.naver.com 영업시간의 "정기휴무 (매주 화요일)" 자동 입력 (실제 청산한우 링크로 확인)
- [x] 스크린샷 가져오기: Vision 기기 내 OCR → 휴무 문장 해석 + 가게 이름 후보(위쪽 가장 큰 글씨)
- [x] ClosureTextParser: 매주/월·화요일/둘째·넷째 주/2,4번째/격주/한 글자 요일 표("화 정기휴무")/마지막 주는 건너뜀/연중무휴 안내
- [x] 메인 '단골 식당 7일' 카드: 오늘부터 7일 요일 줄 + 쉬는 날 식당 색 점 + 날짜별 식당 목록, 관리 시트(편집·삭제·순서)
- [x] 위젯 '단골 식당 7일' (small / medium / 잠금화면 rectangular), 자정마다 하루씩 밀림
- [x] 다국어 41개 문자열 ko/en, RestaurantImportTests 9개 추가 — BUILD + TEST SUCCEEDED (iPhone 18 Pro)
- [ ] 다음 후보: 공유 시트 확장(Share Extension) — 네이버지도 '공유'에서 바로 돈꼬마트 선택 (새 타깃 필요)
- [ ] 다음 후보: 카카오맵 링크 휴무 읽기 (현재는 이름·주소만)

---

# 2.0.7 — 알림 정확도 + 영어 번역 마무리 (2026-09-09, 완료)

- [x] 알림 시각 기본값 버그: `integer(forKey:)` 가 미저장 키에 0 을 줘서 설정은 09:00 을
      보여주는데 실제 알림은 00:00 에 갔다 → `object(forKey:) != nil` 로 저장 여부 확인
- [x] 전날 '장보기 좋은 날' 토글도 같은 버그(`bool(forKey:)` → false) → 기본 켜짐으로 교정
- [x] iOS 알림 64개 상한: 가까운 날짜부터 60개까지만 등록하고 중단 (초과분은 OS 가 조용히 버림)
- [x] `DontGoMartSpec.appStoreID = 6450679498` → LeeoSupportSection '리뷰 남기기' 가
      시스템 팝업 대신 실제 리뷰 작성 페이지로
- [x] 다국어: 영어 없던 84개 문자열 번역(후원·공유·커스텀 마트·접근성 라벨),
      위젯 갤러리 이름·설명 8개 한국어 추가, 영어 13건 needs_review → translated,
      ko 슬롯에 영어(defaultValue)가 들어가 있던 26건을 한국어 원문으로 교정
- [x] 루트 `RELEASE_NOTES.md` 신설 — DeployBar 가 읽는 원본 (그동안 docs/ 에만 있어 못 읽었다)
- [x] `deploy.env` 신설 — SCHEME=DontGoMart (폴더명 '돈꼬마트' 로 추정하면 아카이브 실패)
- [x] 버전 2.0.6 → 2.0.7 (pbxproj 6곳 + Config/Version.xcconfig)
- [x] DontGoMart / CalendarWidgetExtension 빌드 SUCCEEDED + TEST SUCCEEDED (iPhone 17 Pro)
- [ ] 사람 작업: ASC 버전 생성 후 배포 (`DeployBar --reponotes 돈꼬마트 2.0.7` 로 문구 확인)

---

# App Store 리젝 2.1 대응 (3차) — 소모성 구매 시 사용 가능한 반응 추가 (2026-07-14, 진행 중)

심사 지적: 소모성 3종(coffee/cake/meal) 구매 시 앱 내에서 '사용'되는 게 없어 보임.
대응: 구매 성공 순간 즉시 보이는 감사 연출(콘페티 + 전면 감사 카드 + 성공 햅틱 + VoiceOver 안내)을 추가.
기존의 후원자 배지(☕️ ×N)·감사 카드와 합쳐 "구매 → 즉각 반응 + 영구 배지" 구조로 소명.

- [x] CoffeeTipStore: celebrationCount 트리거 + lastTippedProductID + celebrate() (성공 햅틱·VoiceOver 안내, 직접 구매/Transaction.updates 양쪽 경로)
- [x] TipCelebrationView.swift 신규 (pbxproj 수기 등록): TimelineView+Canvas 콘페티 60조각(색종이+이모지) + 스프링 감사 카드, 탭 즉시 닫기 + 4.5초 자동 닫힘, Reduce Motion 시 콘페티 생략
- [x] SupporterManager.emoji(for:) 공용화 (SettingsView tipEmoji 위임)
- [x] ClosedDaysView·SettingsView 에 .tipCelebrationOverlay() 부착 (설정 시트가 메인을 덮으므로 양쪽)
- [x] 빌드 SUCCEEDED + 테스트 SUCCEEDED (iPhone 17 Pro 시뮬레이터)

## 유료 순간 고치기 (2026-12-28)

- [x] 나만의 마트 · 단골 식당 목록 아래에 무료 몇 곳 중 몇 곳인지 한 줄, 다 찼으면 지우면 된다는 한 줄 (적기 전에 안다), 25개 언어
- [x] 개수 한도 페이월 머리에도 같은 무료 길 한 줄
- [x] 통계에서 권유 카드(invite) · 할인 배너(sale)를 설정과 가름
- [x] 릴리즈노트 2026.53.1 (25개 언어)
- [ ] 페이월 머리 문구를 문턱마다 다르게: 비교표가 그 줄을 짚고 있어 이번에는 두지 않음
- [ ] 사람이 정할 것: 무료 체험을 둘지 (지금은 연 구독 첫 해 할인만)

## 후속 (2026-07-14): 후원자 감사 리마인더 + 2.0.6

- [x] SupporterThanksPrompt: 후원자에게 휴무일에 '기부의 감사함을 잊지 않았다' 축하를 1년에 ~3번(최소 120일 간격) 노출. recordTip 이 주기 기준점을 기록, 기준점 없는 기존 후원자는 다음 휴무일에 1회
- [x] TipCelebrationView 모드 분리: purchaseThanks(자동 닫힘) / supporterReminder(💛 축하 + '한 번 더 응원하기 ☕️' 재후원 버튼 + 닫기 버튼, 자동 닫힘 없음)
- [x] ClosedDaysView: .task 에서 판정 → 콘페티 리마인더 오버레이 표시 (표시 즉시 markShown, Reduce Motion 대응, 상품 미로드 시 재후원 버튼 숨김)
- [x] 버전 2.0.5(2) → 2.0.6(1) (pbxproj 6곳 + Config/Version.xcconfig 동기화)
- [x] 빌드 SUCCEEDED + TEST SUCCEEDED (iPhone 17 Pro 시뮬레이터)
- [ ] Resolution Center 회신 + 새 빌드 재제출 (사람 작업)

---

# 지원·개인정보 페이지 GitHub Pages 배포 (2026-07-14)

- [x] docs/support.html 신규 — FAQ(휴무일 정확성/알림/위젯/후원/환불) + 문의 이메일, KO/EN 토글·다크모드 (privacy.html 스타일 통일)
- [x] docs/index.html 푸터에 '지원' 링크 추가
- [x] README: 상단 배지 링크 + Landing Page 섹션에 지원/개인정보처리방침 URL 표 추가 (ASC 지원 URL·개인정보 URL 용)
- [x] dev 푸시 → Pages 배포 확인 (support.html·privacy.html·랜딩 모두 200 OK)

---

# App Store 리젝 2.1(b) 대응 — 후원 IAP 무반응 (2026-07-13, 진행 중)

2.0.5 (1) 리젝: "Support Us 상품 무반응". 진단(코드 확인 완료): 심사 샌드박스에서 팁 상품 로드가 실패하면 설정 '응원하기' 섹션이 "불러오는 중" 문구로 영구 대기하고, 로드돼도 구매 실패 시 debugLog 만 남겨 화면 피드백이 없음 → 심사관에게 '무반응'으로 보임. 근본 원인 후보: ASC 에 소모성 3종 미등록/메타데이터 미완성(아래 '남은 일' 참고) 또는 심사용 스크린샷 누락, 버전에 IAP 미첨부.

- [x] 코드: CoffeeTipStore 로드 상태(loading/loaded/failed) + 구매 실패/승인대기 사용자 알림 메시지(userMessage)
- [x] 코드: SettingsView 응원하기 — 로드 실패 시 '다시 시도' 버튼 (영구 로딩 제거) + 결과 알림
- [x] 코드: ClosedDaysView 팁 카드에도 구매 결과 알림 연결
- [x] 빌드 번호 1 → 2 (2.0.5 재제출용 새 바이너리)
- [x] 빌드 SUCCEEDED + 테스트 SUCCEEDED (SKTestSession 팁 상품 로드 포함)
- [ ] ASC (사람 작업): 소모성 3종(com.dontgomart.tip.coffee/cake/meal) 등록 + 메타데이터 완성(현지화 이름·설명 + **심사용 스크린샷 필수**) → 상태 'Ready to Submit' 확인
- [ ] ASC (사람 작업): 버전 페이지 인앱 구입 섹션에 3종 첨부, Paid Apps Agreement 유효 확인
- [ ] 샌드박스 계정으로 실기기 구매 테스트 후 Resolution Center 회신 + 새 빌드(2.0.5 (2)) 재제출

---

# 커피 카드가 안 보이던 문제 (DEBUG 가시성) — 완료

원인: 기본 DontGoMart 스킴에 StoreKit 설정이 없어 상품 0개 → 후원 UI 자동 숨김 (게이트 문제 아님).

- [x] 기본 DontGoMart 스킴 LaunchAction 에 CoffeeConfiguration.storekit 연결 (이제 ⌘R 로도 상품 로드)
- [x] CoffeeTipPrompt: DEBUG 빌드는 신뢰 게이트(실행 5회·액션 3회) 건너뜀 → 휴무일이면 바로 카드 확인 가능
- [x] DontGoMartTests: 사라진 generateBiweeklyTasks 참조로 깨져 있던 테스트를 ClosureRuleEngine 기준으로 교체 + SKTestSession 으로 팁 상품 3종(소모성/최저가=커피) 로드 검증 — TEST SUCCEEDED
- [x] 테스트 타깃 배포 타깃 17.6 → 18.6 (앱과 불일치로 테스트 빌드 실패하던 것 수정)
- 교훈: SKTestSession 은 XCTest 환경 전용 — 앱 프로세스에서 직접 생성하면 abort 크래시 (시도 후 롤백)
- 확인 방법: Xcode 에서 DontGoMart 스킴 ⌘R → 오늘이 휴무일이면 메인의 '오늘 휴무예요' 아래 커피 카드 표시

---

# 공유 업그레이드: 텍스트 → 휴무 알림 이미지 카드 — 완료

밋밋한 텍스트 공유 대신, 카드 미리보기 시트 + 이미지 공유로 변경.

- [x] ShareCardView.swift 신규 (pbxproj 수기 등록, 앱 타깃): 브랜드 그라데이션 + 흰 카드 + 휴무 마트 칩, 다크모드 무관 고정 색, 340×380 풀블리드
- [x] ShareCardSheet: 미리보기 + ImageRenderer(scale 3, opaque) 렌더링 + ShareLink(이미지 + 메시지 텍스트 동봉)
- [x] ClosedDaysView: sharePayload — 오늘 휴무면 오늘, 아니면 가장 가까운 휴무일(상대 표현 재사용). 마트 미선택 시 기존 텍스트 ShareLink 폴백
- [x] 공유 버튼 탭 = 유의미 액션(trackMeaningfulAction) — 리뷰/후원 게이트에 반영
- [x] 툴바 아이콘 버튼 → 핑크 캡슐 라벨 버튼 "📣 주변 사람에게 휴무소식 알려주기" (lineLimit 1 + minimumScaleFactor 0.75 로 작은 화면 대응)
- [x] 진입 3초 후 문구가 접히고 확성기 아이콘만 남는 스프링 애니메이션 (양 상태 시뮬레이터 스크린샷 검증)
- [x] DontGoMart 빌드 SUCCEEDED + 시뮬레이터 스크린샷으로 시각 확인
- 비고: 카드 시각 확인은 ShareCardView.swift 하단 #Preview 로 가능

---

# 반복 후원 (소모성 팁 티어 + 커피 카운트 배지 + iCloud 영속화) — 완료

기존 비소비성 Coffee 는 1회만 결제 가능 → 소모성(Consumable) 팁 3종으로 반복 후원 지원.
비소비성은 신규 판매 없이 '과거 구매자 배지 복원 앵커' 로만 유지 (하이브리드).

- [x] CoffeeConfiguration.storekit: 소모성 3종 추가 — tip.coffee($0.99)/tip.cake($3.99)/tip.meal($7.99), ko/en 로컬라이즈
- [x] SupporterManager: legacyProductID + tipProductIDs 분리, tipCount(누적 잔 수), recordTip() — UserDefaults + iCloud KVS 미러링(큰 값 병합)
- [x] SupporterManager.refresh(): legacy entitlement 복원(카운트 0이면 1잔 인정) + iCloud/로컬 병합 — 소모성은 entitlement 에 안 남으므로 KVS 가 재설치 영속화 담당
- [x] CoffeeTipStore: 다중 상품 로드(가격순), purchase(_:), Transaction.updates 리스너 + Transaction.unfinished 복구 (구매 중 앱 종료·Ask to Buy 대응)
- [x] ClosedDaysView 카드: 최저가 팁(커피) 원탭 구매, 감사 카드에 누적 ☕️ ×N 표시
- [x] SettingsView: 배지에 ☕️ ×N 캡슐, '응원하기' 섹션 상시 노출(후원자 재후원 가능) + 티어 3행(이모지/설명/가격)
- [x] DontGoMart.entitlements: com.apple.developer.ubiquity-kvstore-identifier 추가 (iCloud KVS)
- [x] DontGoMart 빌드 SUCCEEDED
- 남은 일 (사람 작업): App Store Connect 에 소모성 3종 등록 (ID 는 위와 동일하게), Xcode Signing & Capabilities 에서 iCloud Key-Value storage 켜기, 심사 노트에 "developer tip, no features unlocked, supporter badge shown" 기재

---

# 커피 후원 (감사의 순간 타겟) — 완료

전략: 기능이 아니라 감사에 과금. 앱이 헛걸음을 막아준 순간(오늘 휴무 확인)에만 후원을 요청한다.

- [x] CoffeeTipStore: StoreKit 2 로 com.dontgomart.Coffee 상품 로드·구매, 구매 성공 시 후원자 플래그(isLegacySupporter) 설정
- [x] CoffeeTipPrompt: 노출 판정 — 오늘 휴무 + 미후원자 + 리뷰와 동일 신뢰 게이트(앱 실행 5회·유의미 액션 3회) + '다음에' 후 30일 쿨다운
- [x] ClosedDaysView: todayStatusCard 바로 아래 커피 카드 (커피 사주기/다음에), 구매 직후 감사 카드 전환, VoiceOver 라벨
- [x] SettingsView: 미후원자용 '응원하기' 섹션(상시 구매 진입점, 무료 유지 안내 푸터), 구매 후 후원자 배지로 전환 ('초기 후원자' → '후원자' 문구 일반화)
- [x] ReviewManager: appOpenCount / meaningfulActionsCount 공개 접근자 (후원 게이트 공용)
- [x] DontGoMart 빌드 SUCCEEDED
- 비고: 기본 스킴은 StoreKit 설정이 없어 상품 로드 실패 → 후원 UI 자동 숨김(정상). 검증은 DontGoMart-store 스킴 + CoffeeConfiguration.storekit 구매 시뮬레이션

---

# 대규모 개선 ("다 해줘") — 대부분 완료

각 단계 빌드 검증 후 커밋 완료.

- [x] B-1 공휴일 자동화: 설날/추석 → 음력(.chinese) 자동 계산 (하드코딩 값과 일치 검증)
- [x] QW-1 Weekday 이중 정의 통합 + 요일 심볼 배열 단일화
- [x] QW-2 위젯 색상 중복 제거 → MartType(storageKey:) / themeColor(forStorageKey:) 단일화
- [x] QW-4 휴면 IAP 삭제 (SupporterManager 만 유지)
- [x] B-3 위젯 탭 → 앱 딥링크(widgetURL) + 캘린더 이동
- [x] B-4 알림 리드타임 프리셋 + 전날 토글 실제 반영 + 중복 알림 정리
- [x] QW-3 위젯 앱그룹 데이터 단일 Codable 블롭으로 통합 (키 10개 → 1개)
- [x] A-core(핵심) 내장·커스텀 휴무 규칙 단일 엔진(ClosureRuleEngine)으로 통일, 날짜 패리티 검증
- [ ] B-2 위젯별 특정 매장 지정 — intentdefinition + IntentHandler 필요(Xcode 툴링), 별도 보류
- [ ] A-core(전체) MartType→Store 정체성 병합 + UI 재배선 — UI 대량 변경, 회귀 위험으로 별도 세션 권장
- [ ] B-5 watchOS 컴플리케이션 — 새 watchOS 타깃 필요(pbxproj 수기 추가 위험), 별도

---

# 커스텀 마트 휴무 패턴 쉽게 (매주/격주/매월 주차) — 완료

목표: 매주 화요일 휴무를 쉽게 + 격주(2주에 한 번)도 지원. 2·4주차와 격주는 다름(월 무관 14일 주기).

- [x] 모델: ClosureFrequency(weekOfMonth/biweekly) + ClosurePattern 에 frequency/anchorDate 추가 (기존 저장 데이터 Codable 호환)
- [x] calculateClosedDates: 격주(anchor+14일) 계산 로직 추가, biweeklyDates 헬퍼
- [x] displayText: '매주 X요일' / '격주 X요일 · M/d 시작' 표시
- [x] PatternEditorView 3모드 재구성: 매주(요일 칩)/격주(첫 휴무일 DatePicker+미리보기)/매월 주차(기존 그리드), 안내문·접근성 라벨
- [x] 격주 날짜 알고리즘 독립 검증 (전부 해당 요일·14일 간격)
- [x] DontGoMart 빌드 SUCCEEDED

---

# 일요일 위젯 문자열 한/영 병기 수정 (언어 통일) — 완료

- [x] 원인: sourceLanguage=ko 카탈로그에 한국어 키+영어 defaultValue 로 추출되어 ko 슬롯에 영어값이 들어감
- [x] 새 위젯 문자열 7개를 ko=한국어, en=영어(translated)로 정정 → 재빌드 후에도 유지 확인

---

# 이번 주 일요일 영업/휴무 위젯 (홈 + 잠금화면) — 완료

목표: 내가 설정한 마트가 이번 주 일요일에 열면 초록색, 닫으면 빨간색으로 위젯/잠금화면에서 한눈에.

- [x] WidgetEntry: SundayStatusEntry + WidgetClosedDayStore.sundayStatus/nextSunday/hasSelectedMart 헬퍼 (저장된 다가오는 휴무일 목록에서 계산 → 앱 안 켜도 매주 자동 롤오버)
- [x] SundayStatusWidget.swift: 홈(systemSmall) + 잠금화면(accessoryCircular/Rectangular/Inline), 🟢/🔴 + 영업/휴무 텍스트, VoiceOver 단일 라벨
- [x] CalendarWidgetBundle 에 등록
- [x] pbxproj 에 새 파일 추가 (CalendarWidgetExtension 타깃)
- [x] DontGoMart / CalendarWidgetExtension 빌드 SUCCEEDED
- 비고: 잠금화면 액세서리는 시스템 틴트로 색이 단색화되므로 SF Symbol(체크/엑스) + "영업/휴무" 텍스트로 구분. 홈 위젯은 초록/빨강 배경 그대로.

---

# 후원자 배지 (과거 Pro 구매자) — 완료

- [x] AppStorageKeys.isLegacySupporter 추가
- [x] SupporterManager: Transaction.currentEntitlements 로 com.dontgomart.Coffee 구매 확인 → 플래그(한 번 true 유지)
- [x] 앱 시작 시 SupporterManager.refresh() 호출
- [x] SettingsView 상단에 후원자 배지 섹션(isSupporter 일 때만, 접근성 라벨 포함)
- [x] DontGoMart 빌드 SUCCEEDED
- 비고: 기본 스킴은 StoreKit 설정이 없어 배지 미표시(정상). 검증은 DontGoMart-store 스킴 + StoreKit 구매 시뮬레이션 또는 실제 구매자

---

# 위젯 매일 자동 갱신(날짜/D-Day 롤오버) — 완료

- [x] 원인: 위젯이 저장된 단일 '다음 휴무일' 만 읽어, 그 날이 지나면 다음으로 못 넘어감(앱 실행 시에만 갱신)
- [x] 앱: 다가오는 휴무일 24건을 앱그룹에 평행배열로 저장(WidgetManager.updateUpcomingClosedList)
- [x] 위젯: WidgetClosedDayStore 헬퍼로 entry.date 기준 '오늘 이후 가장 가까운 휴무일' 직접 선택
- [x] 두 프로바이더 16일치 일별 엔트리 + 자정 reload → 앱 안 켜도 매일 날짜·D-Day 자동 롤오버
- [x] DontGoMart / CalendarWidgetExtension 빌드 SUCCEEDED

---

# 유료 잠금 제거(전 기능 무료) + 다가오는 휴무일 직관화 — 완료

- [x] PremiumManager 잠금 제거 (전 기능 항상 허용)
- [x] SettingsView 페이월/배너/DEBUG 토글 제거, 나만의 마트·알림 항상 노출
- [x] ClosedDaysView 프리미엄 배너/페이월 시트 제거
- [x] 다가오는 휴무일 카드: 상대 표현(오늘/내일/이번주 X요일) 으로 직관화
- [x] DontGoMart / CalendarWidgetExtension 빌드 SUCCEEDED 검증
- 비고: PremiumUpgradeView / StoreKitManager 는 미참조 휴면 상태로 남김 (IAP 완전 삭제는 별도)

---

# 앱 단순화 + 접근성 (시각장애인 '한 번에 인지') — 완료

범위: 데이터 모델 단순화 + 장보기 제거 + 캘린더 리디자인 + 접근성. 검증: 메인/위젯 빌드 SUCCEEDED.

## 데이터 모델 단순화
- [x] 죽은 병렬 마트 모델 삭제: MartStore / CostcoStoreLocation / ClosingPattern
- [x] 미사용 매니저 삭제: LocationManager, FavoriteMartManager
- [x] 빌드에서 빠져있던 죽은 화면 삭제: ImprovedClosedDaysView, ImprovedSettingsView
- [x] 마트 색상 로직 중복 제거 → `MartType.themeColor` 단일 소스로 통합
- [x] 미사용 AppStorageKeys 정리 (favoriteMarts, shoppingReminderEnabled, locationEnabled, viewMode)
- [x] 실제 동작 모델은 `MartType` enum 기반 단일 체계로 유지 (다중 선택 유지)

## 장보기 목록 제거
- [x] ShoppingListView / ShoppingReminder 삭제
- [x] 메인 화면 빠른실행에서 장보기 버튼 제거 → 캘린더 단일 버튼
- [x] NotificationManager 장보기 알림(shoppingReminder, scheduleShoppingReminder) 제거

## 즐겨찾기 제거
- [x] 설정 화면 별표 버튼/로직 제거, 메인 다가오는 휴무일 별표·우선정렬 제거

## 캘린더 리디자인 (미니멀)
- [x] 큰 날짜 + 휴무일 색점, 선택일 분홍 라운드 채움, 오늘은 외곽선
- [x] 일요일 빨강, 넉넉한 셀(48pt)·여백, 군더더기 캡슐 배경 제거
- [x] 레거시 isCostco/selectedBranch 파라미터 의존 제거 → MartSelectionManager 직접 사용

## 메인 화면 단순화
- [x] '오늘 갈 수 있나요?' 큰 이모지 + 한 문장 상태 (음성 단일 라벨)
- [x] '다음 휴무일' 카드 군더더기 제거, 음성 단일 라벨
- [x] navigationTitle 레거시 지점명 의존 제거 → 고정 타이틀

## 검증
- [x] DontGoMart 빌드 BUILD SUCCEEDED
- [x] CalendarWidgetExtension 빌드 BUILD SUCCEEDED
