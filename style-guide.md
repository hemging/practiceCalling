# greedy bag — iOS Design Style Guide

---

## 1. Color System

| 토큰 이름 | HEX | 용도 |
|---|---|---|
| `bg-base` | `#0F0F0F` | 앱 전체 배경 |
| `surface-card` | `#303030` | 카드, 시트, 입력 필드 배경 |
| `accent` | `#89E900` | CTA 버튼, 완료 뱃지, 강조 아이콘 |
| `text-primary` | `#F5F5F0` | 본문 · 제목 · 주요 라벨 |
| `text-secondary` | `#888888` | 부제목, 날짜, 힌트, placeholder |
| `destructive` | `#FF4444` | 삭제 버튼, 오류 메시지 |
| `text-on-accent` | `#0F0F0F` | accent 배경 위 텍스트 |
| `divider` | `#1E1E1E` | 구분선 |
| `overlay-dim` | `rgba(0,0,0,0.6)` | 모달 · 시트 배경 딤 |
| `surface-elevated` | `#3A3A3A` | 드롭다운, 툴팁 |

**원칙**
- `accent`는 한 화면에 최대 1개 요소에만 사용
- 정보성 텍스트에 accent 사용 금지 — CTA·완료·뱃지 전용
- 그림자 대신 `surface-card` 색 대비로 카드 구분

---

## 2. Typography

SF Pro 단일 패밀리. Display 계열은 36pt 이상, 그 외는 Text 계열.

| 레벨 | 크기 | Weight | Letter Spacing | 사용처 |
|---|---|---|---|---|
| `display-xl` | 40pt | Bold 700 | −0.5pt | 저장 완료 화면 주요 숫자 |
| `display-lg` | 32pt | Bold 700 | −0.4pt | 월별 합계 금액 |
| `title-1` | 28pt | Semibold 600 | −0.3pt | 화면 제목 |
| `title-2` | 22pt | Semibold 600 | −0.2pt | 섹션 헤더 |
| `headline` | 17pt | Semibold 600 | 0pt | 카드 가격, 주요 라벨 |
| `body` | 17pt | Regular 400 | 0pt | 일반 본문 |
| `subhead` | 15pt | Regular 400 | 0pt | 카드 날짜, 부가 정보 |
| `footnote` | 13pt | Regular 400 | 0pt | 힌트, 캡션 |
| `caption` | 12pt | Regular 400 | +0.2pt | 뱃지 내부 텍스트 |

**원칙**
- Dynamic Type 지원
- 가격 숫자는 항상 `headline` 이상, `text-primary`
- `text-secondary`는 `subhead` / `footnote` 레벨에만 허용

---

## 3. Button Styles

### Primary (메인 CTA)
| 항목 | 값 |
|---|---|
| 배경 | `#89E900` |
| 텍스트 | `#0F0F0F` |
| 폰트 | Semibold 17pt |
| 높이 | 56pt |
| Corner Radius | 14pt |
| Disabled | 40% opacity |

### Secondary
| 항목 | 값 |
|---|---|
| 배경 | `#303030` |
| 텍스트 | `#F5F5F0` |
| 폰트 | Semibold 17pt |
| 높이 | 56pt |
| Corner Radius | 14pt |
| Disabled | 40% opacity |

### Destructive
| 항목 | 값 |
|---|---|
| 배경 | `rgba(255,68,68,0.15)` |
| 텍스트 | `#FF4444` |
| 폰트 | Semibold 17pt |
| 높이 | 56pt |
| Corner Radius | 14pt |

### Ghost (텍스트 전용)
| 항목 | 값 |
|---|---|
| 배경 | 투명 |
| 텍스트 | `#888888` |
| 폰트 | Regular 17pt |
| 높이 | 44pt |
| 사용처 | "나중에", "건너뛰기", 취소성 링크 |

**원칙**
- 버튼 좌우 padding: 20pt, Full-width 권장
- 탭 피드백: `scaleEffect(0.97)` + 100ms ease-in-out

---

## 4. Card Component

### 기본 상태
```
┌──────────────────────────────────┐
│  [사진 80×80pt, radius 10pt]      │
│                                  │
│  ₩38,000  (headline / primary)   │
│  2026.05.05  (footnote / secondary) │
└──────────────────────────────────┘
```

| 항목 | 값 |
|---|---|
| 카드 배경 | `#303030` |
| Corner Radius | 16pt |
| 내부 Padding | 16pt |
| 사진 크기 | 80×80pt, radius 10pt |
| 사진-텍스트 간격 | 12pt |
| 최소 높이 | 112pt |

