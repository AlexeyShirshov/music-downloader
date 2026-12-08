# Настройка RELEASE_PAT для релизов

## Проблема

Branch protection на `main` требует:
- Pull request + 2 approving reviews
- Required status check `Test`

`GITHUB_TOKEN` (бот `github-actions[bot]`) не может получить эти approvals, поэтому workflow `release.yml` не может пушить напрямую.

## Решение

Использовать **PAT владельца** (Personal Access Token) с правами на push в репозиторий. Владелец — админ, а `enforce_admins=false` разрешает админам пушить напрямую.

## Шаги настройки

### 1. Создайте PAT

Откройте: https://github.com/settings/tokens/new?scopes=repo&description=RELEASE_PAT+for+music-downloader

Настройки:
- **Note**: `RELEASE_PAT for music-downloader`
- **Expiration**: `1 год` (или дольше)
- **Scopes**: отметьте **`repo`** (полный доступ к репозиториям)

Нажмите **Generate token** и скопируйте токен (начинается с `ghp_`).

### 2. Добавьте секрет в GitHub

**Вариант A — через скрипт (рекомендуется):**

```powershell
.\scripts\setup-release-pat.ps1 -Token "ghp_ваш_токен"
```

Или интерактивно:

```powershell
.\scripts\setup-release-pat.ps1
```

**Вариант B — вручную через gh CLI:**

```powershell
gh secret set RELEASE_PAT --repo AlexeyShirshov/music-downloader
# Вставьте токен, когда запросит
```

**Вариант C — через web UI:**

1. Откройте: https://github.com/AlexeyShirshov/music-downloader/settings/secrets/actions
2. Нажмите **New repository secret**
3. Name: `RELEASE_PAT`
4. Value: вставьте токен
5. Нажмите **Add secret**

### 3. Проверка

```powershell
gh secret list --repo AlexeyShirshov/music-downloader
```

Должен появиться секрет `RELEASE_PAT`.

### 4. Тест релиза

Запустите workflow вручную:

```powershell
gh workflow run release.yml --repo AlexeyShirshov/music-downloader -f bump=patch
```

Или через UI: **Actions** → **Release** → **Run workflow** → выберите `bump` → **Run workflow**.

## Как это работает

1. Workflow `release.yml` использует `secrets.RELEASE_PAT` для пуша в `main`.
2. PAT принадлежит вам (владельцу), у вас права админа.
3. `enforce_admins=false` разрешает админу пушить напрямую, минуя требования PR.
4. Branch protection остаётся активной для всех остальных (колaboraторов, ботов).

## Безопасность

- **PAT хранится только в GitHub Secrets** — зашифрован, недоступен в логах.
- **Scope `repo`** даёт доступ ко всем репозиториям — можно создать токен только для этого репозитория (но GitHub classic PAT не поддерживает repo-specific scopes).
- **Альтернатива**: используйте fine-grained PAT с ограниченными правами (но он не支持 `workflow` scope для `.github/workflows/*`).
- **Рекомендация**: установите срок действия PAT (например, 1 год) и обновляйте его регулярно.

## Troubleshooting

**Ошибка: "Не задан секрет RELEASE_PAT"**
→ Проверьте, что секрет добавлен: `gh secret list --repo AlexeyShirshov/music-downloader`

**Ошибка: "refusing to allow an OAuth App to create or update workflow"**
→ Это ограничение для HTTPS/OAuth-токенов. Через SSH (который использует `release.yml` после настройки PAT) это не применяется.

**PAT истёк**
→ Создайте новый токен и обновите секрет: `gh secret set RELEASE_PAT --repo AlexeyShirshov/music-downloader`