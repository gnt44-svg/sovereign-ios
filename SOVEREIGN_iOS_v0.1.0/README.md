# SOVEREIGN — Personal Toolkit v0.1.0

SwiftUI 기반 iOS 16 이상 개인용 앱. 외부 서버나 웹뷰 없이 Swift로 연산하며 운동 기록, 메모, 할 일은 UserDefaults(@AppStorage)에 저장합니다. 실제 개인정보나 사내 자료는 포함하지 않았습니다.

## Windows에서 iPhone용 앱 만들기

1. GitHub에 새 저장소 `sovereign-ios`를 만듭니다. 공개 저장소의 표준 GitHub Actions 러너는 무료이며, 비공개 저장소는 사용량/과금 한도를 확인하세요. 기존 THERMO SAFETY 저장소는 건드리지 마세요.
2. 이 압축을 풀고 `App`, `Tests`, `project.yml`, `README.md`를 저장소 루트에 업로드합니다. `.github/workflows/build.yml`도 동일한 경로에 추가합니다. 브라우저에서 숨김 폴더가 업로드되지 않으면 Add file → Create new file로 `.github/workflows/build.yml`을 만들어 원본 내용을 붙여넣습니다.
3. Actions → Build personal iOS IPA → Run workflow. 완료되면 Artifacts에서 `Sovereign-unsigned-IPA`를 내려받아 압축을 풀면 `Sovereign-unsigned.ipa`가 있습니다. 빌드가 실패하면 실패한 단계의 로그를 확인합니다.
4. Windows에 AltServer / iPhone에 AltStore Classic을 공식 안내에 따라 설치합니다: https://faq.altstore.io/altstore-classic/how-to-install-altstore-windows
5. IPA를 iPhone의 파일 앱에 전송하고 AltStore의 My Apps → +에서 선택하여 설치합니다. Apple 계정으로 서명해야 합니다. Apple 계정 정보나 서명 비밀정보를 GitHub에 올리지 마세요. 무료 개인 서명은 7일마다 갱신해야 합니다. 필요한 경우 iOS 개발자 모드 및 기기 신뢰 설정은 공식 가이드를 따릅니다.
6. 앱이 실행되면 비행기 모드에서 각 계산 기능과 저장 기록을 확인합니다.

## Mac이 있는 경우

`brew install xcodegen` → 이 폴더에서 `xcodegen generate` → `Sovereign.xcodeproj`를 Xcode에서 열기 → Signing & Capabilities에서 본인의 Personal Team 선택 및 고유 Bundle Identifier 지정 → 연결한 iPhone을 선택하고 Run.

## 기능 및 제한

- 체감온도: 기존 THERMO SAFETY v1.2.7 산식, 31/33/35/38℃ 참고 분류. 이번 버전은 보수적으로 기온 20~50℃, 상대습도 5~99%만 허용합니다. 100%와 범위 밖은 계산하지 않습니다. 작업 가능 여부를 판정하지 않습니다.
- WBGT: 직접 측정한 자연습구온도, 흑구온도, 필요 시 건구온도를 사용합니다. 일반 기온/습도만으로 WBGT를 대체하지 않습니다. 공식 기준과 계측기 사용 절차가 우선입니다. 참고: https://www.osha.gov/otm/section-3-health-hazards/chapter-4
- 운동: Epley 1RM(1회는 입력 중량 그대로, 2~15회는 공식 적용), 총 볼륨, 날짜별 기록. 기록은 왼쪽으로 밀어 삭제할 수 있습니다.
- 재무: 고정금리 원리금균등상환, 월 납입, 총 이자 및 총 상환액. 수수료, 세금, 거치기간, 일할 계산은 제외합니다.
- 공학: 압력, 길이, 체적, 유량 변환.
- 메모/할 일: 기기 내 저장. 암호화 금고가 아니며 앱 삭제 시 데이터 손실 가능. 기기 백업 정책에 따라 백업될 수 있습니다. 민감정보는 입력하지 마세요. 별도 백업/내보내기는 아직 없습니다.

## 검증 범위

Linux Swift에서 계산 코어 컴파일 및 단위 테스트, SwiftUI 파일 문법 파싱을 수행했습니다. iOS SDK/Xcode가 없는 환경이므로 전체 iOS 빌드, 서명 및 실제 기기 설치는 수행하지 않았습니다. 자동 빌드 워크플로는 실행 전 상태입니다.

Apple 개인 계정 안내: https://developer.apple.com/help/account/basics/about-your-developer-account/
GitHub Actions 과금: https://docs.github.com/en/actions/concepts/billing-and-usage

기존 Python 체감온도 산식과 기온 0.1℃ 간격·습도 1% 간격 28,595개 입력 조합을 비교하여 소수점 첫째 자리 결과가 모두 일치했습니다. 이 비교는 산식 이식 검증이며 실제 측정 정확도 또는 공식 안전 기준 적합성 검증이 아닙니다.
