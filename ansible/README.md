# m700 — Ansible

Debian 13 home server. Run from the laptop over IPv6 link-local (`thinkcentre` alias in `~/.ssh/config`).

## Setup

```sh
ansible-galaxy collection install -r requirements.yml
cp host_vars/m700/vault.yml.example host_vars/m700/vault.yml
$EDITOR host_vars/m700/vault.yml
ansible-vault encrypt host_vars/m700/vault.yml
```

## Run

```sh
ansible-playbook site.yml --ask-vault-pass --check --diff   # dry run
ansible-playbook site.yml --ask-vault-pass
```

`doas` asks for the password via `become_ask_pass`.

Packages need internet. Without it (the meetup room), skip them:

```sh
ansible-playbook site.yml --ask-vault-pass --skip-tags packages
```

## Bootstrap (fresh install)

Needs `python3` and `opendoas` on the host, installed as root:

```sh
su -
apt install python3 opendoas
echo 'permit persist kiril as root' > /etc/doas.conf && chmod 0400 /etc/doas.conf
```

## Notes

- The stable-privacy sysctl takes effect after a reboot.
- Club users are `tux01`…`tux25` (`club_users` in `host_vars/m700/vars.yml`). They share the password from the vault; a run resets it if someone changed it.
- Homes are `0755`: everyone can read their neighbour's files, nobody can write them.
- Every user slice (admin included) is capped at 150 tasks and 512M RAM without swap (`/etc/systemd/system/user-.slice.d/`).
- Ready-made pages live in `roles/club/files/pages/` and are copied to `/srv/pages/` (root-owned, world-readable).
