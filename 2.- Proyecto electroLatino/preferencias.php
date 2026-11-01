
<?php

require_once __DIR__ . '/includes/config.php';

if (($_SERVER['REQUEST_METHOD'] ?? '') === 'POST') {

    exigirPostValido();

    $accion = $_POST['accion'] ?? 'guardar';

    $opciones = [
        'expires' => time() + 30 * 24 * 60 * 60,
        'path' => '/',
        'secure' => $https,
        'httponly' => true,
        'samesite' => 'Lax',
    ];

    if ($accion === 'borrar') {
        $opciones['expires'] = time() - 3600;
        setcookie('tema', '', $opciones);
        setcookie('visitante', '', $opciones);
    } else {
        $tema = $_POST['tema'] ?? 'claro';
        $tema = is_string($tema) && in_array($tema, ['claro', 'oscuro'], true) ? $tema : 'claro';

        $nombre = $_POST['visitante'] ?? '';
        $nombre = is_string($nombre) ? trim($nombre) : '';
        $nombre = preg_replace('/[\x00-\x1F\x7F]/u', '', $nombre ) ?? '';
        $nombre = substr($nombre, 0, 40);

        setcookie('tema', $tema, $opciones);

        if ($nombre !== '') {
            setcookie('visitante', $nombre, $opciones);
        } else {
            $opciones['expires'] = time() - 3600;
            setcookie('visitante', '', $opciones);
        }
    }

    volver('preferencias.php');
}

$visitante = $_COOKIE['visitante'] ?? '';

$visitante = is_string($visitante)
    ? substr($visitante, 0, 40)
    : '';

cabecera('Preferencias');

?>

<section class="intro">

    <p class="etiqueta">
        COOKIES EN EL CLIENTE
    </p>

    <h1>
        Preferencias del visitante
    </h1>

    <p>
        Estas cookies se crean únicamente cuando
        pulsas «Guardar preferencias» y duran
        hasta 30 días, salvo que las borres antes.
    </p>

</section>

<div class="panel estrecho">

    <form method="post">

        <?= campoCsrf() ?>

        <input
            type="hidden"
            name="accion"
            value="guardar"
        >

        <label for="visitante">
            Nombre (opcional)
        </label>


            <?= e($visitante) ?>

        <input
            id="visitante"
            name="visitante"
            maxlength="40"
            value="<?= e($visitante) ?>"
            placeholder="Ej.: Ana"
        >

        <label for="tema">
            Tema visual
        </label>

        <select
            id="tema"
            name="tema"
        >

            <option
                value="claro"
                <?= temaActual() === 'claro'
                    ? 'selected'
                    : '' ?>
            >
                Claro
            </option>

            <option
                value="oscuro"
                <?= temaActual() === 'oscuro'
                    ? 'selected'
                    : '' ?>
            >
                Oscuro
            </option>

        </select>

        <button type="submit">
            Guardar preferencias
        </button>

    </form>

    <form
        method="post"
        class="separado"
    >

        <?= campoCsrf() ?>

        <input
            type="hidden"
            name="accion"
            value="borrar"
        >

        <button
            type="submit"
            class="secundario"
        >
            Borrar cookies de preferencias
        </button>

    </form>

    <p class="nota">
        La cookie de sesión, necesaria para el carrito,
        es independiente de estas preferencias.

        Para la práctica, inspecciona ambas en
        DevTools → Application/Storage → Cookies.
    </p>

</div>


<?php

pie();
