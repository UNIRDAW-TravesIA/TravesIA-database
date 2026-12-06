-- =====================================================================
-- TravesIA · Datos de prueba ampliados
-- Añade 2 usuarios más y 5 chats con mensajes, itinerarios y categorías.
-- Se puede ejecutar más de una vez: lo que ya existe no se duplica.
-- Requiere haber ejecutado antes schema.sql, schema_fase2.sql y datos_prueba.sql.
-- =====================================================================

-- ---------- Usuarios ----------
INSERT INTO usuarios (id, email, nombre, avatar_url, proveedor, proveedor_id) VALUES
('33333333-3333-3333-3333-333333333333', 'marta@ejemplo.com',  'Marta Ruiz',   NULL, 'google', 'google-789'),
('44444444-4444-4444-4444-444444444444', 'javier@ejemplo.com', 'Javier López', NULL, 'google', 'google-101')
ON CONFLICT DO NOTHING;

-- ---------- Chats ----------
-- Usuaria de prueba (1111…): Roma · Marta: París y Granada · Javier: Berlín y Ámsterdam
INSERT INTO chats (id, usuario_id, titulo, destino, fecha_inicio, num_dias, presupuesto, ritmo, creado_en, actualizado_en) VALUES
('c1000000-0000-0000-0000-000000000001', '11111111-1111-1111-1111-111111111111', 'Roma con niños',          'Roma',      '2027-05-10', 4, 'medio', 'tranquilo', now() - interval '6 days', now() - interval '2 hours'),
('c1000000-0000-0000-0000-000000000002', '33333333-3333-3333-3333-333333333333', 'París en otoño',          'París',     '2027-10-15', 3, 'alto',  'normal',    now() - interval '5 days', now() - interval '1 day'),
('c1000000-0000-0000-0000-000000000003', '33333333-3333-3333-3333-333333333333', 'Granada low cost',        'Granada',   '2027-03-06', 2, 'bajo',  'intenso',   now() - interval '3 days', now() - interval '3 days'),
('c1000000-0000-0000-0000-000000000004', '44444444-4444-4444-4444-444444444444', 'Berlín con amigos',       'Berlín',    '2027-06-20', 4, 'medio', 'intenso',   now() - interval '4 days', now() - interval '4 days'),
('c1000000-0000-0000-0000-000000000005', '44444444-4444-4444-4444-444444444444', 'Nuevo viaje',             'Ámsterdam', NULL,         2, NULL,    NULL,        now() - interval '10 minutes', now() - interval '10 minutes')
ON CONFLICT DO NOTHING;

-- ---------- Mensajes ----------
INSERT INTO mensajes (id, chat_id, rol, contenido, creado_en) VALUES
-- Roma: conversación con una petición de cambio
('e1000000-0000-0000-0000-000000000001', 'c1000000-0000-0000-0000-000000000001', 'usuario', 'Vamos a Roma 4 días con dos niños de 6 y 9 años. Nos gusta la historia pero sin agotarnos.', now() - interval '6 days'),
('e1000000-0000-0000-0000-000000000002', 'c1000000-0000-0000-0000-000000000001', 'ia',      'He preparado un plan de 4 días con visitas cortas por la mañana y tardes más tranquilas.', now() - interval '6 days' + interval '1 minute'),
('e1000000-0000-0000-0000-000000000003', 'c1000000-0000-0000-0000-000000000001', 'usuario', '¿Puedes cambiar el tercer día? El Vaticano nos parece demasiado largo para los niños.', now() - interval '2 hours'),
('e1000000-0000-0000-0000-000000000004', 'c1000000-0000-0000-0000-000000000001', 'ia',      'Hecho: el tercer día ahora es Villa Borghese y su zoológico, con una visita corta al museo.', now() - interval '2 hours' + interval '1 minute'),
-- París
('e1000000-0000-0000-0000-000000000005', 'c1000000-0000-0000-0000-000000000002', 'usuario', 'Tres días en París en octubre. Arte, buena comida y algún mirador.', now() - interval '1 day'),
('e1000000-0000-0000-0000-000000000006', 'c1000000-0000-0000-0000-000000000002', 'ia',      'Aquí tienes un itinerario con museos por la mañana y cenas en barrios con encanto.', now() - interval '1 day' + interval '1 minute'),
-- Granada
('e1000000-0000-0000-0000-000000000007', 'c1000000-0000-0000-0000-000000000003', 'usuario', 'Fin de semana en Granada gastando lo mínimo. Queremos verlo todo.', now() - interval '3 days'),
('e1000000-0000-0000-0000-000000000008', 'c1000000-0000-0000-0000-000000000003', 'ia',      'Plan intenso de 2 días con la Alhambra, el Albaicín y tapas gratis con la bebida.', now() - interval '3 days' + interval '1 minute'),
-- Berlín
('e1000000-0000-0000-0000-000000000009', 'c1000000-0000-0000-0000-000000000004', 'usuario', 'Cuatro días en Berlín con amigos: historia, arte urbano y vida nocturna.', now() - interval '4 days'),
('e1000000-0000-0000-0000-000000000010', 'c1000000-0000-0000-0000-000000000004', 'ia',      'Te propongo historia por la mañana, arte urbano por la tarde y zonas de ambiente por la noche.', now() - interval '4 days' + interval '1 minute'),
-- Ámsterdam: chat recién creado, solo el primer mensaje y todavía sin itinerario
('e1000000-0000-0000-0000-000000000011', 'c1000000-0000-0000-0000-000000000005', 'usuario', 'Quiero ir a Ámsterdam dos días, aún no sé cuándo.', now() - interval '10 minutes')
ON CONFLICT DO NOTHING;

