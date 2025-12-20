# Job Connect – Flutter Application

Job Connect là ứng dụng kết nối việc làm dành cho Người tìm việc và Nhà tuyển dụng, được phát triển bằng Flutter. Dự án tập trung vào tính mở rộng, khả năng bảo trì và tổ chức mã nguồn rõ ràng thông qua việc áp dụng Clean Architecture kết hợp Feature-First và mô hình MVVM.

---

## 1. Kiến trúc tổng thể (Architecture)

Dự án được thiết kế theo hướng tách biệt rõ ràng giữa các tầng, đảm bảo nguyên tắc Single Responsibility và Dependency Inversion.

### 1.1. Các tầng kiến trúc

#### Domain Layer
- Là tầng cốt lõi của ứng dụng.
- Chứa các Model nghiệp vụ và định nghĩa Repository dưới dạng interface.
- Không phụ thuộc vào Flutter hoặc thư viện bên ngoài (Pure Dart).
- Đảm bảo logic nghiệp vụ có thể tái sử dụng và dễ kiểm thử.

#### Data / Infrastructure Layer
- Triển khai các Repository từ Domain.
- Chịu trách nhiệm làm việc với SQLite và các dịch vụ lưu trữ cục bộ.
- Không ảnh hưởng trực tiếp đến giao diện người dùng.

#### Presentation Layer (Features)
- Tổ chức theo Feature-First.
- Áp dụng mô hình MVVM:
  - View: Widget, Page hiển thị giao diện.
  - ViewModel: Xử lý logic giao diện, quản lý state thông qua Riverpod.

---

## 2. Tổ chức thư mục (Project Structure)

```text
C:.
│   firebase_options.dart
│   main.dart
│
├── app
│   │   app.dart
│   │   app_initializer.dart
│   │   app_routes.dart
│   │   main.dart
│   │
│   ├── localization
│   └── session
│       ├── auth_state_provider.dart
│       └── user_session.dart
│
├── core
│   ├── constants
│   │   ├── api_constants.dart
│   │   ├── app_constants.dart
│   │   └── filter_constants.dart
│   │
│   ├── exceptions
│   │   └── app_exception.dart
│   │
│   ├── managers
│   │   └── session_manager.dart
│   │
│   ├── services
│   │   ├── database_service.dart
│   │   ├── local_auth_service.dart
│   │   ├── sqlite_service.dart
│   │   └── storage_service.dart
│   │
│   ├── theme
│   │   ├── app_colors.dart
│   │   ├── app_theme.dart
│   │   └── theme.dart
│   │
│   ├── utils
│   │   ├── router_utils.dart
│   │   └── string_utils.dart
│   │
│   └── widgets
│       ├── auth_button.dart
│       ├── image_picker_field.dart
│       └── input_field.dart
│
├── domain
│   ├── applications
│   │   ├── models
│   │   │   └── application_model.dart
│   │   └── repositories
│   │       ├── apply_repository.dart
│   │       └── apply_repository_impl.dart
│   │
│   ├── auth
│   │   ├── models
│   │   │   └── user_model.dart
│   │   └── repositories
│   │       ├── auth_repository.dart
│   │       └── auth_repository_impl.dart
│   │
│   ├── chat
│   │   ├── models
│   │   │   ├── conversation_model.dart
│   │   │   └── message_model.dart
│   │   └── repositories
│   │       ├── chat_repository.dart
│   │       └── chat_repository_impl.dart
│   │
│   └── jobs
│       ├── models
│       │   ├── job_filter.dart
│       │   └── job_model.dart
│       └── repositories
│           ├── job_repository.dart
│           └── job_repository_impl.dart
│
└── features
    ├── applications
    │   ├── viewmodels
    │   ├── views
    │   └── widgets
    │
    ├── auth
    │   ├── viewmodels
    │   └── views
    │
    ├── chat
    │   ├── viewmodels
    │   ├── views
    │   └── widgets
    │
    ├── dashboard
    │   └── views
    │
    ├── jobs
    │   ├── viewmodels
    │   ├── views
    │   └── widgets
    │
    ├── job_seeker
    │   ├── viewmodels
    │   ├── views
    │   └── widgets
    │
    └── profile
        ├── viewmodels
        ├── views
        └── widgets

```

## 3. Công nghệ sử dụng

- Framework: Flutter  
- State Management: Riverpod  
- Database: SQLite (sqflite)  
- Navigation: GoRouter  
- Font: Google Fonts (Roboto)  
- Architecture: Clean Architecture kết hợp MVVM  
- Data Strategy: Local-first data handling  

---

## 4. Các chức năng chính

### 4.1. Xác thực và phân quyền

