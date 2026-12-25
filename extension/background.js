// Đổi số này nếu muốn thời gian khác (tính bằng phút), rồi bấm nút tải lại ở trang tiện ích.
const LIMIT_MINUTES = 30;

const LIMIT_MS = LIMIT_MINUTES * 60 * 1000;
const SESSION_COOKIE = "user_session";
// Chỉ là mã nhận diện thiết bị, không phải đăng nhập. Giữ lại để GitHub không coi đây là máy lạ.
const KEEP = new Set(["_device_id"]);

async function wipeCookies() {
  const cookies = await chrome.cookies.getAll({ domain: "github.com" });
  await Promise.all(
    cookies
      .filter((c) => !KEEP.has(c.name))
      .map((c) =>
        chrome.cookies.remove({
          url: `https://${c.domain.replace(/^\./, "")}${c.path}`,
          name: c.name,
          storeId: c.storeId,
        })
      )
  );
}

async function logout() {
  await wipeCookies();
  // Một trang đang tải dở có thể ghi lại phiên ngay sau khi xóa, nên xóa thêm lần nữa.
  await new Promise((resolve) => setTimeout(resolve, 2000));
  await wipeCookies();
  await chrome.storage.local.remove("loginAt");
  const tabs = await chrome.tabs.query({ url: "https://*.github.com/*" });
  await Promise.all(tabs.map((t) => chrome.tabs.reload(t.id).catch(() => {})));
}

// storage.session tự trống mỗi khi trình duyệt mở lại, nên thiếu dấu này nghĩa là vừa mở mới (hoặc vừa cài).
const ready = (async () => {
  const { alive } = await chrome.storage.session.get("alive");
  if (alive) return;
  await chrome.storage.session.set({ alive: true });
  await logout();
})();

async function check() {
  await ready;
  const session = await chrome.cookies.get({ url: "https://github.com/", name: SESSION_COOKIE });
  if (!session) {
    await chrome.storage.local.remove("loginAt");
    return;
  }
  const { loginAt } = await chrome.storage.local.get("loginAt");
  if (!loginAt) {
    await chrome.storage.local.set({ loginAt: Date.now() });
    return;
  }
  const age = Date.now() - loginAt;
  if (age >= LIMIT_MS || age < 0) await logout();
}

// Đồng hồ tính từ lúc đăng nhập, không bị lùi lại khi GitHub gia hạn phiên.
chrome.cookies.onChanged.addListener(async ({ cookie, removed, cause }) => {
  if (cookie.name !== SESSION_COOKIE || cookie.domain.replace(/^\./, "") !== "github.com") return;
  if (removed && cause === "overwrite") return;
  await check();
});

chrome.alarms.create("check", { periodInMinutes: 1 });
chrome.alarms.onAlarm.addListener(check);

// Chỉ để đánh thức tiện ích ngay khi mở trình duyệt; việc xóa nằm ở "ready" phía trên.
chrome.runtime.onStartup.addListener(() => ready);
chrome.runtime.onInstalled.addListener(() => ready);
chrome.windows.onRemoved.addListener(async () => {
  if ((await chrome.windows.getAll()).length === 0) await logout();
});
