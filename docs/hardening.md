# Hardening CIS Level 1

## Metoda

- Hardening: rola Ansible [`ansible-lockdown/UBUNTU24-CIS`](https://github.com/ansible-lockdown/UBUNTU24-CIS) 2.0.0 (CIS Benchmark 2.0.0), tylko tagi `level1-server`.
- Weryfikacja: OpenSCAP z treścią ComplianceAsCode 0.1.83, profil `cis_level1_server`.
- Skan wykonywany jest dwa razy w tym samym buildzie: przed hardeningiem i po nim (po restarcie VM).
- Raporty trafiają lokalnie do `reports/` (poza repozytorium).

## Wyniki (obraz 0.2.0)

| Skan | Spełnione | Niespełnione | Zgodność |
|---|---|---|---|
| Przed hardeningiem | 229 | 115 | 66,6% |
| Po hardeningu | 311 | 45 | 87,4% |

Zgodność = spełnione / (spełnione + niespełnione). Cel projektu (> 90%) nie jest jeszcze osiągnięty.

## Świadome wyjątki

| Reguła | Uzasadnienie |
|---|---|
| 5.2.4 (hasło wymagane dla sudo) | Administratorzy w Azure logują się kluczem SSH i nie mają hasła. Włączenie reguły odcięłoby dostęp administracyjny. |
| Hasło GRUB (`grub2_password`, `grub2_uefi_password`) | Hasło w obrazie byłoby wspólnym sekretem wszystkich VM, a maszyny w chmurze nie mają fizycznej konsoli. |
| Osobna partycja `/tmp` (`partition_for_tmp`) | Obraz bazowy z Marketplace ma jedną partycję systemową. |

## Pozostałe niezgodności (do analizy)

| Grupa | Przykłady | Wstępna ocena (niezweryfikowana) |
|---|---|---|
| Inny wybór narzędzia niż oczekuje skaner | `package_ufw_removed`, `*nftables*`, `package_timesyncd_installed`, `service_chronyd_disabled` | Rola używa `ufw` i `chrony`, a profil skanera oczekuje `nftables` i `timesyncd`. |
| Jakość haseł (11 reguł) | `accounts_password_pam_*` | Rola zapisuje ustawienia w `/etc/security/pwquality.conf.d/`. Skaner prawdopodobnie sprawdza tylko główny plik. |
| Uprawnienia plików | `file_groupowner_*`, `permissions_local_var_log` | Do sprawdzenia w raporcie. |
| Dostęp i SSH | `sshd_limit_user_access`, `sshd_use_strong_macs`, `use_pam_wheel_group_for_su` | Do sprawdzenia w raporcie. |

## Test obrazu

VM utworzona z wersji 0.2.0: logowanie kluczem SSH i `sudo` działają, `cloud-init` zakończony, brak usług w stanie `failed`, `ufw` aktywny (przychodzące tylko SSH), Secure Boot włączony, narzędzia buildowe usunięte.
