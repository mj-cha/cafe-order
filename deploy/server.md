# API 서버를 codespace에서 켜기 (DAY62)

수업에서 study-blog-api를 켠 차례를 카페의 `server` 폴더로 한 번 더 합니다. 화면은 내 컴퓨터에서 켭니다.

아래 주소의 `이름`은 codespace를 만들 때 정해지는 이름입니다. ⑤의 echo가 주소를 통째로 찍어 줍니다.

## ① codespace 만들기 (브라우저)

1. TODO를 모두 채워 내 저장소에 push 합니다. codespace에는 GitHub에 올라간 코드가 들어갑니다.
2. https://github.com/codespaces 에서 수업의 codespace(oz-react07)를 `…` → Stop codespace로 멈춥니다. 둘을 함께 켜 두면 무료 시간이 두 배 빨리 줄어듭니다.
3. GitHub의 내 cafe-order 저장소에서 Code → Codespaces 탭 → Create codespace on main을 누릅니다.

②~⑤는 codespace 화면 아래의 터미널에서 칩니다.

## ② Node.js와 패키지

```bash
nvm install 26
nvm alias default 26
cd server
npm install
```

## ③ 환경 변수

```bash
cp .env.example .env.local
code .env.local
```

편집기에 열린 `.env.local`의 내용을 모두 지우고, 내 컴퓨터 `server/.env.local`의 내용을 그대로 붙여 넣습니다. 맨 아래에 한 줄을 더해 저장합니다.

```
NODE_ENV=production
```

이름만 확인한 뒤 켜 봅니다. 「요청을 기다립니다」까지 찍히면 Ctrl + C로 끕니다.

```bash
cut -d= -f1 .env.local
npm start
```

## ④ PM2로 켜 두기

```bash
npm install -g pm2
pm2 start app.ts --name cafe-api --node-args="--env-file=.env.local"
pm2 list
pm2 save
```

## ⑤ 포트를 밖에 열기

```bash
gh codespace ports visibility 8081:public -c $CODESPACE_NAME
echo https://$CODESPACE_NAME-8081.app.github.dev
```

echo가 찍은 주소를 브라우저에서 엽니다. GitHub의 안내 화면이 나오면 Continue를 누릅니다. `{"data":"오즈 카페 API"}`가 보이면 됩니다.

## ⑥ 화면을 이 서버에 연결 (내 컴퓨터)

1. 내 컴퓨터에서 켜 둔 API 서버를 Ctrl + C로 끕니다.
2. cafe-order 폴더의 `.env.local`에 한 줄을 적습니다. 파일이 없으면 `.env.example`을 복사해 만듭니다. 주소 끝에 `/`는 붙이지 않습니다.

```
VITE_API_URL=https://이름-8081.app.github.dev
```

3. cafe-order 폴더에서 `npm run dev`를 치고 http://localhost:5173 을 엽니다.

## ⑦ 화면에서 보낸 요청 보기 (codespace)

```bash
pm2 logs cafe-api
```

나올 때는 Ctrl + C를 누릅니다. 서버는 그대로 켜져 있습니다.

## 끝낼 때

- https://github.com/codespaces 에서 cafe-order의 codespace를 `…` → Stop codespace로 멈춥니다. DAY65까지 쓰므로 지우지 않습니다.
- 내 컴퓨터의 서버로 돌아가려면 cafe-order 폴더의 `.env.local`에서 ⑥의 줄 맨 앞에 `#`를 붙입니다.
