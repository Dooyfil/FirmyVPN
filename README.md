# FirmyVPN

VPN-клиент для **Windows** (Go + sing-box + Wails + React).

## Скачать

- **[Windows (установщик)](https://github.com/Dooyfil/FirmyVPN/releases/download/pc-version/FirmyVPN-Setup.exe)** — установщик FirmyVPN для ПК.

## Windows

Готовые файлы:

- `build/bin/FirmyVPN.exe` — приложение;
- `installer/FirmyVPN-Setup.exe` — установщик.

Сборка вручную:

```powershell
wails build -skipbindings -tags "with_gvisor,with_quic,with_dhcp,with_wireguard,with_utls,with_acme,with_clash_api,with_tailscale,with_ccm,with_ocm,with_cloudflared,with_naive_outbound,with_purego,with_usbip,with_openvpn,with_openconnect,badlinkname,tfogo_checklinkname0" -ldflags "-checklinkname=0"
# Установщик:
& "C:\Program Files (x86)\Inno Setup 6\ISCC.exe" installer\FirmyVPN.iss
```

Возможности: импорт ссылок из Telegram-бота (vless, vmess, trojan, ss, hysteria2, tuic, anytls, подписки в тексте/base64, sing-box JSON, Clash YAML), TUN и режим прокси, kill switch, выбор DNS, правила маршрутизации, пинг, график скорости, статистика трафика, тест скорости, логи, трей, автостарт, горячая клавиша Ctrl+Alt+V.

## Структура

```
app.go            — Wails-мост (мозг между UI и ядром)
internal/engine   — движок sing-box, туннель, статистика, пинг, speed test
internal/parse    — парсер ссылок/подписок
internal/store    — хранение серверов и настроек
frontend/         — React-интерфейс
installer/        — Inno Setup
```
