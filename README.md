# Base de datos de TravesIA

Base de datos del proyecto TravesIA, una aplicación web que genera itinerarios de viaje con inteligencia artificial.

- **Motor:** PostgreSQL
- **Alojamiento:** Neon (región Europa, Frankfurt)
- **Responsable:** Rol 3 (datos, autenticación y calidad)

## Contenido

| Archivo | Qué es |
| --- | --- |
| `schema.sql` | Crea las 4 tablas del MVP: usuarios, chats, mensajes e itinerarios. |
| `schema_fase2.sql` | Crea las 5 tablas de fases posteriores: categorías, lugares, reseñas, chat_categorias y generaciones. |
| `datos_prueba.sql` | Datos de ejemplo básicos: una usuaria y un viaje a Oporto. |
| `datos_prueba_ampliados.sql` | Más datos de ejemplo: 3 usuarios y 5 viajes más (Roma, París, Granada, Berlín y Ámsterdam). |
| `consultas.sql` | Catálogo de las 15 consultas que usa el backend, probadas en Neon. |
| `diagrama.dbml` | Código del diagrama entidad-relación (se abre en dbdiagram.io). |
| `diagrama_er.png` | Imagen del diagrama entidad-relación. |

## Cómo crear la base de datos desde cero

Ejecutar los scripts en este orden en el SQL Editor de Neon:

1. `schema.sql`
2. `schema_fase2.sql`
3. `datos_prueba.sql` (opcional, solo para pruebas)
4. `datos_prueba_ampliados.sql` (opcional, solo para pruebas)

El orden importa: cada script depende de los anteriores.

## Para el backend

- Las consultas de `consultas.sql` usan parámetros `$1`, `$2`… para ejecutarlas con la librería `pg`: `pool.query(consulta, [valores])`.
- Usuario de prueba para el MVP, mientras no haya login: `11111111-1111-1111-1111-111111111111`.
- Si una consulta que filtra por `usuario_id` devuelve 0 filas, el recurso no existe o no pertenece a ese usuario.
- Formato del itinerario que se guarda en `itinerarios.datos`:

```json
{ "destino": "Roma",
  "dias": [
    { "dia": 1, "actividades": [
        { "hora": "10:00", "titulo": "Coliseo", "descripcion": "Visita guiada" } ] } ] }
```

## Conexión

La cadena de conexión **no** está en este repositorio porque contiene la contraseña de la base de datos. Se guarda en la variable `DATABASE_URL` del archivo `.env` del backend y en la configuración de Render. Está en un canal privado con contraseña de seguridad en el archivo. Si la necesitas de nuevo, pídela. 
## Próximos pasos

- [x] Catálogo de consultas SQL para el backend.
- [ ] Inicio de sesión con Google.
- [ ] Búsqueda de lugares por similitud con la extensión pgvector.
- [ ] Consultas de lugares, reseñas y registro de la IA.
- [ ] Pruebas de carga con Artillery.
