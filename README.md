# Linux-Setup

這是一個用於快速設定 Debian / Ubuntu 系統的腳本集合，涵蓋 apt 鏡像站切換、SSH 與防火牆安全設定、時間同步、開發環境與常用服務安裝。

## 📁 專案結構

```
Linux-Setup/
├── Ubuntu24.sh                  # Ubuntu 24.04 一鍵基礎設定（改密碼、鏡像站、UFW、時間同步）
├── apt/
│   └── apt_mirror.sh            # 互動式切換 apt 鏡像站（Ubuntu / Debian）
├── network/
│   ├── ssh_keygen.sh            # 互動式產生 SSH 金鑰，可選擇寫入 authorized_keys
│   ├── sshd_secure_setup.sh     # 單獨的 SSH 安全設定
│   └── ufw_secure_setup.sh      # SSH 設定 + UFW 防火牆（可選 ICMP 丟棄）
├── time/
│   └── timedatectl-taipei.sh    # 台灣時區與 NTP 時間同步設定（自動偵測 Debian / Ubuntu）
├── container/
│   └── docker.sh                # Docker 與 Docker Compose 外掛安裝
├── cloudflare/
│   ├── cloudflared.sh           # Cloudflare Tunnel (cloudflared) 安裝
│   └── warp.sh                  # Cloudflare WARP 用戶端安裝
├── env/
│   ├── c.sh                     # GCC / G++ 安裝
│   ├── python3.12.sh            # 從原始碼編譯安裝 Python 3.12
│   ├── python3.13.sh            # 從原始碼編譯安裝 Python 3.13
│   ├── python3.14.sh            # 從原始碼編譯安裝 Python 3.14
│   └── uv.sh                    # 安裝 uv（Python 套件與專案管理工具）
└── README.md
```

## 🚀 功能說明

### 1. Ubuntu 24.04 一鍵基礎設定 (`Ubuntu24.sh`)
依序執行：
1. 變更目前使用者密碼（`passwd`）
2. 切換 apt 鏡像站（`apt/apt_mirror.sh`）
3. SSH 與 UFW 防火牆安全設定（`network/ufw_secure_setup.sh`）
4. 時間同步設定（`time/timedatectl-taipei.sh`）

### 2. apt 鏡像站切換 (`apt/apt_mirror.sh`)
- 互動式選單選擇鏡像站：
  1. Taiwan: `free.nchc.org.tw`
  2. Taiwan: `mirror.twds.com.tw`
  3. US: `mirrors.kernel.org`
  4. 自訂（輸入主機名稱）
- 再選擇發行版：
  1. `ubuntu`：來源改為 `http://<鏡像站>/ubuntu`
  2. `debian`：來源改為 `http://<鏡像站>/debian`
  3. Customized：依偵測到的系統，自行輸入 source 與 security 路徑（可輸入鏡像站上的路徑或完整 URL）
- security 來源只有在發行版選擇 Customized 時才會變更，其餘情況維持官方 security 伺服器
- 支援 deb822 格式（`/etc/apt/sources.list.d/ubuntu.sources`、`debian.sources`）與傳統 `/etc/apt/sources.list`
- Ubuntu：替換 `archive`、`ports`（ARM 改用 `<source>-ports`）；Customized 時另替換 `security.ubuntu.com`
- Debian：替換 `deb.debian.org/debian`、`ftp.*.debian.org/debian`；Customized 時另替換 `debian-security`
- 修改前自動備份，完成後執行 `apt update`

### 3. SSH 安全設定 (`network/sshd_secure_setup.sh`)
- 備份 `sshd_config`
- 自訂 SSH 連接埠（預設 22）與 root 登入策略（預設 no）
- 重新啟動 SSH 服務

### 3-1. SSH 金鑰產生 (`network/ssh_keygen.sh`)
- 為目前使用者產生 SSH 金鑰（請勿以 sudo 執行，否則會產生在 root 的家目錄）
- 可選擇金鑰類型：`ed25519`（預設）、`rsa 4096`、`ecdsa 521`
- 可自訂金鑰檔名（預設 `id_<類型>`）：只輸入名稱會存到 `~/.ssh/`，輸入路徑則照路徑存放
- 檔案已存在時詢問是否覆寫（預設否）
- 可自訂註解（預設 `使用者@主機名稱`），密碼由 `ssh-keygen` 詢問（留空即無密碼）
- 可選擇是否將公鑰加入 `~/.ssh/authorized_keys`（預設否，已存在則略過），並自動設定 `700` / `600` 權限
- 完成後顯示指紋與公鑰內容

### 4. SSH + UFW 防火牆設定 (`network/ufw_secure_setup.sh`)
- 包含上述 SSH 設定
- 安裝 UFW，預設拒絕入站、允許出站
- 放行自訂 SSH 連接埠，可選擇開放 80 / 443
- 可選擇是否丟棄 ICMP（預設否）；選是則備份 `/etc/ufw/before.rules` 並將 ICMP 規則改為 DROP

### 5. 時間同步設定 (`time/timedatectl-taipei.sh`)
- 安裝 `systemd-timesyncd` 與 `util-linux-extra`（hwclock）
- 時區設為 `Asia/Taipei`
- NTP 指定為台灣標準時間伺服器（`*.stdtime.gov.tw`），修改前備份 `timesyncd.conf`
- Debian 額外將硬體時鐘設為本地時間（`set-local-rtc 1`）
- 寫入硬體時鐘並顯示目前時間狀態

### 6. Docker 安裝 (`container/docker.sh`)
- 更新系統並安裝 wget
- 使用官方腳本 `get.docker.com` 安裝 Docker，並一併安裝 Docker Compose 外掛（`docker compose`）
- 啟用 Docker 開機自動啟動，顯示 Docker 與 Compose 版本

