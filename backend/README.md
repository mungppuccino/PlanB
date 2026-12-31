# TipsyDiet Backend

식단·주류 칼로리 관리 앱 **TipsyDiet(TipsyCut)** 의 백엔드 서버입니다. 사용자 계정, 식단/음주 기록, 음식 검색, 안주·식단 추천을 제공하고, 음식 사진 분석은 별도의 Python AI 서버(FastAPI)로 중계합니다.

## 기술 스택

- Java 21, Spring Boot 3.3.5 (Web, WebFlux, Data JPA)
- MySQL 8, Hibernate(`ddl-auto=update`)
- Gradle (Wrapper 포함), BCrypt(`spring-security-crypto`)

## 주요 기능

| 영역 | 설명 |
|---|---|
| 사용자 | 회원가입, 로그인, 프로필 조회·수정 (비밀번호는 BCrypt 해시) |
| 식단·음주 기록 | 식단 기록 CRUD, 음주 기록 |
| 음식 검색 | 식품의약품안전처 식품영양성분 DB(공공데이터포털) 조회 |
| 음식 분석 | 사진을 AI 서버로 전달하고 결과 반환 |
| 추천 | 술 종류별 안주 추천, 식단 추천 (태그·칼로리 점수 + 사용자 반응 피드백 학습) |

## 추천 알고리즘 요약

- 점수 = 태그 + 칼로리 + 단백질 + 식단 유형 + 오늘 먹은 메뉴 + 반복 노출 + 개인화
- 상위 10개 후보에서 소프트맥스(T=3.0)로 선택, 10%는 무작위 탐색
- 사용자 반응(기록 +1.0, 건너뜀 −0.4)을 태그·메뉴 가중치로 저장, 30일 반감기로 감쇠
- 추천 이력은 `recommendation_events`, 가중치는 `user_preferences` 테이블에 저장
- 메뉴 데이터: `src/main/resources/diet_menu_seed.json` (서버 시작 시 `diet_menus`에 반영)

## 프로젝트 구조

```
src/main/java/com/example/diettotalbackend/
├── controller/   REST API
├── service/      비즈니스 로직 (MenuScorer, RecommendationFeedbackService 등)
├── repository/   JPA 리포지토리
├── entity/       JPA 엔티티
├── dto/          요청·응답 객체
└── config/       시드 로더, 비밀번호 설정
src/main/resources/
├── application.properties
└── diet_menu_seed.json
```

## 실행 방법

### 1. 준비물

- JDK 21
- MySQL 8 (데이터베이스 하나 생성: 예 `dietapp`)

### 2. 환경변수 설정

비밀 값은 코드에 넣지 않고 환경변수로 주입합니다.

| 변수 | 필수 | 설명 |
|---|---|---|
| `DB_URL` | O | 예: `jdbc:mysql://localhost:3306/dietapp?serverTimezone=Asia/Seoul` |
| `DB_USERNAME` | O | MySQL 사용자 |
| `DB_PASSWORD` | O | MySQL 비밀번호 |
| `MFDS_API_KEY` | 선택 | 공공데이터포털 식품영양성분 API 키 (없으면 해당 검색만 꺼짐) |
| `SPOONACULAR_API_KEY` | 선택 | Spoonacular API 키 (없으면 해당 기능만 꺼짐) |
| `AI_SERVER_URL` | 선택 | AI 서버 주소 (기본 `http://127.0.0.1:8000`) |

예시 (macOS/Linux):

```bash
export DB_URL="jdbc:mysql://localhost:3306/dietapp?serverTimezone=Asia/Seoul"
export DB_USERNAME="root"
export DB_PASSWORD="<비밀번호>"
```

### 3. 서버 실행

```bash
./gradlew bootRun
```

처음 실행하면 Hibernate가 테이블을 만들고, `diet_menu_seed.json`의 메뉴가 `diet_menus`에 들어갑니다. 기본 포트는 8080입니다.

## API 개요

| 메서드 | 경로 | 설명 |
|---|---|---|
| POST | `/api/users/signup`, `/api/users/login` | 가입, 로그인 |
| GET/PUT | `/api/users/profile`, `/api/users/update` | 프로필 조회·수정 |
| POST/GET/PUT/DELETE | `/api/diet/log` | 식단 기록 |
| POST | `/api/drinks/log` | 음주 기록 |
| POST | `/api/food/upload` | 음식 사진 분석 요청 |
| GET | `/api/food/search` | 식품 영양성분 검색 |
| GET | `/api/recommendation/random`, `/pairing` | 식단·안주 추천 |

요청·응답 형식은 `controller/`와 `dto/`를 참고하세요.

## 관련 저장소

- iOS 앱 (SwiftUI): 【링크】
- AI 서버 (FastAPI): 【링크】

## 참고

- 추천 알고리즘 검증용 가상 사용자 시뮬레이터는 `rec_simulator.py`로 별도 관리합니다. 【필요하면 `tools/` 폴더에 포함】
- 졸업작품 프로젝트입니다.
