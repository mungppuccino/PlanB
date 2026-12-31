# TipsyDiet AI Server

음식 사진을 받아 **음식 종류를 분류**하고 **무게·칼로리·탄단지**를 추정하는 FastAPI 서버입니다. TipsyDiet 백엔드(Spring Boot)가 이 서버로 사진을 중계합니다.

## 동작 흐름

1. **숟가락 검출** (YOLOv8-seg): 숟가락 길이(220 mm)를 기준 물체로 삼아 픽셀당 mm 스케일을 구합니다.
2. **음식 영역 분할** (YOLOE): 텍스트 프롬프트로 음식과 그릇을 구분해 음식 마스크만 얻습니다.
3. **음식 분류** (DINOv2 + 분류 헤드): 분할된 영역을 9종으로 분류하고, 확신도 0.80 미만은 제외합니다.
4. **무게·칼로리 추정**
   - 단일 식재료(방울토마토, 삶은계란, 닭가슴살, 고구마, 바나나): 마스크 면적 × 두께 × 형상 계수 × 밀도로 무게를 구하고, 가식부 기준 칼로리를 계산합니다.
   - 복합 음식(닭가슴살샐러드, 포케, 그릭요거트, 샌드위치): 부피 추정이 어려워 메뉴별 1인분 기준값을 반환합니다.
   - 숟가락이 없으면 단일 식재료는 기본 분량 기준값과 함께 "숟가락을 놓으면 더 정확하다"는 안내를 반환합니다.

영양 성분 기준값은 농촌진흥청 농식품올바로(단일 식재료)와 식품의약품안전처 식품영양성분 DB(복합 음식)를 사용했습니다.

## 분류 대상 (9종)

방울토마토, 삶은계란, 닭가슴살, 고구마, 바나나, 닭가슴살샐러드, 포케, 그릭요거트, 샌드위치

## 폴더 구성

```
ai-server/
├── main.py                       # FastAPI 서버
├── requirements.txt
├── dinov2_food_classifier.pth    # 학습된 분류 헤드 (DINOv2 백본은 실행 시 다운로드)
└── training/
    ├── dinov2.ipynb              # 분류기 학습 노트북
    ├── download_dataset.py
    └── organize_data.py
```

## 설치

Python 3.11에서 개발·테스트했습니다.

```bash
python -m venv .venv
# Windows
.venv\Scripts\activate
# macOS / Linux
source .venv/bin/activate

# GPU(CUDA 12.1)를 쓰는 경우, torch를 먼저 설치
pip install torch==2.5.1 torchvision==0.20.1 --index-url https://download.pytorch.org/whl/cu121

# 나머지 패키지 설치
pip install -r requirements.txt
```

CPU만 쓰는 환경은 첫 설치 줄 없이 `pip install -r requirements.txt`만 실행하면 됩니다. GPU가 없으면 CPU로 동작하지만 느립니다. YOLOE 실행 중 `clip` 관련 오류가 나면 `pip install git+https://github.com/ultralytics/CLIP.git`를 실행하세요.

### 모델 파일

저장소에는 용량 때문에 아래 파일이 포함되어 있지 않습니다. 서버를 처음 실행할 때 필요한 가중치를 내려받습니다. 인터넷 연결이 필요합니다. 【작성자 확인: 자동 다운로드가 되는지 새 환경에서 실행해 보고 문구를 맞추세요. 안 되면 아래 파일을 직접 `ai-server/`에 두도록 안내】

| 파일 | 용도 |
|---|---|
| `yolov8n-seg.pt` | 숟가락 검출 (환경변수 `SPOON_WEIGHTS`로 변경 가능) |
| `yoloe-v8s-seg.pt` | 음식·그릇 분할 |
| `dinov2_food_classifier.pth` | 음식 분류 헤드 (저장소에 포함) |

## 실행

```bash
python main.py
```

기본 주소는 `http://0.0.0.0:8000`입니다. 자동 문서는 `http://localhost:8000/docs`에서 볼 수 있습니다.

백엔드(Spring Boot)에서는 환경변수 `AI_SERVER_URL`로 이 서버 주소를 지정합니다(기본 `http://127.0.0.1:8000`).

## API

### `POST /analyze-food/`

`multipart/form-data`

| 필드 | 타입 | 설명 |
|---|---|---|
| `file` | 이미지 파일 | 음식 사진 (숟가락을 함께 찍으면 무게 추정 정확도 상승) |
| `thickness` | float (선택) | AR 실측 두께(cm). 기본 0이며 현재 구현은 식재료별 표준 두께를 우선 사용 |

응답 예시 (값은 예시입니다)

```json
{
  "status": "success",
  "scale_mm_per_px": 0.5123,
  "spoon_length_px": 429.5,
  "spoon_detected": true,
  "results": [
    {
      "food_name": "바나나",
      "weight_g": 118.4,
      "calories_kcal": 59.3,
      "shape_type": "볼록형",
      "carbs_g": 15.4,
      "protein_g": 0.9,
      "fat_g": 0.2
    }
  ]
}
```

숟가락이 없는 단일 식재료 결과에는 `message` 필드(숟가락 안내)가 추가됩니다.

## 한계

- 무게는 사진 속 숟가락 길이를 기준으로 한 추정치이며 실제와 차이가 날 수 있습니다. 바나나와 고구마에서만 실측과 비교했습니다.
- 분류기는 9종만 인식하고, 직접 촬영한 소규모 데이터셋(학습 377장, 검증 111장)으로 학습했습니다.
- 복합 음식은 실제 양과 관계없이 1인분 기준값을 반환합니다.
- 영양 성분은 DB의 대표값이라 제품·조리법에 따라 실제와 다를 수 있습니다.

## 관련 저장소

- 백엔드(Spring Boot): `../backend`
- iOS 앱(SwiftUI): `../frontend`
