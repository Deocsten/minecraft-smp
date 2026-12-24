# Minecraft SMP – Java 1.12.2 → mới nhất + Bedrock (điện thoại)

[![Validate](https://github.com/Deocsten/minecraft-smp/actions/workflows/validate.yml/badge.svg)](https://github.com/Deocsten/minecraft-smp/actions/workflows/validate.yml)

Một server **SMP (survival nhiều người chơi)** chạy bằng Docker, cấu hình hoàn toàn bằng file trong repo này. Một server duy nhất nhưng vào được từ nhiều loại máy:

| Bạn chơi bằng | Vào server thế nào | Nhờ |
|---|---|---|
| PC – Java **mới nhất** (26.3, 26.4) | `IP:25565` | Paper + ViaVersion |
| PC – Java **1.12.2** (và 1.9 → 1.21.x) | `IP:25565` | ViaBackwards (xem [giới hạn độ cao](#giới-hạn-của-client-cũ)) |
| PC – Java 1.8.x / 1.7.x (vd. Karot Client 1.8.9) | `IP:25565` | ViaRewind (PvP kiểu 1.8 sẽ khác) |
| Android chơi bản Java (PojavLauncher, Zalith…) | `IP:25565` | như PC |
| **Điện thoại / máy tính bảng / console – Bedrock** | Add Server: `IP`, cổng **19132** | Geyser + Floodgate |

Người chơi Bedrock đăng nhập bằng tài khoản Xbox/Microsoft, **không cần mua bản Java**. Tên của họ có dấu chấm đứng trước (vd. `.TenXbox`).

> **GitHub không chạy được server Minecraft 24/7.** Repo này chứa *cấu hình* và các tự động hoá (kiểm thử, cập nhật, điều khiển từ xa). Server thật chạy trên một máy/VPS của bạn – xem [Chọn nơi chạy server](#chọn-nơi-chạy-server).

## Vì sao 26.3 mà không phải 26.4?

Từ 2026 Minecraft Java đổi cách đánh số phiên bản (26.1, 26.2, 26.3, 26.4…). Theo thông tin mình tìm được giữa tháng 12/2026, bản mới nhất là **26.4** (ra ngày 8/12/2026), nhưng:

- Paper 26.4 mới ở kênh *alpha* (thử nghiệm), bản ổn định của Paper là 26.3;
- Geyser (cầu nối Bedrock) mới hỗ trợ Java **26.3**.

Vì thế repo **ghim `MC_VERSION=26.3`** để crossplay chạy ổn. Người chơi dùng client 26.4 vẫn vào được nhờ ViaVersion. Khi Paper và Geyser đều hỗ trợ 26.4, đổi `MC_VERSION` trong `.env` (workflow *Check for a newer Minecraft version* sẽ mở issue nhắc bạn mỗi khi có bản Paper ổn định mới). Server cần **Java 25** – image Docker đã có sẵn.

## Chạy server

Cần một máy Linux/Windows/macOS có [Docker](https://docs.docker.com/get-docker/) (Docker Compose v2), 6 GB RAM trở lên cho cấu hình mặc định (4 GB cho game).

```bash
git clone https://github.com/Deocsten/minecraft-smp.git
cd minecraft-smp
cp .env.example .env
nano .env                      # đổi EULA=TRUE, RCON_PASSWORD, OPS (tên Java của bạn)
docker compose up -d           # lần đầu tải Paper + plugin, mất vài phút
./scripts/enable-bedrock.sh    # BẮT BUỘC một lần: bật đăng nhập Xbox cho người chơi Bedrock, rồi tự restart (hoặc action enable-bedrock)
```

Xem log: `docker compose logs -f mc`. Khi thấy dòng `Done (...)!` là server đã sẵn sàng.

Mở cổng trên router/firewall/panel của nhà cung cấp VPS: **25565/TCP** (Java) và **19132/UDP** (Bedrock).

Khi bật `EULA=TRUE` bạn đồng ý [Minecraft EULA](https://aka.ms/MinecraftEULA).

## Thêm bạn bè & quản trị

Whitelist mặc định **bật** (chỉ người trong danh sách mới vào được; op luôn vào được).

```bash
./scripts/rcon.sh whitelist add TenJava             # bạn chơi Java
./scripts/rcon.sh fwhitelist add TenXbox            # bạn chơi Bedrock (lệnh của Floodgate)
./scripts/rcon.sh op TenJava                        # cấp quyền admin
./scripts/rcon.sh list                              # ai đang online
```

Trên điện thoại, chạy các lệnh này bằng action `rcon` của *Server control*. Có thể ghi sẵn tên trong `.env`: `OPS=...`, `WHITELIST=...` (tên Java, cách nhau bằng dấu phẩy). Muốn server mở cho mọi người: `WHITELIST_ENABLED=false`.

**Admin cho người chơi Bedrock:** `OPS` chỉ nhận tên Java. Với tài khoản Bedrock: thêm vào whitelist bằng `fwhitelist add`, vào server một lần, rồi chạy `./scripts/rcon.sh op .TenXbox` (nhớ dấu chấm).

## Kết nối

- **Java (PC / Pojav):** Multiplayer → Add Server → `IP` (hoặc `IP:cổng` nếu đã đổi `JAVA_PORT`). Dùng client đúng phiên bản bạn muốn (1.12.2, 26.3, 26.4…).
- **Bedrock:** Play → Servers → Add Server → Server Address = `IP`, Port = `19132`.

### Giới hạn của client cũ

Server chạy bản mới nên **client cũ là "khách" được dịch giao thức**, không chơi được trọn vẹn như bản gốc:

- **Client dưới 1.17 (gồm 1.12.2, 1.8.9) không nhìn thấy và không tương tác được với block dưới y=0 và trên y=255** (theo tài liệu ViaBackwards). World mới của 1.18+ có địa hình từ y=-64 đến y=320, nên hang sâu (deepslate, kim cương ở tầng thấp, ancient city) chỉ chơi được bằng client 1.17 trở lên.
- Khối/vật phẩm mới hiển thị bằng hình thay thế, một số giao diện (vd. bàn rèn trên client cũ) không dùng được.
- 1.12.2 có **mod phía client** thì vẫn vào được; mod thêm khối/vật phẩm riêng sẽ không hoạt động vì server không phải server mod.

Nếu mục tiêu chính của bạn là chơi 1.12.2 trọn vẹn (mod, độ cao cũ), cần một server 1.12.2 thật – cách đó đánh đổi Bedrock và bản mới nhất, hãy nói để mình làm biến thể riêng.

## Điều khiển server từ GitHub (làm được trên điện thoại)

Workflow **Server control** (tab *Actions* → *Server control* → *Run workflow*) đăng nhập SSH vào VPS của bạn và chạy một thao tác:

| Thao tác | Làm gì |
|---|---|
| `status` | xem trạng thái và log gần nhất |
| `deploy` | đẩy cấu hình mới lên VPS, ghi file `.env` từ secret `ENV_FILE`, rồi chạy lại server |
| `enable-bedrock` | bật đăng nhập Xbox cho người chơi Bedrock (làm một lần, sau lần deploy đầu tiên) |
| `rcon` | gõ một lệnh vào console: điền lệnh vào ô *command*, ví dụ `whitelist add TenJava`, `op TenJava`, `fwhitelist add .TenXbox` |
| `restart` · `stop` · `start` | khởi động lại, tắt, bật server |
| `backup-now` | sao lưu thế giới ngay |

**Chuẩn bị một lần:**

1. Khi tạo VPS (Ubuntu 22.04 hoặc 24.04), dán toàn bộ nội dung [`scripts/cloud-init.yaml`](scripts/cloud-init.yaml) vào ô *User data* / *Cloud-init* của nhà cung cấp. Máy sẽ tự cài Docker, tạo user `deploy`, và mở cổng 22, 25565/TCP, 19132/UDP. Nếu không dùng cloud-init, chạy `scripts/setup-vps.sh` bằng root.
2. Đặt các secret sau ở *Settings → Secrets and variables → Actions*:

| Secret | Nội dung |
|---|---|
| `SSH_HOST` | IP hoặc tên miền của VPS |
| `SSH_USER` | `deploy` |
| `SSH_KEY` | khoá **riêng** SSH; khoá công khai tương ứng nằm trong `cloud-init.yaml` |
| `ENV_FILE` | toàn bộ nội dung file `.env` của server |
| `SSH_PORT`, `DEPLOY_PATH` | tuỳ chọn; mặc định 22 và `/opt/minecraft-smp` |

3. Chạy *Server control* → `deploy`, rồi chạy → `enable-bedrock`.

**Nếu bạn fork repo này:** tạo cặp khoá bằng `ssh-keygen -t ed25519`, thay dòng `ssh-ed25519 …` trong `cloud-init.yaml` bằng khoá công khai của bạn, và đặt `SSH_KEY` là khoá riêng tương ứng.

Các workflow khác: **Validate** (kiểm tra file và khởi động thử server thật mỗi lần push), **Check for a newer Minecraft version** (nhắc nâng cấp, chạy mỗi thứ Hai).

## Chọn nơi chạy server

| Cách | Ghi chú |
|---|---|
| **VPS** (Hetzner, Contabo, OVH, nhà cung cấp trong nước…) | Dễ nhất và ổn định. Chọn ≥ 6 GB RAM, ưu tiên máy ở Singapore/châu Á để ping thấp. Một số nhà cung cấp có gói miễn phí – kiểm tra điều kiện hiện hành. |
| **PC/laptop cũ ở nhà** | Cần mở cổng trên router. Nếu nhà mạng dùng CGNAT (không có IP công cộng) hãy dùng dịch vụ tunnel hỗ trợ TCP **và UDP** (vd. playit.gg) để Bedrock vào được. |
| **GitHub Actions / Codespaces** | **Không dùng.** Mỗi job tối đa vài giờ, không nhận kết nối từ ngoài, mất dữ liệu khi kết thúc, và điều khoản của GitHub không cho dùng Actions để chạy dịch vụ không liên quan tới việc build/test repo. |

## Backup, cập nhật, khôi phục

- Backup tự động mỗi 6 giờ vào `./backups` (giữ 7 ngày). Backup ngay: `docker compose exec backup backup now`.
- Plugin (Via*, Geyser, Floodgate) tự cập nhật mỗi lần server khởi động.
- Khôi phục: `docker compose stop mc`, giải nén file backup vào thư mục `data` (`tar -xzf backups/<file>.tgz -C data`), rồi `docker compose start mc`.
- **Đổi phiên bản Minecraft** (`MC_VERSION`) là một chiều: world không hạ phiên bản được. Luôn backup trước.

## Gỡ lỗi

| Hiện tượng | Cách xử lý |
|---|---|
| Container thoát ngay, báo `EULA` | Đặt `EULA=TRUE` trong `.env` |
| Bedrock vào bị đòi đăng nhập Java / không vào được | Chạy `./scripts/enable-bedrock.sh`; kiểm tra cổng **19132/UDP** đã mở (cả firewall của nhà cung cấp) |
| Client 1.12.2 báo sai phiên bản | Xem log: `docker compose logs mc | grep -i via`; đảm bảo ViaVersion + ViaBackwards đã load |
| Client 26.4 báo "outdated server" | ViaVersion chưa hỗ trợ bản client đó – cập nhật bằng `docker compose restart mc` |
| Thiếu RAM / lag | Giảm `VIEW_DISTANCE`, tăng `MC_MEMORY` nếu máy còn RAM |

## Giấy phép
[MIT](LICENSE). Repo không chứa phần mềm của Mojang; image Docker tải server về khi chạy.