### 구매 완료 상태
- 사진 위 `rgba(0,0,0,0.5)` 오버레이 + `checkmark.circle.fill` 24pt, accent 색 중앙 배치
- 가격 텍스트: `text-secondary` (#888888)로 변경
- 카드 전체 opacity: 0.7

### 방금 저장 강조 상태
- 카드 border: 1.5pt solid `#89E900`
- 카드 배경: `#303030` 유지
- 강조 상태는 3초 후 border가 사라지는 fade 애니메이션

---

## 5. Spacing & Layout

### Spacing 토큰
| 토큰 | 값 | 사용처 |
|---|---|---|
| `xs` | 4pt | 아이콘-라벨 간격 |
| `sm` | 8pt | 카드 내부 관련 요소 간 |
| `md` | 16pt | 카드 내부 padding |
| `lg` | 24pt | 섹션 간 간격 |
| `xl` | 40pt | 화면 상단 여백 |

### 화면 레이아웃
- 좌우 margin: **20pt**
- 카드 간 vertical gap: **12pt**
- 하단: `safeAreaInset(edge: .bottom)` 기준, 추가 padding 없음
- 카메라 화면: 전체 화면 사용, UI 오버레이만 Safe Area 내 배치

---

## 6. Icons (SF Symbols)

크기 2단계만 허용: **20pt** (인라인), **24pt** (주요 액션)
weight: `regular` 고정

| 용도 | SF Symbol | 크기 | 색상 |
|---|---|---|---|
| 카메라 (홈 CTA) | `camera.fill` | 24pt | `text-on-accent` |
| 사진 선택 | `photo.on.rectangle` | 24pt | `text-primary` |
| 구매 완료 체크 | `checkmark.circle.fill` | 24pt | `accent` |
| 삭제 | `trash` | 20pt | `destructive` |
| 월 이전/다음 | `chevron.left` / `chevron.right` | 20pt | `text-secondary` |
| 빈 상태 | `bag` | 48pt | `text-secondary` |
| 권한 거부 | `camera.slash` | 48pt | `text-secondary` |
| 설정 이동 | `arrow.right.circle` | 20pt | `accent` |

---

## 7. Screen-by-Screen

### 홈 (카메라 진입)
- 배경: `bg-base`, 전체 화면
- 중앙/하단: Primary 버튼 1개 `카메라로 기록` — accent 배경 + camera.fill
- 우상단: 목록 이동 Ghost 버튼
- 텍스트 최소화

### 가격 입력
- 중앙: 가격 입력 필드 — `display-lg`, `text-primary`, cursor accent
- 필드 배경: `surface-card`, radius 14pt, 높이 72pt
- placeholder: `0` — `text-secondary`
- 하단: Primary 버튼 `저장` — full-width
- 키패드: 시스템 숫자 키패드 (커스텀 금지)

### 저장 완료 화면
- 중앙 상단: `checkmark.circle.fill` 48pt, accent, 0.3s 스프링 애니메이션
- 저장 금액: `display-xl` / Bold / `text-primary`
- 서브: `subhead` / `text-secondary`
- 하단: Ghost 버튼 `닫기` 또는 1.5초 후 목록 자동 이동
- accent 사용 1회 (checkmark만)

### 목록 (월 단위)
- 상단: 월 선택 — `title-2` + 좌우 chevron
- 월 합계: `display-lg` / Bold
- 카드 리스트: 20pt margin, 12pt gap
- 구매 완료 카드: opacity 0.7 + 오버레이
- 섹션 구분선 없음

### Empty State
- `bag` 48pt / `text-secondary`
- 타이틀: `title-2` / `text-primary` / "아직 기록이 없어요"
- 설명: `body` / `text-secondary`
- 하단: Primary 버튼 `첫 번째 물건 기록하기`
- 일러스트 금지 — 텍스트 + 아이콘만

### 카메라 권한 거부
- `camera.slash` 48pt / `text-secondary`
- 타이틀: `title-2` / "카메라 접근이 필요해요"
- 하단: Primary 버튼 `설정 열기`
- 아래: Ghost 버튼 `사진 보관함에서 선택`

---

## 8. Tone & Manner

**"군더더기 없이, 기록은 빠르게, 숫자는 크게 — 쓸수록 손에 익는 다크 미니멀."**

---

*greedy bag iOS Design Style Guide v1.0 — 2026.05.05*
