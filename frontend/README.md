# TipsyCut iOS App

식단·주류 칼로리 관리 앱 **TipsyDiet(TipsyCut)** 의 iOS 클라이언트입니다. SwiftUI로 작성했고, 음식 사진 분석·식단/음주 기록·추천은 백엔드(Spring Boot) API를 호출합니다.

## 주요 기능

| 영역 | 설명 |
|---|---|
| 로그인·회원가입 | 계정 생성, 프로필 입력, 로그인한 계정으로 기록 저장 |
| 음식 | 사진 촬영 → AI 서버 분석(음식 종류·무게·칼로리·탄단지), 직접 검색·수동 입력, 분량 조절, 식단 기록 수정 |
| 음주 | 소주·맥주·위스키·와인·막걸리·하이볼별 기록, 병/잔 단위 입력 |
| 추천 | 술 종류별 안주 추천, 식단 유형별 추천 (사용자 반응이 다음 추천에 반영됨) |
| 운동 | 운동 선택·실시간 진행·분석 화면 |
| 소셜 | 캘린더, 일별 기록 보기 |
| 홈 | 하루 섭취 칼로리 요약 |

## 기술 스택

- Swift 5, SwiftUI
- 최소 iOS 18.5, Xcode 16 이상 【작성자 확인: 실제로 빌드한 Xcode 버전】
- 외부 라이브러리 없음 (Swift Package·CocoaPods 미사용) 【작성자 확인】

## 폴더 구성

```
frontend/
└── TipsyCut/
    ├── TipsyCut.xcodeproj
    └── TipsyCut/
        ├── TipsyCutApp.swift      # 앱 진입점
        ├── TabbarView.swift       # 탭 구성
        ├── LoginView.swift, SignUpProfileView.swift
        ├── HomeView.swift
        ├── Food*View.swift, ManualFoodEntryView.swift, ServingsliderView.swift
        ├── Drink*View.swift       # 술 종류별 화면
        ├── Exercise*View.swift
        ├── Social*View.swift
        ├── NetworkManager.swift   # 백엔드 API 호출
        ├── CurrentUser.swift      # 로그인한 사용자 ID 관리
        ├── models.swift, foodstruct.swift, nutrition.swift, Drinkspec.swift
        └── Assets.xcassets
```

## 실행 방법

1. Mac에서 Xcode로 `TipsyCut/TipsyCut.xcodeproj`를 엽니다.
2. Signing & Capabilities에서 본인 Apple 계정(Team)을 선택합니다. 저장소의 Team ID와 Bundle ID는 원 개발자의 값이라 그대로는 서명되지 않을 수 있습니다.
3. 서버 주소를 설정합니다(아래).
4. 시뮬레이터 또는 실기기를 선택하고 Run(⌘R)합니다. 카메라 촬영은 실기기에서 확인하세요.

### 서버 주소 설정

`NetworkManager.swift`의 `baseURL`에 백엔드 주소를 넣습니다.

```swift
let baseURL = "https://<서버 주소>/api"
```

개발 중에는 ngrok 터널 주소를 사용했습니다. 이 주소는 터널을 다시 열면 바뀌므로, 실행 전에 본인 서버 주소로 바꿔야 합니다. 백엔드와 AI 서버 실행 방법은 각 저장소의 README를 참고하세요.

## 관련 저장소

- 백엔드(Spring Boot): `../backend`
- AI 서버(FastAPI): `../ai-server`

## 참고

- 졸업작품 프로젝트입니다.
