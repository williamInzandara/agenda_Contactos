
# Agenda Dual DB (Flutter + SQLite + Hive)

Este proyecto de ejemplo muestra una **Agenda de Contactos** en Flutter que usa **dos bases de datos**:
- **SQLite** (a través de sqflite) para los contactos (relacional).
- **Hive** para preferencias locales (no relacional), como modo oscuro y favoritos.

## 🚀 Cómo ejecutar en Android (VS Code o terminal)
1. Asegúrate de tener Flutter y el SDK de Android configurados (`flutter doctor`).
2. Descomprime este proyecto y abre la carpeta en VS Code.
3. Ejecuta en la raíz del proyecto:
   ```bash
   flutter create .
   flutter pub get
   flutter run
   ```
   > `flutter create .` generará las carpetas de plataforma (android/ios) si no existen.

## 📦 Funcionalidades
- CRUD de contactos en SQLite (crear, listar, editar, eliminar).
- Favoritos guardados en Hive (lista de IDs).
- Tema claro/oscuro guardado en Hive.
- Búsqueda simple por nombre.

## 🗄️ Estructura
- `lib/database/contact_db.dart`: acceso a SQLite.
- `lib/models/contact.dart`: modelo de datos.
- `lib/hive/hive_config.dart`: inicialización y cajas de Hive.
- `lib/screens/home_page.dart`: UI principal.

¡Listo para tu caso de estudio! 👍
