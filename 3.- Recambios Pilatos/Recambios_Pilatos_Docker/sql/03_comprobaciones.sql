-- 1. Comprobar a qué base y con qué usuario estamos conectados.
SELECT current_database() AS base_actual,
       current_user AS usuario_actual;

-- 2. Comprobar el número de registros iniciales (5, 7 y 3).
SELECT COUNT(*) AS total_categorias FROM categorias;
SELECT COUNT(*) AS total_productos FROM productos;
SELECT COUNT(*) AS total_clientes FROM clientes;

-- 3. Mostrar las cinco tablas del esquema public.
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_type = 'BASE TABLE'
ORDER BY table_name;

-- 4. Mostrar el catálogo con el nombre de su categoría (JOIN).
SELECT p.referencia,
       p.nombre,
       c.nombre AS categoria,
       p.precio,
       p.stock
FROM productos AS p
INNER JOIN categorias AS c ON c.id = p.categoria_id
ORDER BY p.nombre;

-- 5. Comprobar que existe el usuario específico de la aplicación.
SELECT rolname, rolcanlogin
FROM pg_roles
WHERE rolname = 'pilatos_app';

-- 6. En una base nueva todavía no habrá pedidos.
SELECT COUNT(*) AS total_pedidos FROM pedidos;
