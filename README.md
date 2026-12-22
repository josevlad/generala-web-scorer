# Generala (web)

Versión web de `generala_scorer`, hecha con Flutter.

- Probar en local: `flutter run -d chrome --web-port 8080`
- Diseño: una columna en celular, dos columnas desde 640 px y panel lateral de jugadores desde 1024 px (`lib/core/layout/responsive.dart`).
- Publicar: cada push a `main` compila y publica en GitHub Pages (`.github/workflows/deploy.yml`).
