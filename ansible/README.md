# ansible

![Debian](https://img.shields.io/badge/Debian-13-A81D33?logo=debian&logoColor=white)
![Ansible](https://img.shields.io/badge/ansible--core-2.22-A81D33?logo=ansible&logoColor=white)
![Host](https://img.shields.io/badge/host-ThinkCentre_M700_Tiny-A81D33?logo=lenovo&logoColor=white)

Тук е конфигурацията на сървъра, ThinkCentre M700 Tiny с Debian 13. Playbook-ът се пуска от лаптопа по SSH и може да се пуска колкото пъти трябва, като всеки път връща сървъра в описаното тук състояние, включително общата парола, ако някой я е сменил.

Тъй като repo-то е публично, паролата на потребителите и IPv6 secret-ът не са в него. Те стоят в ansible vault, който е само локален.

> [!WARNING]
> Акаунтите `tux01`…`tux25` са с обща парола и вход с парола по SSH.
> Сървърът е за изолираната мрежа и не бива да се излага към интернет.

| Роля | Какво прави |
|---|---|
| `base` | locales, `doas` за админа, IPv6 stable-privacy |
| `ssh` | вход само с ключ, с изключение на групата `club`, на която е разрешена парола |
| `shell` | fish, посрещането при вход и prompt-ът, `btop`, `bat`, `eza` |
| `club` | потребителите, лимитите на user slice-а, страниците в `/srv/pages/`, инструментите за срещата |

## Настройка

### 1. Bootstrap

На чист Debian трябват `python3` и `opendoas`, инсталирани като root:

```sh
su -
apt install python3 opendoas
echo 'permit persist kiril as root' > /etc/doas.conf && chmod 0400 /etc/doas.conf
```

### 2. Ansible

На лаптопа трябват `ansible-core` и двете колекции от `requirements.yml`:

```sh
sudo dnf install ansible-core
ansible-galaxy collection install -r requirements.yml
```

Сървърът се достига през alias-а `thinkcentre` в `~/.ssh/config`, който сочи
IPv6 link-local адреса му, така че не зависи от IPv4 адреса от DHCP.

### 3. Тайни

```sh
cp host_vars/m700/vault.yml.example host_vars/m700/vault.yml
```

| Променлива | Какво е |
|---|---|
| `ipv6_stable_secret` | текущата стойност от сървъра: `doas /usr/sbin/sysctl -n net.ipv6.conf.default.stable_secret` |
| `club_password_hash` | hash на общата парола: `mkpasswd --method=yescrypt` на лаптопа |

```sh
ansible-vault encrypt host_vars/m700/vault.yml
```

`vault.yml` е в `.gitignore` и не излиза от компютъра.

### 4. Пускане

```sh
ansible-playbook site.yml --ask-vault-pass --check --diff
ansible-playbook site.yml --ask-vault-pass
```

Първата команда само показва какво ще се промени. „BECOME password“ е
паролата за `doas` на сървъра, а „Vault password“ е тази от `ansible-vault
encrypt`.

Пакетите се теглят от интернет. Без интернет, както е в стаята, се
пропускат:

```sh
ansible-playbook site.yml --ask-vault-pass --skip-tags packages
```
