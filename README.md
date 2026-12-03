<p align="center">
  <img src=".github/banner.png" alt="ssh — LISTEN 0.0.0.0:8000" width="640">
</p>

---

[![router](https://github.com/Elsys-DevOps-Club/server-basics-lab/actions/workflows/router.yml/badge.svg)](https://github.com/Elsys-DevOps-Club/server-basics-lab/actions/workflows/router.yml)
[![router-v1.0.0](https://img.shields.io/badge/router-v1.0.0-326CE5?style=flat&labelColor=0B1220)](https://github.com/Elsys-DevOps-Club/server-basics-lab/releases/tag/router-v1.0.0)
![OpenWrt 22.03.7](https://img.shields.io/badge/OpenWrt-22.03.7-326CE5?style=flat&logo=openwrt&logoColor=white&labelColor=0B1220)
![Debian 13](https://img.shields.io/badge/Debian-13-326CE5?style=flat&logo=debian&logoColor=white&labelColor=0B1220)
![Ansible](https://img.shields.io/badge/Ansible-0B1220?style=flat&logo=ansible&logoColor=white)
![мрежа: air-gapped](https://img.shields.io/badge/%D0%BC%D1%80%D0%B5%D0%B6%D0%B0-air--gapped-326CE5?style=flat&labelColor=0B1220)
![код: MIT](https://img.shields.io/badge/%D0%BA%D0%BE%D0%B4-MIT-326CE5?style=flat&labelColor=0B1220)

Сетъпът зад срещата „server basics“: air-gapped мрежа от стар рутер с OpenWrt и ThinkCentre M700 Tiny с Debian, на който всички влизат по SSH.

В стаята няма интернет, затова всичко, от което срещата има нужда, е изтеглено и инсталирано преди нея.

## Какво има тук

| Къде | За какво |
|---|---|
| [`router/`](router/) | OpenWrt image за ZBT-WR8305RT, build-нат с Image Builder; [README](router/README.md) |
| [`ansible/`](ansible/) | конфигурацията на сървъра; [README](ansible/README.md) |
| [`.github/workflows/router.yml`](.github/workflows/router.yml) | build на image-а при промяна в `router/` и release при tag `router-v*` |

## Какво се случва на един сървър

Започнахме от това, което е на масата: рутер, малък компютър и нашите лаптопи. Всеки намери адреса си и се оказа, че всички започват с едни и същи числа - значи сме в една мрежа. После `ssh` отвори същия терминал, но вече на сървъра, и `whoami` изведнъж каза `tux07`.

Всеки пусна `python3 -m http.server` в празната си домашна и съседът видя в браузъра списък с файлове. Сложихме `index.html` и списъкът стана страница. Междувременно нещата се чупеха: порт 80 не е за нас, двама в един акаунт не могат да делят порт, а когато извадихме кабела на сървъра, всички сесии замръзнаха наведнъж.

Който стигна по-далеч, търсеше чий е даден порт, дали може да промени файловете на съседа и докъде го пуска машината - и така стигнахме до cgroups.

## Мрежата

| Какво | Стойност |
|---|---|
| LAN | `192.168.67.0/24` |
| Рутер | `192.168.67.1` |
| DHCP | `.100`–`.249` |
| ULA | случаен `/48`, генериран при първия boot |
| Домейн | `lan` |
| Сървър | по DHCP от pool-а |

## Сървърът

| Какво | Как |
|---|---|
| Потребители | `tux01`…`tux25` с обща парола, която се казва в стаята |
| Портове | `tuxNN` → `80NN`, конвенция, а не правило |
| Shell | fish с класически `user@host:path$` prompt |
| Домашни | `755`, всеки чете съседа, никой не пише при него |
| Страници | готови HTML страници в `/srv/pages/` |
| Лимити | 150 задачи и 512M RAM без swap на потребител, през systemd slice |
| Инструменти | `python3`, `ss`, `lsof`, `ps`, `btop`, `nano`, `sl` |
| Няма | `sudo`; портовете под 1024 са само за root |
