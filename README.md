# Linux-Setup

給剛裝好的 Debian / Ubuntu 主機使用的互動式 Bash 腳本：回答幾個問題，就能完成 apt 鏡像、SSH、防火牆、時間同步與常用開發工具的設定。

> **警告：更改 SSH 埠可能讓你連不回主機。**
> 在 Ubuntu 24.04，SSH 監聽的埠可能由 `ssh.socket` 決定，但腳本只重新啟動 `ssh` 服務，接著 UFW 只放行新的埠。結果可能是 SSH 仍在 22 埠，而 22 埠已被防火牆擋下。這是依程式碼推論，尚未驗證。
> 遠端主機請先沿用 22 埠。若一定要改，請保留主控台或目前的 SSH 連線，並從另一個視窗確認能用新埠登入後才登出。

## 快速開始

先閱讀[每支腳本會修改什麼、如何復原](docs/scripts.md)，並在測試機上執行。

```bash
git clone https://github.com/JW-Albert/Linux-Setup.git
cd Linux-Setup
sudo bash Ubuntu24.sh
```

`Ubuntu24.sh` 依序執行：

1. 用 `passwd` 變更密碼。以 `sudo` 執行時，改的是 **root** 的密碼，不是你目前的帳號。
2. 切換 apt 鏡像站。
3. 設定 SSH 埠與 root 登入，並啟用 UFW。
4. 設定台灣時區與 NTP。

需求：Debian 12 / 13 或 Ubuntu 24.04 以上、root 或 `sudo` 權限、網路連線。腳本不會檢查系統版本。

## 個別執行

| 用途 | 指令 |
|---|---|
| 切換 apt 鏡像站 | `sudo bash apt/apt_mirror.sh` |
| 只設定 SSH | `bash network/sshd_secure_setup.sh` |
| 設定 SSH 與 UFW | `bash network/ufw_secure_setup.sh` |
| 產生 SSH 金鑰 | `bash network/ssh_keygen.sh` |
| 時區與時間同步 | `bash time/timedatectl-taipei.sh` |
| Docker 與 Compose 外掛 | `bash container/docker.sh` |
| Cloudflare Tunnel | `bash cloudflare/cloudflared.sh` |
| Cloudflare WARP | `bash cloudflare/warp.sh` |
| gcc 與 g++ | `bash env/c.sh` |
| 編譯安裝 Python | `bash env/python3.14.sh`，另有 3.12 與 3.13 |
| uv | `bash env/uv.sh` |

`ssh_keygen.sh` 與 `uv.sh` 只作用於執行者的家目錄，請勿加 `sudo`。`docker.sh` 也不要加 `sudo`，否則加入 `docker` 群組的會是 root。

## 關鍵設計決策

- **Python 不取代系統版本。** 系統工具依賴內建的 `python3`，所以腳本用 `make altinstall` 裝成 `python3.x`，並以寫死的 SHA-256 驗證原始碼。代價是編譯較久、版本要手動更新，而且沒有解除安裝指令。
- **鏡像站預設不處理 security 來源。** 不是每個鏡像站都提供 security 套件庫，所以只有選擇 Customized 才會更改。代價是安全更新仍從官方站下載。
- **先放行 SSH 埠，再啟用 UFW。** 避免啟用防火牆時切斷連線。代價是它只放行你輸入的埠，無法防止上方警告的情況。

## 限制

- 所有腳本都尚未驗證，repo 沒有自動測試或 CI。
- `apt_mirror.sh` 只替換官方網址。換過一次後，要先還原備份才能再換到其他鏡像站。
- ARM 版 Ubuntu 請勿選 `mirrors.kernel.org`：2026-12-30 查詢時，它沒有 noble 的 `ubuntu-ports`。
- 選擇 Customized 時，`free.nchc.org.tw` 與 `mirrors.kernel.org` 在同一天查詢都沒有 trixie 的 `debian-security`；`mirror.twds.com.tw` 有。
- SSH 埠與 root 登入選項不會檢查輸入是否合法，也不會先執行 `sshd -t`。
- 丟棄 ICMP 只修改 IPv4 規則。

## 文件

- [各腳本的修改內容與復原方式](docs/scripts.md)
