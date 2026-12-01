# router

![OpenWrt](https://img.shields.io/badge/OpenWrt-22.03.7-00B5E2?logo=openwrt&logoColor=white)
![Target](https://img.shields.io/badge/target-ramips%2Fmt7620-00B5E2?logo=openwrt&logoColor=white)
![Device](https://img.shields.io/badge/device-ZBT--WR8305RT-00B5E2?logo=openwrt&logoColor=white)
![License](https://img.shields.io/badge/license-MIT-blue)

Тук се build-ва OpenWrt image-ът за рутера, като мрежовата конфигурация е вградена в него и се прилага сама при първото му пускане.

Тъй като image-ът е публичен, то рутерът е с изключен WiFi по подразбиране, а SSH ключа за достъп и WiFi pre-shared-key-а не влизат в него. Тези неща се осигуряват от `provision.sh`, който се пуска след първото включване на рутера по LAN.

> [!WARNING]
> OpenWrt 22.03.7 е EOL и не получава security patches. Това е
> последният release за ZBT-WR8305RT. Рутерът е за
> изолирана мрежа и не бива да се излага към интернет.

## Настройка

### 1. Image

Build-ът става на Linux x86_64 с пакетите, които Image Builder изисква
(списъкът за Ubuntu е в `.github/workflows/router.yml`):

```sh
make image
```

Командата изтегля Image Builder-а за 22.03.7 в `.cache/`, проверява го срещу
`imagebuilder.sha256` и слага готовия image в `out/zbt-wr8305rt/`.

Вместо build image-ът може да се свали от release-ите на repo-то, заедно със
`sha256sums`:

```sh
sha256sum --check --ignore-missing sha256sums
```

### 2. Флашване

Image-ът е `*-sysupgrade.bin`. Флашва се без запазване на старите настройки
(`-n`), иначе вградената конфигурация не се прилага на чисто. Рутерът трябва
вече да е с OpenWrt и да е достъпен по SSH на текущия си адрес (за стандартен
OpenWrt — `192.168.1.1`):

```sh
scp -O out/zbt-wr8305rt/*-sysupgrade.bin root@192.168.1.1:/tmp/
ssh root@192.168.1.1 'sysupgrade -n /tmp/*-sysupgrade.bin'
```

`-O` е нужен, защото на OpenWrt няма SFTP сървър, а новият `scp` ползва SFTP
по подразбиране.

### 3. Първи boot

При първия boot конфигурацията от `common/files/etc/uci-defaults/` се прилага
веднъж. След това рутерът е на `192.168.67.1`, а компютър с кабел в LAN порт
получава адрес от `192.168.67.100`–`192.168.67.249`.

### 4. Тайни

```sh
cp .env.example .env
```

| Променлива | Какво е |
|---|---|
| `SSH_KEY` | Път до частния ключ; публичният е до него с `.pub` |
| `WIFI_SSID` | Име на Wi-Fi мрежата |
| `WIFI_KEY` | WPA2 ключ, 8–63 символа, без единични кавички |
| `ENABLE_WAN` | `1` включва WAN (DHCP + NAT), `0` оставя мрежата изолирана |

`.env` е в `.gitignore` и не излиза от компютъра.

```sh
make provision
```

Скриптът слага публичния ключ на рутера и проверява, че входът с ключ работи.
Едва след това изключва входа с парола, включва Wi-Fi и прилага `ENABLE_WAN`.
Оттук нататък достъпът е `ssh root@192.168.67.1` с ключа.
