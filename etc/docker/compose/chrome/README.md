# Chrome (Docker Compose)

AI 에이전트가 CDP(Chrome DevTools Protocol)로 제어할 Chromium 을 원하는 개수만큼 상시 기동합니다.
`jlesage/chromium` 이미지를 그대로 사용하며, 프록시는 없습니다.

## 기동

```bash
# ./generate-compose [개수=3] [첫 CDP 포트=9222] [첫 웹 포트=5810]
./generate-compose 5
docker compose up -d --wait
```

| 서비스     | CDP                     | 웹 화면                          | 프로필 볼륨       |
|------------|-------------------------|----------------------------------|-------------------|
| `chrome-1` | `http://127.0.0.1:9222` | `http://chrome-1.localhost:5810` | `chrome_config-1` |
| `chrome-2` | `http://127.0.0.1:9223` | `http://chrome-2.localhost:5811` | `chrome_config-2` |
| ...        | ...                     | ...                              | ...               |

웹 화면으로 에이전트의 작업을 지켜보거나, 로그인처럼 사람이 해야 하는 일을 대신할 수 있습니다.
계정은 `generate-compose` 가 처음 실행될 때 `web-auth.env` 에 만듭니다. 비밀번호를 바꾸려면 이 파일을 고치고 `docker compose up -d` 를 실행하세요.

쿠키는 포트를 구분하지 않으므로 `127.0.0.1` 로 접속하면 인스턴스끼리 로그인이 서로 풀립니다. 위 표처럼 이름을 다르게 하여 접속하세요.

## 개수 변경

```bash
./generate-compose 3
docker compose up -d --wait --remove-orphans
```

개수를 줄여도 제외된 인스턴스의 프로필 볼륨은 남아 있어서 다시 늘리면 이어서 사용합니다.

## Claude Code 에서 연결

인스턴스마다 MCP 서버를 하나씩 등록합니다.

```bash
claude mcp add chrome-1 -- npx -y chrome-devtools-mcp@latest --browser-url=http://127.0.0.1:9222
claude mcp add chrome-2 -- npx -y chrome-devtools-mcp@latest --browser-url=http://127.0.0.1:9223
```

Playwright MCP 는 `npx -y @playwright/mcp@latest --cdp-endpoint http://127.0.0.1:9222` 를 사용합니다.

CDP 는 `Host` 헤더가 IP 또는 `localhost` 일 때만 응답하므로 `chrome-1:9222` 같은 이름으로는 접속할 수 없습니다.

## 관리

```bash
docker compose ps         # 상태 확인
docker compose restart    # 재시작 (포트와 프로필 유지)
docker compose down       # 중지 (프로필 유지)
docker compose down -v    # 중지하고 프로필까지 삭제
```

화면 크기, 시간대, 이미지 태그는 `DISPLAY_WIDTH`, `DISPLAY_HEIGHT`, `TZ`, `CHROMIUM_VERSION` 환경 변수로 바꿉니다.

## 주의

- CDP 에는 인증이 없어서 접속하는 누구나 브라우저와 로그인 세션을 제어할 수 있습니다. 웹 화면의 비밀번호도 HTTP 로 전송됩니다.
  기본값은 `127.0.0.1` 입니다. `BIND_ADDRESS=0.0.0.0 ./generate-compose` 는 신뢰하는 네트워크에서만 사용하세요.
- 인스턴스마다 네트워크를 분리하여 서로 접속할 수 없습니다. 호스트와 내부망으로 나가는 접속은 막지 않습니다.
- Chromium 샌드박스는 `SYS_ADMIN` 권한 없이 켭니다.
  - `chrome.seccomp.json`: Docker 기본 프로필([moby/profiles](https://github.com/moby/profiles))에 `clone`, `unshare` 허용만 추가했습니다.
  - `check-pid-namespace.sh`: 이미지의 사전 검사를 대체하여 `--no-sandbox` 가 붙지 않게 합니다.
  - 이미지를 업데이트한 뒤에는 웹 화면에서 `chrome://sandbox` 를 열어 `You are adequately sandboxed.` 가 나오는지 확인하세요.
- `deploy.replicas` 와 포트 범위(`9222-9231:9222`)를 쓰지 않는 이유: Docker 가 범위 안에서 포트를 순환 할당하므로
  재시작할 때마다 포트가 바뀌고 프로필과의 짝도 어긋납니다.
