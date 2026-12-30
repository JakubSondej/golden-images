# Pipeline (GitHub Actions)

## Workflowy

| Workflow | Kiedy | Co robi | Dostęp do Azure |
|---|---|---|---|
| `validate` | pull request do `develop` lub `main` | `terraform validate`, `packer validate`, `shellcheck`, składnia Ansible | brak |
| `build` | zmiany w `packer/` lub `ansible/` na `develop`, co poniedziałek, ręcznie | build, hardening, skan OpenSCAP, publikacja do galerii | OIDC |

Obrazy z pipeline'u mają wersję `0.3.<numer uruchomienia>`. Raporty OpenSCAP są artefaktem uruchomienia (14 dni).

## Logowanie bez sekretów (OIDC)

1. Job w środowisku `azure` prosi GitHub o krótkotrwały token OIDC.
2. Azure sprawdza, czy `subject` tokenu zgadza się z federated credential tożsamości `id-golden-github`.
3. Azure wydaje token dostępu. Nigdzie nie jest zapisane hasło ani klucz.

GitHub sekrety `AZURE_CLIENT_ID`, `AZURE_TENANT_ID` i `AZURE_SUBSCRIPTION_ID` to identyfikatory, nie hasła. Są sekretami tylko po to, żeby były maskowane w publicznych logach.

## Uprawnienia tożsamości

| Zakres | Rola | Po co |
|---|---|---|
| `rg-golden-build` | `Contributor` | tymczasowa VM buildowa |
| galeria `galgolden` | `Compute Gallery Artifacts Publisher` | publikacja wersji obrazu |
| subskrypcja | własna rola `golden-images-marketplace-read` (tylko odczyt wersji obrazów) | wyszukanie obrazu bazowego |

## Zabezpieczenia

- Środowisko `azure` dopuszcza tylko gałęzie `develop` i `main`, więc pull request z forka nie dostanie tokenu.
- Akcje są przypięte do commitów.
- Jednocześnie działa jeden build.
- Po każdym buildzie pipeline usuwa zasoby oznaczone jego `build_id`, gdyby Packer ich nie posprzątał.

## Konfiguracja w GitHubie (jednorazowo)

Settings → Environments → `azure`:

- Deployment branches and tags: tylko `develop` i `main`.
- Environment secrets: `AZURE_CLIENT_ID`, `AZURE_TENANT_ID` (z `terraform output`), `AZURE_SUBSCRIPTION_ID`.
