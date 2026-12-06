-- =====================================================================
-- TravesIA · Catálogo de consultas SQL para el backend (MVP)
-- Base de datos: PostgreSQL en Neon
--
-- Uso desde Express con la librería pg:
--   const { rows } = await pool.query(CONSULTA, [valor1, valor2, ...]);
--   $1, $2, $3... se sustituyen por los valores del array, en orden.
--   NUNCA se pegan valores dentro del texto SQL (evita inyección SQL).
--
-- Si una consulta con "AND usuario_id = ..." devuelve 0 filas,
-- el recurso no existe o no es de ese usuario: responder 404.
-- =====================================================================


-- =====================================================================
-- USUARIOS
-- =====================================================================

-- U1. Login con Google: crea el usuario si es nuevo o actualiza
--     su nombre y foto si ya existe (upsert).
-- $1 email · $2 nombre · $3 avatar_url · $4 id de Google ("sub" del token)
-- Devuelve el usuario; su id se usa en todas las demás consultas.
INSERT INTO usuarios (email, nombre, avatar_url, proveedor, proveedor_id)
VALUES ($1, $2, $3, 'google', $4)
ON CONFLICT (proveedor, proveedor_id)
DO UPDATE SET nombre = EXCLUDED.nombre, avatar_url = EXCLUDED.avatar_url
RETURNING id, email, nombre, avatar_url;

-- U2. Datos del usuario con sesión iniciada.
-- $1 id del usuario
SELECT id, email, nombre, avatar_url
FROM usuarios
WHERE id = $1;


-- U3. Borrar la cuenta del usuario (derecho de supresión de datos).
--     Sus chats, mensajes, itinerarios y reseñas se borran solos (ON DELETE CASCADE).
-- $1 id del usuario con sesión iniciada
DELETE FROM usuarios
WHERE id = $1
RETURNING id, email;


-- =====================================================================
-- CHATS (barra lateral)
-- =====================================================================

-- C1. Chats de un usuario, el más reciente arriba.
-- $1 id del usuario
SELECT id, titulo, destino, actualizado_en
FROM chats
WHERE usuario_id = $1
ORDER BY actualizado_en DESC;

-- C2. Crear un chat nuevo.
-- $1 id del usuario · $2 título · $3 destino · $4 fecha de inicio (YYYY-MM-DD)
-- $5 nº de días (1-14) · $6 presupuesto (bajo|medio|alto) · $7 ritmo (tranquilo|normal|intenso)
-- Los valores $3 a $7 pueden ser null si todavía no se conocen.
INSERT INTO chats (usuario_id, titulo, destino, fecha_inicio, num_dias, presupuesto, ritmo)
VALUES ($1, $2, $3, $4, $5, $6, $7)
RETURNING id, titulo, creado_en;

-- C3. Cambiar el título de un chat (solo si es del usuario).
-- $1 id del chat · $2 id del usuario · $3 nuevo título
UPDATE chats
SET titulo = $3, actualizado_en = now()
WHERE id = $1 AND usuario_id = $2
RETURNING id, titulo;

-- C5. Editar los datos del viaje (solo si el chat es del usuario).
--     Si un valor llega como null, se conserva el que ya había (COALESCE),
--     así se puede cambiar solo un dato sin reenviar los demás.
-- $1 id del chat · $2 id del usuario · $3 destino · $4 fecha de inicio
-- $5 nº de días · $6 presupuesto · $7 ritmo
UPDATE chats
SET destino        = COALESCE($3, destino),
    fecha_inicio   = COALESCE($4, fecha_inicio),
    num_dias       = COALESCE($5, num_dias),
    presupuesto    = COALESCE($6, presupuesto),
    ritmo          = COALESCE($7, ritmo),
    actualizado_en = now()
WHERE id = $1 AND usuario_id = $2
RETURNING id, destino, fecha_inicio, num_dias, presupuesto, ritmo;

-- C4. Borrar un chat (solo si es del usuario).
--     Sus mensajes e itinerarios se borran solos (ON DELETE CASCADE).
-- $1 id del chat · $2 id del usuario
DELETE FROM chats
WHERE id = $1 AND usuario_id = $2
RETURNING id;


-- =====================================================================
-- MENSAJES (zona central)
-- Antes de M1, el backend debe comprobar que el chat es del usuario
-- (por ejemplo, con M3 o con C1).
-- =====================================================================

-- M1. Guardar un mensaje.
-- $1 id del chat · $2 rol ('usuario' o 'ia') · $3 contenido
INSERT INTO mensajes (chat_id, rol, contenido)
VALUES ($1, $2, $3)
RETURNING id, rol, creado_en;

-- M2. Marcar el chat como actualizado, para que suba en la barra lateral.
--     Ejecutar después de M1 o de I1.
-- $1 id del chat
UPDATE chats
SET actualizado_en = now()
WHERE id = $1;

-- M3. Mensajes de un chat en orden (solo si el chat es del usuario).
-- $1 id del chat · $2 id del usuario
SELECT m.id, m.rol, m.contenido, m.creado_en
FROM mensajes m
JOIN chats c ON c.id = m.chat_id
WHERE m.chat_id = $1
  AND c.usuario_id = $2
ORDER BY m.creado_en;


-- =====================================================================
-- ITINERARIOS (zona derecha, timeline)
-- =====================================================================

-- I1. Guardar una versión nueva del itinerario generado por la IA.
--     El número de versión se calcula solo (1, 2, 3...).
-- $1 id del chat · $2 JSON del itinerario (objeto JS; pg lo convierte a jsonb)
INSERT INTO itinerarios (chat_id, version, datos)
VALUES (
  $1,
  (SELECT COALESCE(MAX(version), 0) + 1 FROM itinerarios WHERE chat_id = $1),
  $2
)
RETURNING id, version;

-- I2. Última versión del itinerario de un chat (solo si es del usuario).
--     Sirve para mostrar el viaje sin volver a llamar a la IA.
-- $1 id del chat · $2 id del usuario
SELECT i.version, i.datos, i.creado_en
FROM itinerarios i
JOIN chats c ON c.id = i.chat_id
WHERE i.chat_id = $1
  AND c.usuario_id = $2
ORDER BY i.version DESC
LIMIT 1;

-- I3. Lista de versiones del itinerario de un chat, la más reciente arriba
--     (solo si el chat es del usuario). Para un selector "ver versión anterior".
-- $1 id del chat · $2 id del usuario
SELECT i.version, i.creado_en
FROM itinerarios i
JOIN chats c ON c.id = i.chat_id
WHERE i.chat_id = $1
  AND c.usuario_id = $2
ORDER BY i.version DESC;

-- I4. Una versión concreta del itinerario (solo si el chat es del usuario).
-- $1 id del chat · $2 id del usuario · $3 número de versión
SELECT i.version, i.datos, i.creado_en
FROM itinerarios i
JOIN chats c ON c.id = i.chat_id
WHERE i.chat_id = $1
  AND c.usuario_id = $2
  AND i.version = $3;
