<?php
declare(strict_types=1);

/**
 * EJ01 · Conexión a PostgreSQL mediante PDO.
 *
 * Esta función será la única puerta de acceso a la base de datos.
 * Todas las clases Repository y Service recibirán el mismo objeto PDO.
 *
 * @return PDO Conexión preparada para ejecutar consultas SQL.
 */
function bd(): PDO
{
    // EJ01:INICIO

    // TODO EJ01.1: Leer config/database.local.php o las variables de entorno.
    // TODO EJ01.2: Construir el DSN: pgsql:host=...;port=...;dbname=...
    // TODO EJ01.3: Crear PDO con ERRMODE_EXCEPTION y FETCH_ASSOC.
    // TODO EJ01.4: Desactivar la emulación de sentencias preparadas.
    // TODO EJ01.5: Fijar la zona horaria UTC y reutilizar una conexión por petición.
    //
    // Sugerencia: una variable `static $pdo = null` conserva el objeto entre
    // llamadas a bd() durante la misma petición HTTP.
    // Consulta docs/GUIA_AULA.md para las pruebas y el resultado esperado.

    static $pdo = null;

    if ($pdo instanceof PDO) {

        return $pdo;

    }

    $ruta = dirname(__DIR__) . '/config/database.local.php';

    $config = is_file($ruta) ? require $ruta : [];

    if (!is_array($config)) {
        throw new RuntimeException("La configuración de la base de datos no es válida");
    }

    $variables = [
        'host' => 'DB_HOST',
        'port' => 'DB_PORT',
        'database' => 'DB_NAME',
        'user' => 'DB_USER',
        'password' => 'DB_PASSWORD',
    ];

    foreach ($variables as $campo => $variable) {
        $valor = getenv($variable);

        if ($valor !== false) {
            $config[$campo] = $valor;
        }
    }

    foreach (array_keys($variables) as $campo) {
        if (!isset($config[$campo]) || trim((string) $config[$campo]) === '') {
            throw new RuntimeException("Falta el dato : {$campo}");
        }
    }

    $dsn = 'pgsql:host=' . $config['host']
        . ';port=' . $config['port']
        . ';dbname=' .$config['database'];

    $conexion = new PDO( 
        $dsn,
        (string) $config['user'],
        (string) $config['password'],
        [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false,
        ]
    );

    $conexion->exec("SET TIME ZONE 'UTC'");
    $conexion->exec("SET client_encoding TO 'UTF8'");

    $pdo = $conexion;

    return $pdo;
    // EJ01:FIN
}
