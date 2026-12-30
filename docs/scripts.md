# 各腳本的修改內容與復原方式

這份文件給執行腳本前想確認影響範圍，或執行後想復原的人。內容依程式碼整理，復原步驟尚未驗證。

備份檔與原檔放在同一個目錄，檔名是 `<原檔名>.bak.<Unix 時間>`。多次執行會產生多份備份，請選擇正確的一份。

## 總覽

| 腳本 | 修改的內容 | 復原方式 |
|---|---|---|
| `Ubuntu24.sh` | 執行者的密碼（用 `sudo` 時為 root），以及 apt、SSH 與 UFW、時間三支腳本的內容 | 重新設定密碼；Ubuntu 若原本未啟用 root 密碼，執行 `sudo passwd -l root` |
| `apt/apt_mirror.sh` | `/etc/apt/sources.list.d/ubuntu.sources` 或 `debian.sources`；找不到時改 `/etc/apt/sources.list` | 還原備份後執行 `sudo apt update` |
| `network/sshd_secure_setup.sh` | `/etc/ssh/sshd_config` 的 `Port` 與 `PermitRootLogin` | 還原備份後執行 `sudo systemctl restart ssh` |
| `network/ufw_secure_setup.sh` | 同上，並安裝與啟用 `ufw`；可選修改 `/etc/ufw/before.rules` | `sudo ufw disable`；還原 `before.rules` 後執行 `sudo ufw reload` |
| `network/ssh_keygen.sh` | `~/.ssh` 的權限、金鑰檔；可選寫入 `~/.ssh/authorized_keys` | 刪除金鑰檔與 `authorized_keys` 中對應的一行 |
| `time/timedatectl-taipei.sh` | 安裝 `systemd-timesyncd` 與 `util-linux-extra`、時區、`/etc/systemd/timesyncd.conf`、硬體時鐘 | 還原備份並重新啟動 `systemd-timesyncd`；`sudo timedatectl set-timezone <原時區>`；Debian 另執行 `sudo timedatectl set-local-rtc 0` |
| `container/docker.sh` | `wget`、Docker 與其套件庫、開機啟動、`docker` 群組成員 | 移除 Docker 套件；`sudo gpasswd -d <使用者> docker` |
| `cloudflare/cloudflared.sh` | `curl`、`cloudflared`、`/usr/share/keyrings/cloudflare-public-v2.gpg`、`/etc/apt/sources.list.d/cloudflared.list` | 移除套件與這兩個檔案 |
| `cloudflare/warp.sh` | `cloudflare-warp`、`/usr/share/keyrings/cloudflare-warp-archive-keyring.gpg`、`/etc/apt/sources.list.d/cloudflare-client.list` | 移除套件與這兩個檔案 |
| `env/c.sh` | `gcc`、`g++` | `sudo apt remove gcc g++` |
| `env/python3.12.sh`、`python3.13.sh`、`python3.14.sh` | 編譯用套件、`/usr/local` 下的 `python3.x`；目前目錄會留下原始碼與壓縮檔 | 手動刪除 `/usr/local/bin` 與 `/usr/local/lib` 中該版本的檔案 |
| `env/uv.sh` | `curl`、`~/.local/bin` 中的 uv | 依 [uv 官方說明](https://docs.astral.sh/uv/getting-started/installation/#uninstallation)移除 |

## apt 鏡像站

1. 選擇鏡像站：`free.nchc.org.tw`、`mirror.twds.com.tw`、`mirrors.kernel.org` 或自行輸入主機名稱。
2. 選擇發行版：
   - `ubuntu`：替換 `archive.ubuntu.com/ubuntu`，以及 ARM 使用的 `ports.ubuntu.com/ubuntu-ports`。
   - `debian`：替換 `deb.debian.org/debian` 與 `ftp.*.debian.org/debian`。
   - Customized：依偵測到的系統，自行輸入一般來源與 security 來源，可以是路徑或完整網址。

x86 版 Ubuntu 與 Debian 只有選擇 Customized 時才會更改 security 來源。ARM 版 Ubuntu 的 security 若也使用 `ports.ubuntu.com`，會一起被替換。

## SSH 與 UFW

- SSH 埠預設為 22，root 登入預設為 `no`。
- 設定寫在 `/etc/ssh/sshd_config` 檔尾。若 `/etc/ssh/sshd_config.d/` 已有相同設定，實際生效的可能是該目錄中的值。
- UFW 預設拒絕連入、允許連出，並放行你輸入的 SSH 埠。80 與 443 埠預設不開放。
- 選擇丟棄 ICMP 時，會把 `before.rules` 中的 `destination-unreachable`、`time-exceeded`、`parameter-problem` 與 `echo-request` 改為 `DROP`。前三種也用於回報網路錯誤，不只影響 ping。

更改 SSH 埠後，先不要登出。執行下列指令，確認實際監聽的埠：

```bash
sudo ss -tlnp | grep -E 'sshd|systemd'
```

## SSH 金鑰

- 類型可選 `ed25519`（預設）、`rsa 4096` 或 `ecdsa 521`。
- 只輸入檔名會存到 `~/.ssh/`；輸入路徑則依路徑存放。
- 檔案已存在時會先詢問。選擇覆寫會**直接刪除舊金鑰，沒有備份**。

## 時間同步

- 時區設為 `Asia/Taipei`，NTP 使用 `stdtime.gov.tw` 的五台伺服器。
- Debian 會把硬體時鐘設為本地時間，Ubuntu 不會。
- 原本的時區沒有備份，執行前請先用 `timedatectl` 記下。

## Docker

- 使用 `get.docker.com` 的官方腳本安裝，包含 Compose 外掛。
- 會把執行者加入 `docker` 群組，重新登入後生效。這個群組的成員等同擁有 root 權限。

## Cloudflare WARP

執行前需要已安裝 `curl`、`gpg` 與 `lsb_release`。安裝套件時會停下來等待確認。

## Python

| 腳本 | 版本 |
|---|---|
| `python3.12.sh` | 3.12.16 |
| `python3.13.sh` | 3.13.18 |
| `python3.14.sh` | 3.14.10 |

原始碼從 python.org 下載，SHA-256 不符就停止。編譯時使用 `--enable-optimizations`。
