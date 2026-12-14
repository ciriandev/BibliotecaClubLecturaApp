# BibliotecaClubLecturaApp
Aplicación móvil en Flutter (Material 3) para la gestión de la biblioteca del club de lectura.

## Funcionalidades
- **Libros**: catálogo con portadas de OpenLibrary, detalle, alta, edición y borrado. Cada libro muestra sus ejemplares libres («2 de 3 disponibles», «Todos prestados»).
- **Usuarios**: listado de socios y alta de nuevos usuarios.
- **Préstamos**: listado con estado (prestado / devuelto), fechas y filtros, registro de nuevos préstamos eligiendo libro, usuario y fecha, y botón para marcarlos como devueltos.
- **Control de stock**: solo se pueden prestar libros con ejemplares libres; si la API rechaza un préstamo (`409`), la app muestra su mensaje («No quedan ejemplares disponibles de …»).
- Estados de carga, vacío y error (con reintento) en todas las listas.

## Capturas

| Inicio | Libros | Detalle |
|:---:|:---:|:---:|
| <img src="docs/capturas/01_inicio.png" width="220"> | <img src="docs/capturas/02_libros.png" width="220"> | <img src="docs/capturas/03_detalle.png" width="220"> |

| Préstamos | Usuarios |
|:---:|:---:|
| <img src="docs/capturas/04_prestamos.png" width="220"> | <img src="docs/capturas/05_usuarios.png" width="220"> |

## Estructura
```
lib/
├── config/     # URL de la API (--dart-define)
├── models/     # Libro, Usuario, Prestamo, Disponibilidad
├── services/   # Llamadas HTTP a la API y errores (ApiException)
├── screens/    # Pantallas
├── theme/      # Tema Material 3 a partir de un color semilla
└── widget/     # Formularios y componentes reutilizables
```

## Tests
```bash
flutter test
```
Los tests de `test/stock_test.dart` no necesitan la API: usan un `MockClient` del paquete `http` que responde como lo haría el servidor (incluido el `409` sin ejemplares).

## Backend
La app consume la API REST [BibliotecaClubLectura](https://github.com/ciriandev/BibliotecaClubLectura) (.NET 9 + MySQL), que se puede levantar con `docker compose up`.

## Configurar la URL de la API
Por defecto la app apunta a `http://10.0.2.2:5067/api`, que es el PC visto desde el emulador de Android. Para un móvil real u otro servidor:

```bash
flutter run --dart-define=API_URL=http://IP_DE_TU_PC:5067/api
```

## Notas
Tenemos una api gratuita que no gestionamos nosotros de la que obtenemos las fotos de las portadas.

[Página explicativa de la API externa](https://openlibrary.org/dev/docs/api/covers)

Patrón de acceso a la URI de la API:
`https://covers.openlibrary.org/b/$key/$value-$size.jpg`

*key:* valor por el que vamos a buscar, en nuestro caso ISBN  
*value:* valor de busqueda, ISBN del libro  
*size:* tamaño de la image, en nuestro caso usamos S (pequeñas) o M (medianas), hay un tamaño más que es L (grandes).
