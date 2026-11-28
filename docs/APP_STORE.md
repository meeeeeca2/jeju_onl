# 오늘 뭐 버려? App Store 출시 기록

## 제출 결과

2026년 11월 28일, iPhone에서 테스트한 **버전 1.1 (빌드 5)** 를 App Store 심사에 제출했다. 대기 중이던 1.0 제출을 회수한 뒤 같은 앱 레코드에서 빌드를 교체했다. Apple이 접수한 상태는 **심사 대기 중**이며, **자동으로 버전 출시**가 선택되어 있다. [1.1 심사 접수 내역](https://appstoreconnect.apple.com/apps/6840247855/distribution/reviewsubmissions/details/64220eb6-cc33-4644-8e31-7b2c18a109c4)

### 1.0 최초 제출 당시 기록

2026년 11월 28일 한국 시각, 버전 1.0 (빌드 1)을 제출했다. App Store Connect가 제출 항목 1개를 접수했고, 확인한 상태는 **심사 대기 중**이다. 대한민국 무료 배포 및 심사 통과 후 자동 출시를 설정했다. [Apple 심사 접수 내역](https://appstoreconnect.apple.com/apps/6840247855/distribution/reviewsubmissions/details/04b3a1b2-633a-4add-9ca5-defc7c996ca3)

- 한국어 상품 설명, 라이프스타일 카테고리, 4+ 연령 등급, 데이터 수집 없음, 수출 규정 답변, 앱 심사 연락처를 등록했다.
- iPhone 17과 iPad Pro 13형에서 오늘 및 이번 주 화면을 캡처해 기기별로 두 장씩 제출했다. [제출 스크린샷](app-store/screenshots/)
- 처리방침 원문을 GitHub에 게시하고 로그인 없이 열리는지, 앱에 포함된 문안과 일치하는지 확인했다. [공개 개인정보 처리방침](https://github.com/meeeeeca2/jeju_onl/blob/main/jejuonl/jejuonl/privacy-policy.txt)

## 빌드와 계정

SwiftUI 앱과 WidgetKit 확장이 같은 일정 계산 코드와 JSON을 각각 번들에 포함한다. 서버 없이 동작하며 시간 계산은 Asia/Seoul을 사용한다. 한국 시각 새벽 4시까지 전날 품목을 유지한다.

| 항목 | 현재 프로젝트 값 |
| --- | --- |
| 프로젝트 · 스킴 | `jejuonl/jejuonl.xcodeproj` · `jejuonl` |
| 버전 · 빌드 | 1.1 · 5 |
| 앱 Bundle ID | `kr.jejuonl.jejuonl` |
| 위젯 Bundle ID | `kr.jejuonl.jejuonl.jejuonlWidget` |
| 공유 App Group | `group.kr.jejuonl.shared` |
| 기기 · 최소 OS | iPhone · iPad, iOS/iPadOS 26.5 이상 |
| 기존 Signing Team | `D997V885SZ` · 앱과 위젯의 Apple Distribution 서명 확인 |

App Store Connect에는 본 앱 Bundle ID로 iOS 앱 한 개를 만든다. 위젯은 본 앱에 포함한다. 최초 앱 레코드를 만들 때 기본 언어는 한국어, 내부 SKU 후보는 `JEJUONL-IOS-001`이다. 표시 이름의 사용 가능 여부는 생성 화면에서 확인한다. [Apple의 앱 레코드 생성 안내](https://developer.apple.com/help/app-store-connect/create-an-app-record/add-a-new-app/)

## 한국어 상품 페이지 초안

**앱 이름**　오늘 뭐 버려?

**부제**　제주 클린하우스 요일별 분리배출 위젯

**카테고리 후보**　라이프스타일

**키워드**　제주시,서귀포시,분리수거,재활용,쓰레기,배출일,투명페트병,생활,달력,알림

**설명**

클린하우스에 가기 전, 홈 화면에서 오늘 버릴 수 있는 품목을 확인하세요. 제주시와 서귀포시의 요일별 품목을 보여 주고, 자정이 지나도 새벽 4시까지는 전날 배출 일정을 표시합니다.

- 작은 위젯은 오늘의 품목을, 큰 위젯은 이번 주 일정까지 보여 줍니다.
- 앱에서 품목을 누르면 비우기, 라벨 떼기처럼 배출 전에 알아둘 내용을 확인할 수 있습니다.
- 알림을 켜면 관심 품목을 지정한 시각에 알려 줍니다. 일주일에 한 번 앱을 열면 다음 알림이 예약됩니다.
- 일정은 앱 안에 저장되어 인터넷 연결이나 회원가입 없이 확인할 수 있습니다.

제주에 사는 분을 위해 만든 개인 개발 앱입니다. 시설별 운영시간과 예외 품목은 현장 안내를 확인해 주세요.

**심사 메모 초안**

Choose either city on first launch. Notifications are optional. Tap “나중에” (Later), then “시작하기” (Start). No sign-in or location permission is required. The Today and Week tabs work offline. To test the widget, add “오늘 뭐 버려?” from the Home Screen widget gallery and use Edit Widget to select the city. Each widget stores its city independently. The schedule uses Korea Standard Time and rolls over at 04:00.

## 제출 항목

- **개인정보** — 현재 소스에서 자체 서버, 로그인, 광고 또는 분석 SDK를 사용하지 않는다. 도시와 관심 품목은 기기에 저장하고 알림은 로컬에서 예약한다. 현 빌드를 기준으로 App Privacy의 “데이터를 수집하지 않음” 응답이 맞는다. 앱과 위젯의 PrivacyInfo.xcprivacy에는 자체 및 App Group UserDefaults 접근 사유가 들어 있다. [Apple의 필수 사유 API 안내](https://developer.apple.com/documentation/bundleresources/describing-use-of-required-reason-api)
- **개인정보 처리방침 URL** — 설정에서 볼 수 있는 [처리방침 원문](../jejuonl/jejuonl/privacy-policy.txt)을 공개한 뒤, 로그인 없이 열리는 실제 URL을 입력한다. 비공개 초안 경로는 제출할 수 없다. [Apple의 App Privacy 안내](https://developer.apple.com/help/app-store-connect/manage-app-information/manage-app-privacy/)
- **지원 URL과 연락처** — 공개 [프로젝트 문의 창구](https://github.com/meeeeeca2/jeju_onl/issues)는 일정 오류와 사용 문의를 받을 수 있다. 공개 지원 페이지에는 개발자가 실제 확인하는 연락 방법을 포함한다. 심사용 실명·전화·이메일은 App Store Connect에 직접 입력한다. [Apple의 앱 버전 정보](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/)
- **이미지** — 앱 아이콘은 1024 × 1024 불투명 PNG다. 기존 README에 올린 오늘 화면과 알림 화면은 924 × 2000, 위젯은 잘라낸 화면이다. 앱과 위젯의 실제 화면을 캡처하고 이번 제출에서 요구한 Dynamic Island 지원 중형 iPhone과 13형 iPad의 원본 해상도를 유지한다. [Apple의 스크린샷 규격](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/)
- **가격과 공개** — 대한민국 무료 배포. 소유자가 요청한 버전 출시 방식은 **심사 통과 후 자동 출시**다. 연령 등급, 콘텐츠 권리, 수출 규정 질문은 실제 배포 빌드를 기준으로 답한다.
- **배포** — 두 타깃의 서명 팀 및 App Group 권한을 확인하고 Xcode Organizer에서 서명된 아카이브를 Validate한 뒤 업로드한다. App Store Connect에서 처리된 빌드를 1.0 버전에 연결하고 스크린샷·메타데이터와 함께 심사에 제출한다. [Apple의 제출 안내](https://developer.apple.com/app-store/submitting/)

## UX와 디자인 개선 순서

| 우선순위 | 관찰한 상황 | 개선 방향 |
| --- | --- | --- |
| 1 | 앱에서 제주시를 골라도 새 위젯은 서귀포시로 시작한다. 작은 위젯에는 요일만 있어 서로 다른 지역을 보고 있다는 사실을 알기 어렵다. | 위젯에 ‘앱에서 선택한 도시’ 옵션을 기본값으로 추가하고 사용자가 명시적으로 지정한 위젯은 유지한다. 작은 위젯에서도 도시를 확인할 수 있게 한다. |
| 2 | 오늘 화면의 요일 품목 사진은 한 장이 188pt다. 제주시 일요일은 품목 세 가지 중 일부가 옆으로 밀린다. | 품목이 한 개일 때는 넉넉하게, 두세 개일 때는 이름과 사진을 한 화면에 맞춘다. 큰 글씨에서는 세로 목록으로 바꾼다. |
| 3 | 작은 위젯에서 여러 사진은 겹치고, 주간 화면은 이름 없이 사진만 나열한다. | 작은 위젯은 품목명을 우선하고 사진은 대표 한 장으로 줄인다. 주간에는 ‘목 · 종이, 비닐’처럼 이름을 붙이고 오늘 행을 글자로도 표시한다. |
| 4 | 상단에서 작은 날짜, 상태, 매일 품목이 비슷한 무게로 보인다. 입체 사진의 그림자와 유리 효과도 겹친다. | ‘지금 배출 가능’ 또는 ‘오후 3시부터’를 제목으로 두고 마감 시각을 바로 아래 둔다. 제주 느낌이 나는 현무암 사진과 청록 배경을 살리고, 주황은 현재 상태와 선택에 집중한다. 본문과 보조 정보는 시스템 글자 스타일로 확장한다. |
| 5 | 처음 도시 선택 뒤 알림과 위젯 사용법 두 단계를 더 지나야 첫 일정을 본다. | 도시 선택 직후 오늘 화면을 보여 주고, 위젯 추가 방법은 다시 열 수 있는 안내로 둔다. 알림 권한은 이용자가 관심 품목을 고를 때 요청한다. |

2026년 11월 28일 두 시청의 요일표를 대조했다. 제주시의 기본 배출시간은 15시부터 다음 날 4시까지이며 음식물 종량기는 24시간이다. 서귀포시의 공식 요일표에서는 모든 클린하우스의 동일 운영시간을 확인할 수 없었다. 두 시의 공식 안내는 앱 설정에서도 확인할 수 있다. [제주시 요일별 배출 안내](https://www.jejusi.go.kr/field/eco/weekwaste.do) · [서귀포시 생활쓰레기 안내](https://www.seogwipo.go.kr/recycle/index.htm)
