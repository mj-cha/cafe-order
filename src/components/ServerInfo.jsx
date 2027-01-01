import { API_URL } from "../api.ts";
import useFetch from "../hooks/useFetch.js";

// 연결된 API 서버 — 화면이 지금 어느 주소의 서버에 요청을 보내는지 보여 줍니다
function ServerInfo() {
  // 서버 확인 주소 — server/app.ts의 ④, 서버의 이름을 돌려줌
  const { data: serverName, error, loading } = useFetch("TODO 1");

  if (loading) return <p>API 서버를 확인하는 중…</p>;
  if (error) return <p>API 서버에 연결하지 못했습니다 · {API_URL}</p>;
  return (
    <p>
      {serverName} · {TODO 2}
    </p>
  );
}

export default ServerInfo;