-- ---------- Itinerarios ----------
INSERT INTO itinerarios (chat_id, version, datos, creado_en) VALUES
-- Roma, versión 1
('c1000000-0000-0000-0000-000000000001', 1, '{
  "destino": "Roma",
  "dias": [
    {"dia": 1, "actividades": [
      {"hora": "10:00", "titulo": "Coliseo", "descripcion": "Visita guiada corta para familias"},
      {"hora": "13:30", "titulo": "Comida en Monti", "descripcion": "Pizza al taglio"},
      {"hora": "17:00", "titulo": "Foro Romano", "descripcion": "Paseo sin prisas"}]},
    {"dia": 2, "actividades": [
      {"hora": "10:00", "titulo": "Panteón", "descripcion": "Entrada rápida"},
      {"hora": "11:30", "titulo": "Fontana di Trevi", "descripcion": "Lanzar la moneda"},
      {"hora": "13:00", "titulo": "Heladería en el centro", "descripcion": "Pausa para los niños"}]},
    {"dia": 3, "actividades": [
      {"hora": "09:00", "titulo": "Museos Vaticanos", "descripcion": "Reservar con antelación"},
      {"hora": "13:00", "titulo": "Plaza de San Pedro", "descripcion": "Paseo y comida cerca"}]},
    {"dia": 4, "actividades": [
      {"hora": "10:30", "titulo": "Trastevere", "descripcion": "Callejear y comer"},
      {"hora": "17:00", "titulo": "Mirador del Gianicolo", "descripcion": "Vistas al atardecer"}]}
  ]}', now() - interval '6 days' + interval '1 minute'),
-- Roma, versión 2 (cambia el día 3)
('c1000000-0000-0000-0000-000000000001', 2, '{
  "destino": "Roma",
  "dias": [
    {"dia": 1, "actividades": [
      {"hora": "10:00", "titulo": "Coliseo", "descripcion": "Visita guiada corta para familias"},
      {"hora": "13:30", "titulo": "Comida en Monti", "descripcion": "Pizza al taglio"},
      {"hora": "17:00", "titulo": "Foro Romano", "descripcion": "Paseo sin prisas"}]},
    {"dia": 2, "actividades": [
      {"hora": "10:00", "titulo": "Panteón", "descripcion": "Entrada rápida"},
      {"hora": "11:30", "titulo": "Fontana di Trevi", "descripcion": "Lanzar la moneda"},
      {"hora": "13:00", "titulo": "Heladería en el centro", "descripcion": "Pausa para los niños"}]},
    {"dia": 3, "actividades": [
      {"hora": "10:00", "titulo": "Villa Borghese", "descripcion": "Parque y alquiler de bicicletas"},
      {"hora": "12:00", "titulo": "Bioparco", "descripcion": "Zoológico de Roma"},
      {"hora": "16:00", "titulo": "Galería Borghese", "descripcion": "Visita corta de una hora"}]},
    {"dia": 4, "actividades": [
      {"hora": "10:30", "titulo": "Trastevere", "descripcion": "Callejear y comer"},
      {"hora": "17:00", "titulo": "Mirador del Gianicolo", "descripcion": "Vistas al atardecer"}]}
  ]}', now() - interval '2 hours' + interval '1 minute'),
