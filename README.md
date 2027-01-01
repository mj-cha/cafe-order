# 오즈 카페 — 동네 카페 주문 앱

1인 창업가 개발부트캠프 7기 「오즈 카페 함께 만들기」 과제입니다. 날마다 기능을 하나씩 더합니다.

화면(React)이 API 서버(`server` 폴더)에 요청을 보내면, API 서버가 MySQL의 `oz_cafe`에서 메뉴 · 주문 · 회원을 읽고 씁니다.

## 실행 방법

터미널을 두 개 열어 API 서버와 화면을 함께 켭니다.

**터미널 1 — API 서버** (http://localhost:8081)

```
cd server
npm install
npm run dev
```

**터미널 2 — 화면** (http://localhost:5173) : 새 터미널의 cafe-order 폴더에서

```
npm install
npm run dev
```

- `server/.env.local`이 없으면 `server/.env.example`을 복사해 값을 적습니다.
- `server/.env.local`에 DAY59 수업에서 쓴 `REDIS_URL`도 있어야 합니다.
- 데이터베이스에는 `db/cafe.sql`(DAY44) · `server/auth.sql`(DAY55) · `server/image.sql`(DAY56)을 실행해 둔 상태여야 합니다.
- GitHub Codespaces에서 켜는 차례는 `deploy` 폴더에 있습니다(DAY62부터).

## DAY62 — API 서버를 codespace에서 켜고 내 컴퓨터의 화면에서 부르기

지금까지는 화면과 API 서버를 모두 내 컴퓨터에서 켰습니다. 오늘은 API 서버를 GitHub Codespaces의 컴퓨터에서 켭니다. 화면의 코드는 고치지 않고, 요청을 보낼 주소만 `.env.local`에서 바꿉니다.

1. `server/app.ts`의 TODO 1 · 2와 `deploy/server.md`의 TODO 3~6을 채우고 커밋 · push 합니다.
2. `deploy/server.md`의 ①~⑥을 차례로 합니다. codespace에서 API 서버를 켜고, 내 컴퓨터의 화면을 그 주소에 연결합니다.
3. codespace에서 `pm2 logs cafe-api`를 켜 둔 채 내 컴퓨터의 화면에서 차례로 해 봅니다.

| 화면에서 하는 일 | 보이는 화면 | codespace의 로그 |
|---|---|---|
| http://localhost:5173 을 엶 | 메뉴 일곱, 맨 아래에 「오즈 카페 API · https://이름-8081.app.github.dev」 | `"GET /menus HTTP/1.1" 200 …` |
| 로그인 | 오른쪽 위에 내 이메일 | `"POST /auth/login HTTP/1.1" 200 …` |
| 메뉴를 담고 「주문하기」 | 주문 번호 | `INSERT INTO …` 다음에 `"POST /orders HTTP/1.1" 201 …` |

줄 뒤쪽의 `"http://localhost:5173/"`는 요청을 보낸 화면의 주소입니다. 내 컴퓨터의 화면이 보낸 요청을 다른 컴퓨터의 서버가 받아 처리한 것입니다. 메뉴와 주문은 두 서버가 같은 TiDB Cloud에서 읽고 쓰므로, 내 컴퓨터의 서버로 되돌려도 방금 한 주문이 「내 주문」에 있습니다.

### 막힐 때

| 보이는 글 | 볼 곳 |
|---|---|
| 불러오지 못했습니다 — Failed to fetch | 8081 포트가 비공개일 때가 많습니다. codespace를 멈췄다 열면 비공개로 돌아가므로 `deploy/server.md` ⑤의 gh 명령을 다시 칩니다. 공개인데도 그러면 `pm2 list`의 status가 online인지 봅니다 |
| gh 명령이 `429 Too Many Requests` | GitHub이 요청을 잠시 막은 것이고, 포트는 아직 비공개입니다. 1분쯤 뒤 같은 명령을 다시 칩니다 |
| 맨 아래 주소가 http://localhost:8081 그대로 | `.env.local`을 저장했는지, `server` 폴더가 아니라 cafe-order 폴더에 있는지 봅니다. 그래도 그대로면 `npm run dev`를 껐다 켭니다 |
| codespace의 `npm start`가 「.env.local에서 … 값을 찾지 못함」 | codespace의 `server/.env.local`에 그 이름의 줄이 없습니다 |
| codespace의 `npm start`가 데이터베이스 연결 오류로 멈춤 | DB_HOST가 127.0.0.1이면 내 컴퓨터의 MySQL이라 codespace에서 닿지 않습니다. TiDB Cloud의 값을 적습니다. TiDB Cloud의 Networking을 내 IP만 허용하게 바꿔 두었으면 Allow_all_public_connections를 다시 켭니다 |
| 로그에 `ERR_ERL_UNEXPECTED_X_FORWARDED_FOR` | 로그인 시도 제한(DAY57)이 남긴 글입니다. 로그인은 그대로 되고, DAY64에서 고칩니다 |
| 로그에 같은 요청이 두 번 | 내 컴퓨터의 화면은 개발 모드라 StrictMode가 useEffect를 한 번 더 실행합니다(DAY39). DAY63의 빌드한 화면은 한 번만 보냅니다 |
| 메뉴 사진이 깨져 보임 | 올린 사진 파일은 내 컴퓨터의 `server/uploads`에 있고(DAY56) codespace에는 없습니다. 그대로 두어도 됩니다 |
| 코드를 고쳤는데 그대로 | 내 컴퓨터에서 커밋 · push → codespace에서 `git pull` → `pm2 restart cafe-api` |


## 기능 목록

- [x] DAY27 프로젝트 시작 — 강사 템플릿으로 내 저장소 만들기 · 첫 실행
- [x] DAY28 메뉴 카드 — Header · MenuCard · Footer, props
- [x] DAY29 담기 — useState로 담은 개수, useEffect로 탭 제목
- [x] DAY30 메뉴 목록과 거르기 — map · key · filter · 찾는 글자 칸 · 담은 메뉴 배열
- [x] DAY31 페이지 — 메뉴 · 메뉴 하나 · 장바구니 · 없는 주소(react-router)
- [x] DAY32 꾸미기 — Tailwind CSS, 좁은 화면 1칸 → 넓은 화면 2 · 3칸
- [x] DAY33 로그인 — Firebase Authentication, 로그인해야 들어가는 내 주문
- [x] DAY34 주문 저장과 배포 — Firestore에 주문 저장 · 내 주문 · 주문 취소, 보안 규칙, Firebase Hosting
- [x] DAY35 다듬기 — 로그인 확인 중(checking), 머리말의 이메일, 상태 지도
- [x] DAY36 Supabase로 옮겨 보기 — cafe-supabase(로그인 · orders 표 · 행 보안)
- [x] DAY37 장바구니를 Context로 — CartProvider
- [x] DAY38 장바구니를 Zustand로 — cartStore : create · set
- [x] DAY39 메뉴 불러오기와 가볍게 — useFetch · memo · useCallback · lazy
- [x] DAY40 가게 소개 페이지 — cafe-intro(Next.js), metadata · title.template, 메뉴 페이지
- [x] DAY41 데이터에 타입 — cafe-types(TypeScript), 분류 union · MenuItem interface · 합계 함수
- [x] DAY42 TypeScript 붙이기 — MenuCard.tsx · cartStore.ts, tsc 검사
- [x] DAY43 메뉴와 주문을 테이블로 — db/cafe-model.md(테이블 세 개 · 기본키 · 외래키 · 관계), db/cafe.sql(같은 설계의 SQL — DAY44에 실행)
- [x] DAY44 메뉴와 주문을 SQL로 읽고 쓰기 — db/queries.sql(SELECT · INSERT · UPDATE · DELETE · JOIN)
- [x] DAY45 판매 통계와 주문 한 묶음 — db/stats.sql(GROUP BY · ORDER BY · HAVING · 트랜잭션)
- [x] DAY46 메뉴와 주문을 MongoDB 문서로 — db/cafe-mongo.js(insertMany · insertOne · find · updateOne · deleteOne)
- [x] DAY47 카페 표를 다시 설계하기 — db/cafe_v2.sql(분류 표로 정규화 · 수량 · NOT NULL · 복합 기본키 · ON DELETE CASCADE)
- [x] DAY48 메뉴판 파일 만들기 — server(Node.js) : fs · path로 public/menus.json 읽고 쓰기, ES 모듈 · npm scripts
- [x] DAY49 매출 요약 만들기 — server/sales.js : async · await, Promise.all, try · catch(ENOENT)
- [x] DAY50 메뉴와 주문 API 만들기 — server/app.js(Express) : GET /menus · /menus/:id · ?max= · /orders, POST /orders
- [x] DAY51 미들웨어와 라우터 분리 — server : 요청 로그 · CORS · express.Router · 응답 형식 { data } · { error }
- [x] DAY52 메뉴와 주문을 모델로 — db/orm(TypeScript : 표의 모양 interface · Sequelize 모델 · 관계 · findAll · create · update · destroy · include)
- [x] DAY53 메뉴와 주문을 MySQL에 저장하기 — server(TypeScript) : Sequelize 모델(Menu · Order · OrderItem)로 oz_cafe 읽고 쓰기
- [x] DAY54 메뉴와 주문을 Mongoose 모델로 — db/odm(TypeScript : 문서의 모양 interface · Schema · model · validate · connect · create · updateOne · deleteOne)
- [x] DAY55 회원가입 · 로그인과 내 주문 — server(TypeScript) : bcryptjs · JWT · requireAuth(req.user의 타입), 남의 주문은 403
- [x] DAY56 메뉴 사진 올리기 — server(TypeScript) : multer · express.static(/uploads) · 413 · 400, req.menu · req.file의 타입
- [x] DAY57 오류 응답 정리와 로그인 시도 제한 — server(TypeScript) : httpError · express-rate-limit · morgan, 오류의 모양 HttpError
- [x] DAY58 OpenAPI 명세와 Swagger UI — server(TypeScript) : openapi.json · /docs, 화면(src) : 메뉴 · 로그인 · 주문을 API 서버로(api.ts)
- [x] DAY59 메뉴를 Redis에 캐시하기 — server(TypeScript) : node-redis 연결(REDIS_URL은 env()) · 메뉴 하나 Cache-Aside(60초) · X-Cache, 화면(src) : 메뉴 값 고치기
- [x] DAY60 캐시 무효화와 Redis 세션 — server(TypeScript) : 메뉴 목록 캐시 · 고친 뒤 캐시 지우기 · 로그인 세션(토큰에 sid) · 로그아웃, 화면(src) : 로그아웃이 서버의 세션도 지움
- [x] DAY61 배포 계획 — 화면(src) : 맨 아래에 연결된 API 서버의 주소(ServerInfo), deploy/plan.md : 화면 · API 서버를 둘 곳과 바뀌는 주소
- [ ] DAY62 API 서버를 codespace에서 켜기 — deploy/server.md(PM2 · 포트 공개), server(TypeScript) : 배포한 서버(NODE_ENV=production)는 combined 로그, 화면은 VITE_API_URL로 연결
