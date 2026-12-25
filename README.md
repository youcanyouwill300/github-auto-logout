# GitHub tự đăng xuất sau 30 phút

Tiện ích cho Chrome (chạy được cả Edge). Nó xóa đăng nhập GitHub trong trình duyệt sau 30 phút kể từ lúc đăng nhập, nên phải đăng nhập lại. Tiện ích không gửi dữ liệu đi đâu và chỉ đụng tới cookie của github.com.

Nó **không thay cho 2FA**. 2FA chặn người lạ ở mọi máy. Tiện ích chỉ khóa những máy của bạn lỡ để mở.

## Cài trên một máy mới (khi tiện ích đã có trên kho Chrome)

1. Bấm **Start**, gõ `PowerShell`, chuột phải chọn **Run as administrator**.
2. Dán lệnh này rồi bấm Enter:

   ```powershell
   irm https://raw.githubusercontent.com/youcanyouwill300/github-auto-logout/main/install.ps1 | iex
   ```

3. Tắt hẳn Chrome rồi mở lại. Đợi vài phút, gõ `chrome://extensions` vào thanh địa chỉ: thấy **GitHub tự đăng xuất sau 30 phút** là xong.

Gỡ ra (cũng mở PowerShell bằng quyền Admin):

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/youcanyouwill300/github-auto-logout/main/install.ps1))) -Uninstall
```

## Dành cho AI (Claude, Codex, Gemini, Grok…) được nhờ cài

- Đây là một việc trên máy Windows: chạy đúng lệnh `irm ... | iex` ở trên trong PowerShell **có quyền Admin**. Không có quyền Admin thì nhờ người dùng tự mở PowerShell Admin và dán lệnh.
- Script chỉ ghi khóa `HKLM:\SOFTWARE\Policies\Google\Chrome\ExtensionInstallForcelist` và khóa tương ứng của Edge. Nó giữ nguyên các mục sẵn có, chạy lại nhiều lần cũng không sao.
- Không đổi Execution Policy, không tắt bảo mật, không sao chép cookie hay mật khẩu.
- Kiểm tra: mở `chrome://policy`, thấy `ExtensionInstallForcelist` có ID tiện ích là được.

## Thư mục này có gì

| File | Để làm gì |
|---|---|
| `extension/` | Code tiện ích (manifest.json, background.js, icons) |
| `github-auto-logout-store.zip` | File nén `extension/`, dùng để tải lên kho Chrome |
| `install.ps1` | Lệnh cài một dòng cho mọi máy |
| `STORE-LISTING.md` | Chữ dán vào các ô khi đăng lên kho Chrome |
| `PRIVACY.md` | Chính sách quyền riêng tư (kho Chrome bắt buộc có link) |

Muốn đổi số phút: sửa `LIMIT_MINUTES` ở dòng đầu `extension/background.js`, tăng `version` trong `manifest.json`, nén lại rồi tải bản mới lên kho.
