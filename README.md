# Text Analyzer

Небольшое консольное приложение на Java 17. Оно принимает текст через аргументы командной строки и выводит количество символов, слов и строк.

## Требования

- JDK 17 или новее
- Maven 3.8 или новее
- Docker для локальной сборки и запуска контейнера

## Сборка и тестирование Java-приложения

```bash
mvn clean verify
```

Готовый JAR появится в `target/text-analyzer-1.0.0.jar`.

## Запуск без Docker

```bash
java -jar target/text-analyzer-1.0.0.jar "Hello world"
```

## Dockerfile и multistage build

Dockerfile использует две стадии. На стадии `build` Maven собирает приложение с JDK 17. На стадии `runtime` используется JRE 17; в финальный образ копируется только исполняемый JAR. Исходный код и инструменты сборки не попадают в runtime-образ. Контейнер запускается от непривилегированного пользователя.

## Локальная сборка и запуск Docker-образа

```bash
docker build -t text-analyzer:local .
docker run --rm text-analyzer:local "Hello world"
```

Ожидаемый вывод:

```text
Characters: 11
Words: 2
Lines: 1
```

## GitHub Actions

Workflow расположен в `.github/workflows/ci-cd.yml` и запускается при каждом `push`, `pull_request` и вручную через `workflow_dispatch`.

- Job `build` собирает Java-приложение, запускает JUnit-тесты, кэширует Maven-зависимости и сохраняет JAR как артефакт на 14 дней.
- Job `docker` запускается после успешной `build` для push и ручного запуска. Она собирает multi-stage Docker-образ и публикует его в GitHub Container Registry (GHCR). Для авторизации используется встроенный `GITHUB_TOKEN` с разрешением `packages: write`. На pull request публикация не запускается.
- Job `release` публикует JAR в GitHub Releases при отправке Git-тега, начинающегося с `v`.

## Docker image tags

- `latest` — актуальная сборка основной ветки.
- Имя ветки, например `main`, — сборка соответствующей ветки.
- `sha-<короткий-хеш>` — образ конкретного коммита.
- `v1.0.0` — образ, собранный при отправке Git-тега `v1.0.0`.

Имя образа формируется автоматически по полному имени репозитория в нижнем регистре: `ghcr.io/<owner>/<repository>`.

Для репозитория `popklop/GitHub-Actions-Java-DZ` адрес образа:

```text
ghcr.io/popklop/github-actions-java-dz
```

## Загрузка и запуск опубликованного образа

После успешного выполнения workflow и установки публичной видимости пакета выполните:

```bash
docker pull ghcr.io/popklop/github-actions-java-dz:latest
docker run --rm ghcr.io/popklop/github-actions-java-dz:latest "Hello world"
```

Для загрузки конкретной версии, если отправлен Git-тег `v1.0.0`:

```bash
docker pull ghcr.io/popklop/github-actions-java-dz:v1.0.0
docker run --rm ghcr.io/popklop/github-actions-java-dz:v1.0.0 "Hello world"
```

При первой публикации GHCR может создать пакет с приватной видимостью. Чтобы образ можно было скачивать без авторизации, откройте страницу пакета на GitHub, перейдите в `Package settings`, выберите `Change visibility` и установите `Public`.

## Публикация версии

```bash
git tag v1.0.0
git push origin v1.0.0
```

Отправка тега запускает сборку и тесты, публикацию JAR в GitHub Releases и Docker-образа с тегом `v1.0.0` в GHCR.
