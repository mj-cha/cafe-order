import ServerInfo from "./ServerInfo.jsx";

// 꼬리말 — 연결된 API 서버의 주소도 함께
function Footer() {
  return (
    <footer className="mx-auto max-w-5xl px-4 pb-10 text-sm text-stone-400">
      <ServerInfo />
      <small>© 2026 오즈 카페 · 수업용 예시</small>
    </footer>
  );
}

export default Footer;
