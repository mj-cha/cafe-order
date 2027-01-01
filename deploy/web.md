# 화면도 codespace에서 열기 (DAY63)

수업에서 study-blog-web을 빌드해 연 차례를 카페 화면으로 한 번 더 합니다. DAY62에 만든 cafe-order의 codespace를 씁니다.

`이름`은 내 codespace의 이름입니다. echo가 주소를 통째로 찍어 줍니다.

## ① codespace 다시 열기

1. TODO를 모두 채워 내 저장소에 push 합니다.
2. https://github.com/codespaces 에서 수업의 codespace를 멈추고, cafe-order의 codespace를 이름을 눌러 엽니다.
3. 터미널에서 오늘 코드를 받고 API 서버를 켭니다. 멈췄다 열면 서버는 꺼져 있고 포트는 비공개입니다.

```bash
git pull
cd server
pm2 resurrect
gh codespace ports visibility 8081:public -c $CODESPACE_NAME
cd ..
```

## ② 화면 빌드

```bash
npm install
cp .env.example .env.local
echo https://$CODESPACE_NAME-8081.app.github.dev
code .env.local
```

`.env.local`의 `VITE_API_URL=` 뒤를 echo가 찍은 주소로 고쳐 저장한 뒤 빌드합니다. 주소 끝에 `/`는 붙이지 않습니다.

```bash
npm run TODO 2
grep -o 'https://[a-z0-9-]*-TODO 3.app.github.dev' dist/assets/*.js
```

`grep`이 같은 주소를 찍으면 빌드한 화면에 API 서버의 주소가 들어간 것입니다. 같은 주소가 여러 줄이어도 맞습니다.

## ③ 빌드한 화면 열기

```bash
npm run TODO 4
```

오른쪽 아래에 뜨는 알림에서 「브라우저에서 열기」를 누르면 `https://이름-4173.app.github.dev`가 열립니다. 이 포트는 비공개 그대로 둡니다. GitHub에 로그인한 내 브라우저에서는 열립니다.

메뉴 자리에 「불러오지 못했습니다 — Failed to fetch」가 보입니다. 개발자 도구(F12)의 Console에 `not equal to the supplied origin`이 든 오류가 있으면 맞습니다. API 서버가 아직 이 화면의 주소를 허락하지 않았습니다.

그 대신 `No 'Access-Control-Allow-Origin' header`가 든 오류가 있으면 요청이 API 서버에 닿지 않은 것입니다. ①의 gh 명령을 다시 치고 `pm2 list`를 봅니다.

## ④ API 서버에 화면의 주소 알리기

preview는 켜 둔 채 터미널의 `+`로 새 터미널을 엽니다.

```bash
cd server
echo https://$CODESPACE_NAME-TODO 5.app.github.dev
code .env.local
```

`server/.env.local` 맨 아래에 한 줄을 더해 저장합니다. `=` 뒤에는 echo가 찍은 주소를 적고, 끝에 `/`는 붙이지 않습니다.

```
CORS_ORIGIN=화면의 주소
```

서버를 다시 켜면 `.env.local`을 새로 읽습니다.

```bash
pm2 TODO 6 cafe-api
```

③에서 연 화면을 새로고침하면 메뉴가 보입니다.

## 끝낼 때

- https://github.com/codespaces 에서 cafe-order의 codespace를 멈춥니다. 지우지 않습니다.
- 이제 API 서버는 4173 주소의 화면만 허락합니다. 내 컴퓨터의 화면(http://localhost:5173)은 `.env.local`의 `VITE_API_URL` 줄 맨 앞에 `#`를 붙여 내 컴퓨터의 서버로 되돌립니다.
