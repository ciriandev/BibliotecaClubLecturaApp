# BibliotecaClubLecturaApp
Aplicación móvil para la gestión de la biblioteca del club de lectura.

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
