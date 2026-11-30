# UIRMS — Urban Incident Reporting & Management System

> **Hệ thống Báo cáo & Quản lý Sự cố Đô thị** gồm 3 thành phần chính: **Backend REST API**, **Admin Web Portal** và **Mobile App** (React Native / Expo).

[![Node.js](https://img.shields.io/badge/Node.js-%3E%3D20.0.0-339933?logo=node.js&logoColor=white)](https://nodejs.org/)
[![React](https://img.shields.io/badge/React-19-61DAFB?logo=react&logoColor=black)](https://react.dev/)
[![Expo](https://img.shields.io/badge/Expo-React%20Native-000020?logo=expo&logoColor=white)](https://expo.dev/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-PostGIS-4169E1?logo=postgresql&logoColor=white)](https://www.postgresql.org/)
[![TypeScript](https://img.shields.io/badge/TypeScript-5%2F6-3178C6?logo=typescript&logoColor=white)](https://www.typescriptlang.org/)

---

## 🌐 Demo trực tuyến (Live Deployment)

- **Admin Web Portal:** [https://uirms-final-project-1.onrender.com](https://uirms-final-project-1.onrender.com)
- **GitHub Repository:** [https://github.com/duongquocanh2k5/UIRMS-Final-Project.git](https://github.com/duongquocanh2k5/UIRMS-Final-Project.git)
- account for Admin-Web( super admin): superadmin.demo@uirms.vn
- password : Admin@123456
  

> **Lưu ý:** Hệ thống đang được triển khai trên Render. Nếu server ở trạng thái ngủ (cold start), lần truy cập đầu tiên có thể mất khoảng 30–60 giây để khởi động lại.

---

## ✨ Tính năng chính

### 📱 Mobile App (Dành cho người dân — `mobile-app/`)
- Đăng ký, đăng nhập, quên mật khẩu (xác thực OTP qua email) và hỗ trợ nhập thông tin định danh (CCCD/VNeID).
- Gửi báo cáo sự cố đô thị kèm hình ảnh hiện trường và tự động định vị GPS.
- **Trợ lý AI Chat** (tích hợp Google Gemini) hỗ trợ giải đáp và hướng dẫn báo cáo sự cố.
- Theo dõi tiến độ xử lý các sự cố đã gửi và nhận thông báo cập nhật trạng thái.
- Hỗ trợ chuyển đổi ngôn ngữ (Tiếng Việt / Tiếng Anh).

### 🖥️ Admin Web Portal (Dành cho quản trị viên & kỹ thuật viên — `admin-web/`)
- **Dashboard:** Tổng quan số liệu sự cố theo trạng thái, mức độ ưu tiên và thời gian.
- **Quản lý sự cố:** Xem chi tiết, cập nhật trạng thái xử lý, ghi chú nội bộ và phân công kỹ thuật viên.
- **Bản đồ & Heatmap:** Trực quan hóa vị trí sự cố và điểm nóng đô thị với Leaflet & Leaflet Heat.
- **Thống kê & Báo cáo:** Biểu đồ phân tích (Recharts) và xuất dữ liệu ra file Excel (`.xlsx`).
- **Quản lý nhân sự & Cài đặt:** Quản lý tài khoản admin/manager/technician và cấu hình hệ thống.

### ⚙️ Backend API (`backend/`)
- Xây dựng bằng **Node.js + Express + TypeScript**.
- Lưu trữ dữ liệu không gian bằng **PostgreSQL + PostGIS**.
- **Tự động chạy Database Migrations** (`backend/src/database/migrations/`) ngay khi khởi động server.
- Bảo mật bằng JWT & Bcrypt, upload ảnh với Multer, tích hợp Google Gemini AI và dịch vụ gửi email (Brevo API / Gmail SMTP).

---

## 📁 Cấu trúc dự án

```text
UIRMS-Final-Project/
├── backend/            # REST API (Express, TypeScript, PostgreSQL/PostGIS)
│   ├── database/       # Script khởi tạo DB & schema tham khảo
│   └── src/
│       └── database/
│           └── migrations/ # 22 file SQL migrations chạy tự động khi start server
├── admin-web/          # Trang quản trị (React 19, Vite, Tailwind CSS, Leaflet)
├── mobile-app/         # Ứng dụng di động (React Native, Expo)
└── report-diagrams/    # Sơ đồ kiến trúc, ERD, UML của dự án
```

---

## 🛠️ Yêu cầu hệ thống (Prerequisites)

Trước khi chạy dự án trên máy cá nhân, hãy đảm bảo bạn đã cài đặt:

- **Git**
- **Node.js** phiên bản `>= 20.0.0` (đi kèm `npm`)
- **PostgreSQL** phiên bản `>= 14` có cài đặt extension **PostGIS** *(hoặc sử dụng database PostgreSQL cloud như Supabase / Neon / Render)*
- *(Tùy chọn cho Mobile App)* Ứng dụng **Expo Go** trên điện thoại Android/iOS (hoặc Android Emulator / iOS Simulator)

---

## 🚀 Hướng dẫn cài đặt & chạy dự án sau khi tải code về

### Bước 1: Clone mã nguồn từ GitHub

```bash
git clone https://github.com/duongquocanh2k5/UIRMS-Final-Project.git
cd UIRMS-Final-Project
```

---

### Bước 2: Thiết lập Cơ sở dữ liệu (PostgreSQL + PostGIS)

1. Mở **pgAdmin** hoặc terminal `psql`, tạo một database mới tên `uirms` và bật extension PostGIS:
   ```sql
   CREATE DATABASE uirms;
   \c uirms
   CREATE EXTENSION IF NOT EXISTS postgis;
   ```
2. Bạn **không cần import bảng thủ công** — khi khởi động Backend ở Bước 3, hệ thống sẽ tự động chạy toàn bộ migrations trong `backend/src/database/migrations/` để tạo bảng, danh mục sự cố mặc định và tài khoản demo.

> *(Tùy chọn)* Nếu muốn dùng script tự động tạo database local, bạn có thể chạy `backend/database/setup.bat` (Windows) hoặc `backend/database/setup.sh` (macOS/Linux).

---

### Bước 3: Cấu hình & Chạy Backend API

Mở terminal tại thư mục gốc của dự án:

```bash
cd backend
npm install
```

Tạo file `.env` từ file mẫu `.env.example`:

- **Trên Windows (PowerShell):**
  ```powershell
  Copy-Item .env.example .env
  ```
- **Trên macOS / Linux:**
  ```bash
  cp .env.example .env
  ```

Mở file `backend/.env` và cập nhật các biến môi trường cần thiết:

| Biến môi trường | Bắt buộc | Mô tả / Ví dụ |
| --- | :---: | --- |
| `PORT` | Có | Cổng chạy server, mặc định `5000` |
| `DATABASE_URL` | Có | Chuỗi kết nối PostgreSQL, VD: `postgresql://postgres:your_password@localhost:5432/uirms` |
| `DB_SSL` | Có | Đặt `false` nếu dùng PostgreSQL cài local; đặt `true` nếu dùng Supabase/Render/cloud |
| `JWT_SECRET` | Có | Chuỗi bí mật bất kỳ để ký JWT token |
| `CORS_ORIGIN` | Có | Danh sách origin được phép gọi API, VD: `http://localhost:5173,http://localhost:3000` |
| `GEMINI_API_KEY` | Khuyên dùng | API Key từ [Google AI Studio](https://aistudio.google.com/) để chạy tính năng AI Chat & phân tích ảnh |
| `BREVO_API_KEY` hoặc `SMTP_*` | Tùy chọn | Cấu hình để gửi email OTP xác thực / quên mật khẩu (xem chú thích trong `.env.example`) |

Khởi động Backend ở chế độ development:

```bash
npm run dev
```

Khi chạy thành công, bạn có thể kiểm tra API tại:
- **API Base URL:** `http://localhost:5000/api`
- **Health Check:** `http://localhost:5000/api/health`

---

### Bước 4: Cấu hình & Chạy Admin Web

Mở **một terminal mới** tại thư mục gốc của dự án:

```bash
cd admin-web
npm install
```

Tạo file `.env` từ `.env.example`:

- **Windows (PowerShell):** `Copy-Item .env.example .env`
- **macOS / Linux:** `cp .env.example .env`

Kiểm tra nội dung `admin-web/.env`:

```env
VITE_API_URL=http://localhost:5000/api
```

Chạy Admin Web:

```bash
npm run dev
```

Mở trình duyệt và truy cập địa chỉ hiển thị trên terminal (mặc định là `http://localhost:5173`).

> Nếu bạn chỉ muốn xem giao diện Admin Web đã triển khai mà không cần cài đặt local, hãy truy cập trực tiếp: **[https://uirms-final-project-1.onrender.com](https://uirms-final-project-1.onrender.com)**

---

### Bước 5: Cấu hình & Chạy Mobile App

Mở **một terminal mới** tại thư mục gốc của dự án:

```bash
cd mobile-app
npm install
```

Tạo file `.env.local` từ `.env.example`:

- **Windows (PowerShell):** `Copy-Item .env.example .env.local`
- **macOS / Linux:** `cp .env.example .env.local`

Mở `mobile-app/.env.local` và điền **địa chỉ IP LAN** của máy tính đang chạy Backend:

```env
EXPO_PUBLIC_API_URL=http://<IP_LAN_MAY_TINH>:5000/api
```

> **Cách xem IP LAN của máy tính:**
> - **Windows:** chạy lệnh `ipconfig` trong PowerShell/CMD và lấy dòng `IPv4 Address` (ví dụ `192.168.1.10`).
> - **macOS / Linux:** chạy lệnh `ifconfig` hoặc `hostname -I`.
> - **Lưu ý:** Không dùng `localhost` nếu test trên điện thoại thật qua Expo Go, vì điện thoại sẽ hiểu `localhost` là chính nó.

Khởi chạy ứng dụng Expo:

```bash
npm start
```

Sau khi terminal hiện mã QR:
- **Chạy trên điện thoại thật:** Cài ứng dụng **Expo Go**, đảm bảo điện thoại và máy tính kết nối **cùng một mạng Wi-Fi**, sau đó quét mã QR.
- **Chạy trên trình duyệt web:** Chạy `npm run web` (hoặc nhấn phím `w` trong terminal Expo).
- **Chạy trên máy ảo:** Nhấn `a` (Android Emulator) hoặc `i` (iOS Simulator).

---

## 📦 Lệnh Build Production

- **Backend:**
  ```bash
  cd backend
  npm run build
  npm start
  ```
- **Admin Web:**
  ```bash
  cd admin-web
  npm run build
  npm run preview
  ```

---

## 🔧 Khắc phục một số lỗi thường gặp

1. **Backend báo lỗi `The server does not support SSL connections`:**
   - Mở `backend/.env` và đổi `DB_SSL=false` khi kết nối tới PostgreSQL cài đặt trên máy cá nhân (local).
2. **Mobile App không kết nối được tới Backend:**
   - Kiểm tra điện thoại và máy tính đã kết nối cùng mạng Wi-Fi chưa.
   - Đảm bảo `EXPO_PUBLIC_API_URL` trong `mobile-app/.env.local` dùng đúng địa chỉ IPv4 LAN (không phải `localhost`).
   - Kiểm tra Windows Firewall đã cho phép cổng `5000` hay chưa.
3. **Lỗi CORS khi gọi API từ Admin Web:**
   - Đảm bảo URL của Admin Web (ví dụ `http://localhost:5173`) đã được thêm vào biến `CORS_ORIGIN` trong `backend/.env`.
4. **Tính năng AI Chat hoặc gửi OTP email không hoạt động:**
   - Kiểm tra bạn đã điền hợp lệ `GEMINI_API_KEY` (cho AI) và `BREVO_API_KEY` hoặc `SMTP_USER`/`SMTP_PASS` (cho email) trong `backend/.env`.

---

## 📚 Tài liệu chi tiết trong dự án

- [Tài liệu Backend API](backend/README.md)
- [Chi tiết Endpoints](backend/API_DOCUMENTATION.md)
- [Tài liệu Cơ sở dữ liệu](backend/database/README.md)
