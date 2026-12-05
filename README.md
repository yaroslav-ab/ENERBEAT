# ENERBEAT — сайт барабанного шоу

Одностраничный сайт на Flutter Web: логотип и фото коллектива, «О нас», афиша (номера и костюмы с полноэкранным просмотром), «Этно», «Дюна», дополнительная информация, стоимость, Instagram и QR-код.

Сайт: https://yaroslav-ab.github.io/ENERBEAT/

## Сборка

```
flutter pub get
flutter build web --release --no-web-resources-cdn --base-href /ENERBEAT/
```

Готовые файлы — в `build/web`, они публикуются в ветку `gh-pages`.

## Deploy on Railway

Railpack не умеет собирать Flutter, поэтому Railway собирает проект по `Dockerfile`: Flutter 3.50.2 делает `flutter build web`, nginx раздаёт `build/web` на порту 8080.

## Где что менять

- `lib/sections/` — блоки страницы (тексты, порядок фото)
- `lib/theme.dart` — цвета и шрифты
- `assets/img/` — фотографии
