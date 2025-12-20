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

![Recruiter Dashboard](screenshots/recruiter_dashboard_page.png)

#### Đối với Người tìm việc
- Tìm kiếm việc làm
- Lọc theo tiêu chí (lương, vị trí, hình thức làm việc)
- Xem chi tiết công việc

**Màn hình minh họa:**

![Job List - Seeker](screenshots/seeker_job_list_page.png)

---

### 4.3. Quy trình ứng tuyển

- Người tìm việc nộp hồ sơ trực tiếp vào bài đăng tuyển dụng.
- Theo dõi lịch sử ứng tuyển và trạng thái hồ sơ.
- Nhà tuyển dụng xem và quản lý danh sách ứng viên theo từng công việc.

**Màn hình minh họa:**

![Job Detail](screenshots/job_detail_page.png)

---

### 4.4. Hệ thống chat

- Tự động tạo cuộc hội thoại giữa Người tìm việc và Nhà tuyển dụng khi có tương tác.
- Gửi và nhận tin nhắn thông qua logic xử lý cục bộ.
- Dữ liệu hội thoại và tin nhắn được lưu trữ bằng SQLite.

**Màn hình minh họa:**

![Chat Detail](screenshots/chat_detail_page.png)

---

## 5. Gợi ý bố cục ảnh chụp màn hình

| Chức năng | Màn hình | Mô tả |
|---------|---------|------|
| Đăng nhập | `login_page.dart` | Giao diện đăng nhập với bố cục đơn giản |
| Dashboard Người tìm việc | `seeker_job_list_page.dart` | Danh sách việc làm và thanh tìm kiếm |
| Dashboard Nhà tuyển dụng | `recruiter_dashboard_page.dart` | Quản lý bài đăng và ứng viên |
| Chi tiết công việc | `job_detail_page.dart` | Nội dung công việc và nút ứng tuyển |
| Chat | `chat_detail_page.dart` | Giao diện nhắn tin |
| Hồ sơ | `profile_page.dart` | Thông tin cá nhân hoặc doanh nghiệp |

---

## 6. Cài đặt và chạy dự án

### 6.1. Clone repository
```bash
git clone https://github.com/conbobi/App_tim_viec_flutter.git

6.2. Cài đặt dependencies
flutter pub get

6.3. Khởi tạo cơ sở dữ liệu

Cơ sở dữ liệu SQLite được khởi tạo tự động thông qua phương thức
SQLiteService.init() khi ứng dụng khởi động.

6.4. Chạy ứng dụng
flutter run