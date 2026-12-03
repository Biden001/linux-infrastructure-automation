# Tự động hóa triển khai và cấu hình hệ thống máy chủ Linux

Đồ án môn **Các vấn đề hiện đại của Truyền thông và Mạng máy tính** – Khoa CNTT, Trường Đại học Khoa học Huế.  
**Sinh viên thực hiện:** Đoàn Quang Huy (`23T1020245`) – Nhóm 7 | **Năm học:** 2026 – 2027

---

## 1. Tổng quan

Hệ thống sử dụng **WSL Ubuntu** (Control Node) kết hợp **Ansible**, **Bash Script** và **SSH** để quản trị tập trung và triển khai tự động dịch vụ trên các máy chủ **Ubuntu Server** (VMware) trong dải mạng `192.168.56.0/24`:

- **Web Server (`192.168.56.10`):** Cài đặt **Nginx** và triển khai trang **Server Status Dashboard** từ template Jinja2 (`index.html.j2`).
- **DHCP Server (`192.168.56.20`):** Tự nhận diện card mạng LAN, cài đặt **ISC-DHCP-Server** và cấp phát IP dải `192.168.56.100 – 192.168.56.150`.
- **Kiểm tra & Báo cáo:** Tự động hậu kiểm trạng thái dịch vụ (`systemctl is-active`) và xuất log vào `reports/`.

## 2. Kiến trúc & Luồng hoạt động

| Thành phần | Vai trò |
| :--- | :--- |
| **Windows 11 + WSL Ubuntu** | Máy điều khiển trung tâm (Ansible, Inventory, Playbook, Bash script). |
| **Ubuntu Server 1 (`192.168.56.20`)** | Máy chủ **DHCP** (`isc-dhcp-server`). |
| **Ubuntu Server 2 (`192.168.56.10`)** | Máy chủ **Web** (`nginx`). |
| **Windows 10 Pro** | Máy khách kiểm thử nhận IP động và truy cập Web HTTP. |

![Sơ đồ kết nối tổng thể](images/01-architecture.png)
![Sơ đồ luồng tự động hóa](images/02-automation-workflow.png)

## 3. Cấu trúc thư mục

```text
linux-infrastructure-automation/
├── images/                             # Sơ đồ kiến trúc và ảnh kết quả kiểm thử
└── linux-security-automation/
    ├── ansible.cfg                     # Cấu hình mặc định Ansible
    ├── clear.txt                       # Lệnh giải phóng khóa apt/dpkg
    ├── inventory/hosts.ini             # Khai báo host [web_servers], [dhcp_servers]
    ├── playbooks/
    │   ├── site.yml                    # Playbook triển khai Nginx & DHCP
    │   └── templates/index.html.j2     # Giao diện Web Dashboard
    ├── scripts/run_automation.sh       # Script điều phối & xuất báo cáo
    └── reports/                        # Báo cáo thực thi theo thời gian
```

## 4. Hướng dẫn chạy nhanh

1. **Chuẩn bị:** Trên máy chủ Ubuntu bật `openssh-server`; trên WSL cài `ansible` và `sshpass`:
   ```bash
   sudo apt update && sudo apt install -y ansible sshpass
   ```
2. **Cấu hình Inventory:** Điền IP và tài khoản SSH vào `linux-security-automation/inventory/hosts.ini`.
3. **Kiểm tra kết nối & chạy tự động hóa:**
   ```bash
   cd linux-security-automation
   ansible all -b -m ping
   chmod +x scripts/run_automation.sh
   ./scripts/run_automation.sh
   ```
4. *(Nếu gặp lỗi khóa `apt/dpkg` do `unattended-upgrades`)*: Chạy lệnh trong `clear.txt` để giải phóng khóa trước khi chạy lại Playbook.

## 5. Kết quả kiểm thử

- **Kết nối & Triển khai:** `ansible all -b -m ping` trả về `SUCCESS`; Playbook hoàn tất với `failed=0`, `unreachable=0` và đảm bảo tính lũy đẳng (Idempotency) khi chạy lại.
- **Dịch vụ & Máy khách:** Nginx và ISC-DHCP-Server đều ở trạng thái `active`; Windows 10 Pro nhận IP động đúng dải `192.168.56.100 – 192.168.56.150` và truy cập `http://192.168.56.10` thành công.

<details>
<summary>Xem ảnh minh chứng kết quả kiểm thử</summary>

| Nội dung | Minh chứng |
| :--- | :--- |
| Báo cáo thực thi Ansible | ![Ansible Report](images/05-ansible-execution-report.png) |
| Trạng thái Nginx | ![Nginx Status](images/03-nginx-service-status.png) |
| Trạng thái DHCP | ![DHCP Status](images/04-dhcp-service-status.png) |
| Kiểm tra DHCP trên Windows 10 | ![DHCP Client](images/06-dhcp-client-verification.png) |
| Giao diện Nginx Dashboard | ![Nginx Dashboard](images/07-nginx-dashboard-demo.png) |

</details>

## 6. Hạn chế & Hướng phát triển

- **Hạn chế:** Mật khẩu SSH đang lưu dạng văn bản thuần trong `hosts.ini`; mới triển khai 2 dịch vụ cơ bản trong mạng lab nội bộ.
- **Phát triển:** Dùng **SSH Key** + **Ansible Vault**, bổ sung hardening (UFW, SSH config, Fail2ban) và mở rộng thêm DNS/giám sát.