-- París
('c1000000-0000-0000-0000-000000000002', 1, '{
  "destino": "París",
  "dias": [
    {"dia": 1, "actividades": [
      {"hora": "09:30", "titulo": "Museo del Louvre", "descripcion": "Entrada reservada"},
      {"hora": "14:00", "titulo": "Jardín de las Tullerías", "descripcion": "Paseo"},
      {"hora": "20:30", "titulo": "Cena en Le Marais", "descripcion": "Bistró tradicional"}]},
    {"dia": 2, "actividades": [
      {"hora": "10:00", "titulo": "Museo de Orsay", "descripcion": "Impresionistas"},
      {"hora": "18:00", "titulo": "Torre Eiffel", "descripcion": "Subida al atardecer"}]},
    {"dia": 3, "actividades": [
      {"hora": "10:00", "titulo": "Montmartre", "descripcion": "Sacré-Cœur y Place du Tertre"},
      {"hora": "13:30", "titulo": "Comida en Montmartre", "descripcion": "Crêpes"}]}
  ]}', now() - interval '1 day' + interval '1 minute'),
-- Granada
('c1000000-0000-0000-0000-000000000003', 1, '{
  "destino": "Granada",
  "dias": [
    {"dia": 1, "actividades": [
      {"hora": "08:30", "titulo": "Alhambra", "descripcion": "Reservar entrada con semanas de antelación"},
      {"hora": "14:00", "titulo": "Tapeo en el centro", "descripcion": "Tapa gratis con cada bebida"},
      {"hora": "19:00", "titulo": "Mirador de San Nicolás", "descripcion": "Atardecer frente a la Alhambra"}]},
    {"dia": 2, "actividades": [
      {"hora": "10:00", "titulo": "Albaicín", "descripcion": "Paseo por el barrio"},
      {"hora": "12:30", "titulo": "Catedral y Capilla Real", "descripcion": "Visita"},
      {"hora": "17:00", "titulo": "Sacromonte", "descripcion": "Cuevas y vistas"}]}
  ]}', now() - interval '3 days' + interval '1 minute'),
-- Berlín
('c1000000-0000-0000-0000-000000000004', 1, '{
  "destino": "Berlín",
  "dias": [
    {"dia": 1, "actividades": [
      {"hora": "10:00", "titulo": "Puerta de Brandeburgo", "descripcion": "Punto de partida"},
      {"hora": "11:00", "titulo": "Reichstag", "descripcion": "Cúpula con reserva gratuita"},
      {"hora": "22:00", "titulo": "Kreuzberg", "descripcion": "Bares y música en directo"}]},
    {"dia": 2, "actividades": [
      {"hora": "10:30", "titulo": "East Side Gallery", "descripcion": "Murales del Muro"},
      {"hora": "15:00", "titulo": "Friedrichshain", "descripcion": "Arte urbano"}]},
    {"dia": 3, "actividades": [
      {"hora": "10:00", "titulo": "Isla de los Museos", "descripcion": "Museo de Pérgamo"},
      {"hora": "16:00", "titulo": "Checkpoint Charlie", "descripcion": "Historia de la Guerra Fría"}]},
    {"dia": 4, "actividades": [
      {"hora": "11:00", "titulo": "Tempelhofer Feld", "descripcion": "Antiguo aeropuerto convertido en parque"},
      {"hora": "20:00", "titulo": "Cena de despedida en Neukölln", "descripcion": "Comida internacional"}]}
  ]}', now() - interval '4 days' + interval '1 minute')
ON CONFLICT DO NOTHING;

-- ---------- Categorías elegidas en cada viaje ----------
INSERT INTO chat_categorias (chat_id, categoria_id)
SELECT 'c1000000-0000-0000-0000-000000000001'::uuid, id FROM categorias WHERE nombre IN ('Monumentos', 'Naturaleza')
UNION ALL
SELECT 'c1000000-0000-0000-0000-000000000002'::uuid, id FROM categorias WHERE nombre IN ('Museos', 'Restaurantes')
UNION ALL
SELECT 'c1000000-0000-0000-0000-000000000003'::uuid, id FROM categorias WHERE nombre IN ('Monumentos', 'Restaurantes')
UNION ALL
SELECT 'c1000000-0000-0000-0000-000000000004'::uuid, id FROM categorias WHERE nombre IN ('Monumentos', 'Ocio nocturno')
ON CONFLICT DO NOTHING;

-- ---------- Comprobación ----------
-- Debe devolver 3 usuarios con su número de chats.
SELECT u.nombre, count(c.id) AS chats
FROM usuarios u
LEFT JOIN chats c ON c.usuario_id = u.id
GROUP BY u.nombre
ORDER BY u.nombre;
