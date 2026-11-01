<?php
/**  vaciar carrito mediante la sesión. */
require_once __DIR__ . '/includes/config.php';
exigirPostValido();

cabecera('Vaciar carrito');

$_SESSION['carrito'] = [];

volver('carrito.php')

?>
<div class="panel"><h1>Vaciar carrito</h1><p>Esta operación se completará en la segunda clase.</p><a href="carrito.php">Volver</a></div>
<?php pie(); ?>
