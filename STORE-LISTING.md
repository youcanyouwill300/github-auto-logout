# Chữ để dán khi đăng lên kho Chrome

Mỗi mục dưới đây ứng với một ô trong trang đăng tiện ích (Chrome Web Store Developer Dashboard). Copy nguyên phần trong khung.

## Store listing

**Description (Mô tả)**
```
Automatically signs you out of GitHub 30 minutes after you sign in, and every time the browser is reopened. Protects your GitHub account on computers you leave unattended. Works only on github.com, sends no data anywhere.
```

**Category:** `Productivity`  **Language:** `English`

**Store icon:** tải lên `extension/icons/icon128.png`

**Screenshot:** cần ít nhất 1 ảnh 1280×800. Chụp màn hình trang `chrome://extensions` có tiện ích đang bật là đủ.

## Privacy practices

**Single purpose**
```
Sign the user out of GitHub 30 minutes after they sign in, by removing github.com cookies.
```

**Permission justification**

- `cookies`:
  ```
  Needed to detect the GitHub sign-in cookie and delete github.com cookies when the 30-minute limit is reached.
  ```
- `alarms`:
  ```
  Checks once a minute whether the 30-minute limit has been reached.
  ```
- `storage`:
  ```
  Stores the time the current GitHub sign-in started, locally in the browser.
  ```
- Host permission (`github.com`):
  ```
  The extension only acts on github.com cookies and reloads open GitHub tabs after signing out.
  ```

**Remote code:** chọn `No, I am not using remote code`.

**Data usage:** không tick ô nào. Tick 3 ô cam kết ở cuối trang (không bán dữ liệu, không dùng cho mục đích khác, không dùng để xét tín dụng).

**Privacy policy URL:** link tới file `PRIVACY.md` trên GitHub, ví dụ
`https://github.com/youcanyouwill300/github-auto-logout/blob/main/PRIVACY.md`

## Distribution

**Visibility:** chọn `Unlisted`, chỉ ai có link mới thấy. Lệnh cài vẫn chạy bình thường.
