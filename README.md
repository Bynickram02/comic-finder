# Cómic Finder

App móvil hecha con **Flutter** para descubrir mangas y cómics: se explora un catálogo de 500 títulos con portadas, géneros, puntuaciones y recomendaciones, y **funciona sin internet** después de la primera descarga.

## Sobre el proyecto

Soy estudiante de **Ingeniería de Software en la UPC** y este es un **proyecto personal** que hice para practicar desarrollo móvil. Quería ir más allá de una app de ejemplo, así que me puse como meta resolver tres cosas que aparecen en apps reales:

- consumir una API externa,
- que la app siga siendo útil sin conexión,
- y organizar el código con una arquitectura que se pueda mantener (DDD por capas).

## Capturas

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/01-login.png" width="220" alt="Inicio de sesión"><br><sub>Inicio de sesión</sub></td>
    <td align="center"><img src="docs/screenshots/02-registro.png" width="220" alt="Registro"><br><sub>Registro</sub></td>
    <td align="center"><img src="docs/screenshots/03-descarga.png" width="220" alt="Descarga inicial"><br><sub>Descarga del catálogo</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/04-descubrir.png" width="220" alt="Descubrir"><br><sub>Descubrir</sub></td>
    <td align="center"><img src="docs/screenshots/05-filtro.png" width="220" alt="Filtro por género"><br><sub>Filtro por género y valoración</sub></td>
    <td align="center"><img src="docs/screenshots/06-detalle.png" width="220" alt="Detalle"><br><sub>Detalle y recomendaciones</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/07-favoritos.png" width="220" alt="Favoritos"><br><sub>Favoritos</sub></td>
    <td align="center"><img src="docs/screenshots/08-sin-internet.png" width="220" alt="Sin internet"><br><sub>Sin internet (modo avión)</sub></td>
    <td align="center"><img src="docs/screenshots/09-detalle-sin-internet.png" width="220" alt="Detalle sin internet"><br><sub>Detalle sin internet</sub></td>
  </tr>
</table>

## Qué hace

- **Catálogo offline:** la primera vez descarga 500 mangas populares (datos y portadas) y los guarda en el teléfono. Desde entonces no necesita conexión.
- **Búsqueda y filtros:** por título, por género (14 géneros) y ordenados por popularidad o por mejor valorados.
- **Detalle:** puntuación, año, capítulos, estado, géneros, sinopsis y una sección "Si te gustó este, prueba...".
- **Sorpréndeme:** abre un cómic al azar de los que estás viendo.
- **Cuentas y favoritos:** registro e inicio de sesión locales; cada usuario guarda sus propios favoritos.
- **Actualizar datos:** se puede volver a descargar el catálogo cuando hay internet. Si falla, se conservan los datos anteriores.

## Arquitectura

El código está organizado por funcionalidad y, dentro de cada una, en capas de DDD. Las capas internas no conocen a las externas: el dominio no sabe que existe AniList ni `SharedPreferences`.

```
lib/
├── main.dart            arranque
├── app.dart             tema y pantalla inicial (login → descarga → app)
├── injection.dart       raíz de composición: conecta todas las piezas
├── core/                piezas compartidas
└── features/
    ├── auth/            cuentas y sesión
    ├── catalog/         cómics, búsqueda y descarga
    └── favorites/       favoritos por usuario
        ├── domain/          entidades, objetos de valor, reglas y contratos
        ├── application/     casos de uso (una acción por clase)
        ├── infrastructure/  API, archivos y almacenamiento local
        └── presentation/    pantallas y controladores
```

Algunos ejemplos de cómo se aplica:

- `Email` es un objeto de valor: no puede existir un correo inválido dentro de la lógica.
- `Catalog` es un agregado con la búsqueda, el filtrado y las recomendaciones (`Catalog.search`), y se prueba sin emulador.
- Los repositorios se declaran como contratos en `domain/` y se implementan en `infrastructure/`. Cambiar de API o de almacenamiento solo toca esa capa.
- `injection.dart` es el único lugar que conoce las implementaciones concretas.

## Tecnologías

- **Flutter** y **Dart**
- **AniList** (API GraphQL pública) como fuente de datos
- `provider` para el estado, `http` para la red
- `shared_preferences` para cuentas y favoritos, y un archivo JSON local para el catálogo
- `cached_network_image` y `flutter_cache_manager` para guardar las portadas
- `crypto` para guardar las contraseñas como hash con salt

## Cómo ejecutarlo

Necesitas tener [Flutter](https://docs.flutter.dev/get-started/install) instalado y un emulador o teléfono Android.

```bash
git clone https://github.com/Bynickram02/comic-finder.git
cd comic-finder
flutter pub get
flutter run
```

La primera vez que entres se descargará el catálogo, así que necesitas conexión en ese momento.

> En Windows, para compilar proyectos con plugins hay que activar el **Modo de desarrollador** (Configuración → Para programadores).

Para correr las pruebas:

```bash
flutter test
```

## Limitaciones

- **El login es solo local.** Las cuentas se guardan en el propio dispositivo y no hay servidor. Sirve para separar los favoritos de cada persona, no es seguridad real.
- **Las sinopsis están en inglés**, porque AniList no ofrece traducciones. La interfaz, los géneros y los estados sí están en español.
- El catálogo incluye los **500 títulos más populares**, no toda la base de datos de AniList.

## Créditos

Los datos y las portadas provienen de [AniList](https://anilist.co). Las portadas pertenecen a sus autores y editoriales; se usan aquí únicamente con fines educativos y sin ánimo de lucro.

## Autor

**Nickolas Ramirez** · estudiante de Ingeniería de Software, UPC · [@Bynickram02](https://github.com/Bynickram02)
