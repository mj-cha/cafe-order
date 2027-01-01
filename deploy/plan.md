# 오즈 카페 배포 계획 (DAY61)

지금 카페는 내 컴퓨터에서만 열립니다. DAY62부터는 인터넷에 있는 다른 컴퓨터에서 켭니다. 그 전에 무엇을 어디에 둘지, 그러면 어떤 주소가 바뀌는지 정리합니다.

## 1. 무엇을 어디에 두나

| 무엇 | 지금 켜는 곳 | AWS에 배포하면 | DAY62~65에 해 볼 곳 |
|---|---|---|---|
| 화면 파일 (`npm run build`로 만든 dist) | 내 컴퓨터의 5173 포트 | S3 | GitHub Codespaces |
| API 서버 (`server` 폴더) | 내 컴퓨터의 8081 포트 | EC2 | GitHub Codespaces |
| 메뉴 · 주문 · 회원 | TiDB Cloud | TiDB Cloud 그대로 | TiDB Cloud 그대로 |
| 메뉴 캐시 · 로그인 세션 | Redis Cloud | Redis Cloud 그대로 | Redis Cloud 그대로 |

## 2. 메뉴 페이지를 열 때 오가는 요청

1. 브라우저가 화면 파일을 받습니다. 지금은 http://localhost:5173 에서 받습니다.
2. 받은 화면의 JavaScript가 API 서버에 메뉴를 요청합니다. 지금은 http://localhost:8081/menus 입니다.
3. API 서버가 TiDB Cloud에 SQL을 보내 메뉴를 읽습니다. 60초 안에 읽은 적이 있으면 Redis Cloud에서 읽습니다.

## 3. 배포하면 바뀌는 주소

| 적힌 곳 | 지금 적힌 주소 | 무엇의 주소인가 |
|---|---|---|
| `src/api.ts`의 API_URL | http://localhost:8081 | 화면이 요청을 보낼 API 서버 |
| `server/app.ts`의 ② cors origin | http://localhost:5173 | API 서버가 응답을 읽게 허락할 화면 |

localhost는 「지금 이 컴퓨터」를 가리킵니다. 배포한 카페를 다른 사람이 열면 localhost는 그 사람의 컴퓨터가 되므로, 두 주소를 모두 인터넷 주소로 바꿔야 합니다.

## 4. GitHub에 올리지 않는 값

`server/.env.local`에 적은 DB_PASSWORD · JWT_SECRET · REDIS_URL은 저장소에 없습니다(`.gitignore`의 `*.local`). 서버를 켜는 컴퓨터마다 `.env.local`을 새로 만들어 적습니다.

## 5. 하는 차례

| 날 | 할 일 |
|---|---|
| DAY62 | API 서버를 codespace에서 켜고, 내 컴퓨터의 화면에서 요청 보내기 |
| DAY63 | 화면도 codespace에서 빌드해 열기 |
| DAY64 | API 서버 앞에 Nginx 두기 |
| DAY65 | 배포 점검표로 확인하기 |
