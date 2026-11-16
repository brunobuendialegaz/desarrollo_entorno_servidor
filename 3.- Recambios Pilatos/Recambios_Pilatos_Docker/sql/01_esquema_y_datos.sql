-- ============================================================================
-- RECAMBIOS PILATOS - ESTRUCTURA Y DATOS DE EJEMPLO
-- ============================================================================
-- Este SQL se ejecuta AUTOMÁTICAMENTE en el primer arranque de PostgreSQL.
-- Docker crea la base recambios_pilatos usando POSTGRES_DB de compose.yaml.
-- Por eso NO incluimos CREATE DATABASE.
--
-- La instalación de clase tiene su propio contenedor y volumen: este script
-- NO modifica la base de datos de la instalación original.
-- ============================================================================

-- BEGIN abre una transacción: los cambios se confirman juntos en COMMIT.
BEGIN;

-- 1. CATEGORÍAS: familias de recambios (Frenos, Filtros, etc.).
CREATE TABLE categorias (
    -- IDENTITY: PostgreSQL genera automáticamente un identificador.
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    -- UNIQUE impide crear dos categorías con el mismo nombre.
    nombre VARCHAR(100) NOT NULL UNIQUE,
    descripcion TEXT
);

-- 2. PRODUCTOS: catálogo de piezas y existencias.
CREATE TABLE productos (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    -- Referencia comercial irrepetible.
    referencia VARCHAR(30) NOT NULL UNIQUE,
    nombre VARCHAR(150) NOT NULL,
    descripcion TEXT,
    -- NUMERIC evita los problemas de precisión de FLOAT en precios.
    precio NUMERIC(10,2) NOT NULL CHECK (precio >= 0),
    -- Nunca permitimos existencias negativas.
    stock INTEGER NOT NULL DEFAULT 0 CHECK (stock >= 0),
    -- Cada producto pertenece a una categoría existente.
    categoria_id BIGINT NOT NULL,
    -- Baja lógica: desactivar sin borrar físicamente.
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_producto_categoria FOREIGN KEY (categoria_id)
        REFERENCES categorias(id) ON DELETE RESTRICT
);

-- 3. CLIENTES: personas que pueden realizar pedidos.
CREATE TABLE clientes (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    apellidos VARCHAR(150) NOT NULL,
    -- No se admite el mismo correo en dos registros.
    email VARCHAR(150) NOT NULL UNIQUE,
    telefono VARCHAR(20),
    -- Fecha de alta automática si no se proporciona una explícita.
    fecha_alta TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 4. PEDIDOS: cabecera con cliente, fecha, estado y total.
CREATE TABLE pedidos (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cliente_id BIGINT NOT NULL,
    fecha TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    estado VARCHAR(20) NOT NULL DEFAULT 'pendiente',
    total NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (total >= 0),
    -- CHECK limita los estados a los que entiende la aplicación.
    CONSTRAINT chk_estado_pedido CHECK (
        estado IN ('pendiente', 'preparando', 'enviado', 'entregado', 'cancelado')
    ),
    CONSTRAINT fk_pedido_cliente FOREIGN KEY (cliente_id)
        REFERENCES clientes(id) ON DELETE RESTRICT
);

-- 5. LÍNEAS DE PEDIDO: productos y cantidades de cada pedido.
CREATE TABLE lineas_pedido (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    pedido_id BIGINT NOT NULL,
    producto_id BIGINT NOT NULL,
    cantidad INTEGER NOT NULL CHECK (cantidad > 0),
    -- Conserva el precio que tenía el producto al hacer el pedido.
    precio_unitario NUMERIC(10,2) NOT NULL CHECK (precio_unitario >= 0),
    -- Si se borra un pedido, se eliminan sus líneas asociadas.
    CONSTRAINT fk_linea_pedido FOREIGN KEY (pedido_id)
        REFERENCES pedidos(id) ON DELETE CASCADE,
    -- No se puede borrar un producto referenciado por una línea.
    CONSTRAINT fk_linea_producto FOREIGN KEY (producto_id)
        REFERENCES productos(id) ON DELETE RESTRICT
);

-- ---------------------------------------------------------------------------
-- DATOS DE PRUEBA: 5 categorías, 7 productos y 3 clientes.
-- ---------------------------------------------------------------------------

INSERT INTO categorias (nombre, descripcion) VALUES
('Frenos', 'Discos, pastillas y componentes de frenado'),
('Filtros', 'Filtros de aceite, aire y combustible'),
('Baterías', 'Baterías para vehículos'),
('Iluminación', 'Bombillas y componentes de iluminación'),
('Motor', 'Componentes y accesorios del motor');

-- Los categoria_id (1 a 5) se corresponden con los registros anteriores
-- en una base recién inicializada, que es el caso de este ejercicio.
INSERT INTO productos (referencia, nombre, descripcion, precio, stock, categoria_id) VALUES
('FRE001', 'Pastillas de freno delanteras', 'Juego de pastillas delanteras', 45.90, 25, 1),
('FRE002', 'Discos de freno ventilados', 'Discos de freno delanteros', 89.50, 12, 1),
('FIL001', 'Filtro de aceite', 'Filtro de aceite para turismo', 12.95, 50, 2),
('FIL002', 'Filtro de aire', 'Filtro de aire de motor', 18.75, 40, 2),
('BAT001', 'Batería 12V 70Ah', 'Batería para automóvil', 119.99, 15, 3),
('ILU001', 'Bombilla H7', 'Bombilla halógena H7', 9.50, 60, 4),
('MOT001', 'Correa de distribución', 'Kit de correa de distribución', 135.00, 8, 5);

INSERT INTO clientes (nombre, apellidos, email, telefono) VALUES
('Ana', 'García López', 'ana@example.com', '600111222'),
('Pedro', 'Fernández Ruiz', 'pedro@example.com', '600333444'),
('Lucía', 'Martínez Pérez', 'lucia@example.com', '600555666');

-- Confirmamos todas las operaciones anteriores.
COMMIT;
