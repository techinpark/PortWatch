<p align="center">
  <img src="https://img.icons8.com/sf-regular-filled/96/network-card.png" width="80" alt="PortWatch Icon"/>
</p>

<h1 align="center">PortWatch</h1>

<p align="center">
  로컬 서비스 포트를 모니터링하는 가벼운 macOS 메뉴바 앱
</p>

<p align="center">
  <a href="https://github.com/techinpark/PortWatch/releases/latest"><img src="https://img.shields.io/github/v/release/techinpark/PortWatch?style=flat-square" alt="Release"></a>
  <img src="https://img.shields.io/badge/platform-macOS%2014.0%2B-blue?style=flat-square" alt="Platform">
  <img src="https://img.shields.io/badge/swift-6.0-orange?style=flat-square" alt="Swift">
  <a href="LICENSE"><img src="https://img.shields.io/github/license/techinpark/PortWatch?style=flat-square" alt="License"></a>
</p>

<p align="center">
  <a href="README.md">English</a>
</p>

---

## PortWatch란?

여러 개발 서버를 동시에 실행하다 보면 어떤 포트에서 뭐가 돌아가는지 헷갈리기 마련입니다. **PortWatch**는 메뉴바에 조용히 상주하면서 활성 서비스 포트를 한눈에 보여줍니다.

서비스를 클릭하면 바로 브라우저에서 열 수 있고, 프로세스 상세 정보 확인, 네트워크 연결 조회, 서비스 중지까지 메뉴바에서 모두 가능합니다.

## 주요 기능

- **실시간 포트 모니터링** — 5초 간격으로 TCP 리스닝 포트 스캔
- **스마트 서비스 감지** — Next.js, Vite, Django, Redis, PostgreSQL 등 20개 이상 서비스 자동 인식
- **프로젝트 감지** — 각 서비스가 어느 프로젝트 디렉토리에서 실행 중인지 표시
- **원클릭 브라우저 열기** — 서비스 클릭 시 `localhost:PORT` 바로 열기
- **프로세스 관리** — 메뉴바에서 직접 서비스 중지 또는 강제 종료
- **타입별 그룹핑** — Web Apps, API Servers, Databases, Others로 분류
- **상태 표시** — 녹색 점으로 활성 서비스 한눈에 파악
- **가벼운 앱** — 네이티브 SwiftUI, 최소 리소스 사용

## 설치 방법

### Homebrew (권장)

```bash
brew tap techinpark/tap
brew install --cask portwatch
```

### 직접 다운로드

[Releases](https://github.com/techinpark/PortWatch/releases/latest) 페이지에서 최신 `.zip` 파일을 다운로드한 후, 압축을 풀고 `PortWatch.app`을 `/Applications` 폴더로 드래그하세요.

### 소스에서 빌드

[XcodeGen](https://github.com/yonaskolb/XcodeGen)과 Xcode 16 이상이 필요합니다.

```bash
git clone https://github.com/techinpark/PortWatch.git
cd PortWatch
xcodegen generate
open PortWatch.xcodeproj
```

이후 `Cmd + R`로 빌드 및 실행하세요.

## 사용법

1. PortWatch를 실행하면 메뉴바에 네트워크 아이콘이 나타납니다
2. 아이콘을 클릭하면 타입별로 그룹핑된 활성 서비스 목록이 표시됩니다
3. 서비스에 마우스를 올리면 빠른 액션 버튼이 나타납니다:
   - **Safari 아이콘** — 브라우저에서 열기
   - **복사 아이콘** — URL 클립보드 복사
   - **... 메뉴** — 프로세스 상세, 네트워크 연결, 중지/강제 중지
4. **Settings**에서 새로고침 간격과 필터를 설정할 수 있습니다

## 지원 서비스

| 타입 | 서비스 |
|------|--------|
| **Web Apps** | React, Next.js, Vite, Angular, Parcel, Expo, Metro |
| **API Servers** | Django, FastAPI, Flask, Express, Phoenix, Spring, Nginx |
| **Databases** | PostgreSQL, MySQL, Redis, MongoDB, RabbitMQ, Elasticsearch |

PortWatch는 프로세스명과 포트 번호 조합으로 서비스를 감지합니다. 인식되지 않는 서비스도 "Other Services"에 표시됩니다.

## 요구 사항

- macOS 14.0 (Sonoma) 이상
- 포트 스캔을 위해 `lsof`에 접근해야 하므로 앱 **샌드박스 외부**에서 실행됩니다

## 기여하기

기여를 환영합니다! 다음과 같이 참여해주세요:

1. 레포지토리를 Fork합니다
2. 기능 브랜치를 생성합니다 (`git checkout -b feature/amazing-feature`)
3. 변경사항을 커밋합니다 (`git commit -m 'feat: add amazing feature'`)
4. 브랜치에 Push합니다 (`git push origin feature/amazing-feature`)
5. Pull Request를 생성합니다

## 라이선스

이 프로젝트는 MIT 라이선스로 배포됩니다. 자세한 내용은 [LICENSE](LICENSE) 파일을 참조하세요.

## 개발자

**techinpark** — [@techinpark](https://github.com/techinpark)