### 7. Cloudflare
- **`cloudflare/cloudflared.sh`**：新增 Cloudflare 軟體源並安裝 `cloudflared`（Cloudflare Tunnel）
- **`cloudflare/warp.sh`**：新增 Cloudflare WARP 軟體源並安裝 `cloudflare-warp`

### 8. 開發環境 (`env/`)
- **`c.sh`**：安裝 `gcc`、`g++`
- **`python3.12.sh` / `python3.13.sh` / `python3.14.sh`**：從 python.org 下載原始碼並編譯安裝

| 腳本 | 版本 |
|---|---|
| `python3.12.sh` | 3.12.16 |
| `python3.13.sh` | 3.13.18 |
| `python3.14.sh` | 3.14.10 |

- 下載後以 SHA-256 驗證完整性，驗證失敗即停止
- 使用 `--enable-optimizations` 編譯，以 `make altinstall` 安裝為 `python3.x`，不會覆蓋系統的 `python3`
- **`uv.sh`**：使用官方安裝腳本（`astral.sh/uv/install.sh`）安裝 uv 至 `~/.local/bin`
  - 只安裝給目前使用者，請勿以 sudo 執行
  - 安裝後開新的 shell，或執行 `source ~/.local/bin/env` 即可使用
  - 可用 `uv python install 3.14` 直接安裝預編譯 Python，不需自行編譯

## 📋 使用前準備

### 系統需求
- Debian 12 / 13 或 Ubuntu 24.04+
- root 權限或 sudo 權限
- 可連網

### 權限要求
- 多數腳本內部使用 `sudo`；`Ubuntu24.sh`、`apt/apt_mirror.sh` 需以 root 或 sudo 執行

## 🔧 使用方法

### 🚀 推薦：Ubuntu 24.04 一鍵基礎設定
```bash
sudo bash Ubuntu24.sh
```
執行過程會互動詢問：
- 新密碼
- apt 鏡像站與發行版（Customized 可自訂 source / security 路徑）
- SSH 連接埠（預設 22）
- 是否允許 root 登入（預設 no）
- 是否開放 80 / 443（預設否）
- 是否丟棄 ICMP（預設否）

### 📋 個別腳本使用
```bash
# 切換 apt 鏡像站
sudo bash apt/apt_mirror.sh

# 產生 SSH 金鑰（勿使用 sudo）
bash network/ssh_keygen.sh

# 只設定 SSH
bash network/sshd_secure_setup.sh

# SSH + 防火牆（可選 ICMP DROP）
bash network/ufw_secure_setup.sh

# 時間同步（Debian 12/13、Ubuntu 24.04+）
bash time/timedatectl-taipei.sh

# Docker 安裝
bash container/docker.sh

# Cloudflare Tunnel / WARP
bash cloudflare/cloudflared.sh
bash cloudflare/warp.sh

# GCC / G++
bash env/c.sh

# Python（擇一版本）
bash env/python3.14.sh

# uv（勿使用 sudo）
bash env/uv.sh
```

## ⚠️ 重要注意事項

### 安全提醒
1. **SSH 連接埠變更**：`sshd_secure_setup.sh`、`ufw_secure_setup.sh`（及 `Ubuntu24.sh`）會詢問 SSH 連接埠（預設 22），若改為其他埠號，請記下新埠號後再登出。
2. **防火牆啟用**：`ufw_secure_setup.sh` 會啟用 UFW，執行前請確認需要放行的連接埠。
3. **ICMP 丟棄**：防火牆腳本詢問是否丟棄 ICMP 時選 y，機器將無法被 ping 到（預設 N，不變更）。
4. **備份檔案**：`sshd_config`、`before.rules`、`timesyncd.conf`、apt 來源檔修改前都會在同目錄備份，並附加時間戳。
5. **security 來源**：預設維持官方 security 伺服器；若在 Customized 中改用鏡像站，請確認該鏡像站有提供 security 路徑（如 `debian-security`）。

## 🔍 故障排除

### 常見問題
1. **權限錯誤**：確認以 root 或 sudo 執行
2. **網路連線問題**：檢查網路設定與防火牆規則
3. **服務啟動失敗**：檢查 systemd 服務狀態
4. **Python SHA-256 驗證失敗**：重新下載，或確認 python.org 上的校驗碼

### 檢查服務狀態
```bash
# SSH 服務
sudo systemctl status ssh

# Docker 服務
sudo systemctl status docker

# 防火牆狀態
sudo ufw status

# 時間同步服務
sudo systemctl status systemd-timesyncd
timedatectl status
```

## 📝 版本資訊

- **版本**：4.0.0
- **最後更新**：2026 年 11 月 28 日
- **支援系統**：Debian 12/13、Ubuntu 24.04+
- **主要更新**：
  - 腳本依功能分類至子資料夾
  - 新增 `Ubuntu24.sh` 一鍵設定與互動式 apt 鏡像站選單
  - 時間同步腳本整合為 `time/timedatectl-taipei.sh`
  - Docker 改用官方 Compose 外掛，移除舊版 docker-compose 1.29.2
  - Python 3.12 / 3.13 / 3.14 皆改為從原始碼編譯安裝最新版
  - 新增 Cloudflare WARP 安裝腳本
  - 新增 uv 安裝腳本
  - 所有腳本每個步驟前皆會顯示說明訊息

## 🤝 貢獻

歡迎提交 Issue 和 Pull Request 來改善這個專案。

## 📄 授權

本專案採用 MIT 授權條款。

---

**⚠️ 重要提醒**：這些腳本會修改系統重要設定，請先在測試環境中測試，並確認了解每個腳本的功能後再於正式環境使用。