Hệ thống xác thực hỗ trợ hai vai trò người dùng với luồng xử lý riêng biệt.

- Đăng ký và đăng nhập cho:
  - Người tìm việc
  - Nhà tuyển dụng
- Quản lý trạng thái đăng nhập và phiên làm việc thông qua:
  - `AuthStateProvider`
  - `SessionManager`

**Màn hình minh họa:**

![Login Screen](screenshots/login_page.png)

---

### 4.2. Quản lý việc làm

#### Đối với Nhà tuyển dụng
- Đăng tin tuyển dụng
- Quản lý danh sách bài đăng
- Cập nhật trạng thái công việc

**Màn hình minh họa:**

Đăng nhập – Đăng ký

![Đăng nhập](screenshots/dang_nhap.png)


Màn hình đăng nhập hệ thống, xác thực người dùng và phân quyền theo vai trò.

![Đăng ký người tìm việc](screenshots/dang_ki_tk_nguoi_tim_viec.png)


Tạo tài khoản dành cho người tìm việc, lưu thông tin cá nhân ban đầu.

![Đăng ký nhà tuyển dụng](screenshots/dang_ki_tk_nguoi_nha_tuyen_dung.png)


Tạo tài khoản dành cho nhà tuyển dụng để đăng và quản lý tin tuyển dụng.

Hồ sơ người dùng

![Hồ sơ người tìm việc](screenshots/ho_so_ntv.png)


Hiển thị thông tin cá nhân và hồ sơ nghề nghiệp của người tìm việc.

![Chỉnh sửa hồ sơ người tìm việc](screenshots/chinh_sua_ho_so_ntv.png)


Cho phép cập nhật thông tin hồ sơ, kỹ năng và kinh nghiệm làm việc.

![Hồ sơ nhà tuyển dụng](screenshots/ho_so_ntd.png)


Quản lý thông tin doanh nghiệp và tài khoản nhà tuyển dụng.

Tìm kiếm – Lọc việc làm (Người tìm việc)

![Danh sách việc làm](screenshots/chi_tiet_danh_sach_viec_ntv.png)


Hiển thị danh sách các công việc đang tuyển dụng.

![Tìm kiếm việc làm](screenshots/tim_kiem_danh_sach_viec_ntv.png)


Tìm kiếm công việc theo từ khóa.

![Lọc theo địa điểm](screenshots/loc_theo_dia_diem.png)


Lọc công việc theo khu vực làm việc.

![Lọc địa điểm trong danh sách việc](screenshots/loc_dia_diem_danh_sach_viec_ntv.png)


Áp dụng bộ lọc địa điểm trực tiếp trên danh sách kết quả.

![Bộ lọc nâng cao](screenshots/fillter_chon_them_bo_loc.png)


Lọc theo nhiều tiêu chí như hình thức làm việc và mức lương.

Ứng tuyển việc làm

![Chọn CV PDF để ứng tuyển](screenshots/chon_cv_pdf_ung_tuyen_viec_ntv.png)


Chọn và gửi CV dạng PDF khi ứng tuyển công việc.

![Lịch sử ứng tuyển](screenshots/lich_su_ung_tuyen.png)


Theo dõi các công việc đã ứng tuyển và trạng thái hồ sơ.

Quản lý tuyển dụng (Nhà tuyển dụng)

![Đăng tin tuyển dụng](screenshots/dag_tin_tuyen_dung_ntd.png)


Tạo và đăng tin tuyển dụng mới.

![Danh sách bài đăng tuyển dụng](screenshots/danh_sach_bai_dang_ntd.png)


Quản lý các tin tuyển dụng đã đăng.

![Duyệt đơn ứng tuyển](screenshots/duyet_don_ung_tuyen_ntd.png)


Xem và xử lý hồ sơ ứng viên theo từng tin tuyển dụng.

Nhắn tin

![Danh sách lịch sử nhắn tin](screenshots/list_lich_su_nhan_tin_cua_ntv.png)


Hiển thị danh sách các cuộc hội thoại của người tìm việc.

![Chi tiết tin nhắn](screenshots/chi_tiet_tin_nhan_ntv.png)


Gửi và nhận tin nhắn giữa người tìm việc và nhà tuyển dụng.

---


## 5. Cài đặt và chạy dự án

### 5.1. Clone repository
```bash
git clone https://github.com/conbobi/App_tim_viec_flutter.git

5.2. Cài đặt dependencies
flutter pub get

5.3. Khởi tạo cơ sở dữ liệu

Cơ sở dữ liệu SQLite được khởi tạo tự động thông qua phương thức
SQLiteService.init() khi ứng dụng khởi động.

5.4. Chạy ứng dụng
flutter run