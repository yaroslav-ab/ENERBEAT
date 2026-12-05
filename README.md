# ENERBEAT — сайт барабанного шоу

Одностраничный сайт на Flutter Web: логотип и фото коллектива, «О нас», афиша (номера и костюмы с полноэкранным просмотром), «Этно», «Дюна», дополнительная информация, стоимость, Instagram и QR-код.

Сайт: https://<логин>.github.io/enerbeat-site/

## Сборка

```
flutter pub get
flutter build web --release --no-web-resources-cdn --base-href /enerbeat-site/
```

Готовые файлы — в `build/web`, они публикуются в ветку `gh-pages`.

## Где что менять

- `lib/sections/` — блоки страницы (тексты, порядок фото)
- `lib/theme.dart` — цвета и шрифты
- `assets/img/` — фотографии
