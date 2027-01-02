<?php
declare(strict_types=1);

/**
 * Formulario de contacto (portada y página de contacto) —Robledillo & Herrera Abogados.
 *
 * Envía la consulta por correo a través de la cuenta de Gmail del despacho (SMTP
 * autenticado), porque el servidor no tiene servicio de correo propio. Los datos van
 * del servidor a Gmail directamente: no pasan por ningún servicio de formularios.
 *
 * La contraseña NO está en este archivo ni en el repositorio. Se lee de
 *   <dominio>/private/contacto-config.php   (fuera de public_html)
 * Modelo: .herramientas/contacto-config.ejemplo.php
 *
 * No se guarda ni se registra el contenido de las consultas (del filtro antispam solo
 * queda una huella irreversible del mensaje, para reconocer los repetidos).
 */

const DESTINO_POR_DEFECTO = 'abogadosyasesoresgranada@gmail.com';
const DOMINIO = 'abogadosyasesoresgranada.es';
const AVISO_ALTERNATIVA = 'Llame al 958 19 46 63 o escriba por WhatsApp al 610 18 49 63.';
const MAX_ENVIOS_HORA = 5;
const SEGUNDOS_MINIMOS = 3;          // menos tiempo entre abrir la página y enviar: no es una persona
const DIAS_MENSAJE_REPETIDO = 30;    // un mensaje idéntico a otro ya recibido en este plazo no se vuelve a enviar
const PUNTOS_PUBLICIDAD = 3;         // a partir de estos puntos, el mensaje se trata como publicidad
const AVISO_FILTRO = 'No se ha podido enviar la consulta por el formulario. ';

date_default_timezone_set('Europe/Madrid');
mb_internal_encoding('UTF-8');

function responder(int $codigo, bool $ok, string $mensaje): never
{
    http_response_code($codigo);
    header('Cache-Control: no-store');
    header('X-Robots-Tag: noindex');
    if (str_contains($_SERVER['HTTP_ACCEPT'] ?? '', 'application/json')) {
        header('Content-Type: application/json; charset=utf-8');
        echo json_encode(['ok' => $ok, 'mensaje' => $mensaje], JSON_UNESCAPED_UNICODE);
    } else {
        // Sin JavaScript: página mínima con el resultado.
        header('Content-Type: text/html; charset=utf-8');
        $m = htmlspecialchars($mensaje, ENT_QUOTES, 'UTF-8');
        echo '<!DOCTYPE html><html lang="es"><head><meta charset="utf-8"/>'
           . '<meta content="width=device-width, initial-scale=1" name="viewport"/>'
           . '<meta content="noindex" name="robots"/><title>Formulario de contacto</title></head>'
           . '<body style="font-family:system-ui,sans-serif;max-width:560px;margin:60px auto;padding:0 20px;line-height:1.6;">'
           . "<p>$m</p><p><a href=\"/\">Volver a la portada</a></p></body></html>";
    }
    exit;
}

/** Texto de una línea: sin saltos ni caracteres de control (evita inyección de cabeceras). */
function linea(mixed $v, int $max): string
{
    $s = is_string($v) ? $v : '';
    $s = preg_replace('/[\x00-\x1F\x7F]+/u', ' ', $s) ?? '';
    return mb_substr(trim($s), 0, $max);
}

/** Texto de varias líneas: conserva los saltos, quita el resto de caracteres de control. */
function parrafo(mixed $v, int $max): string
{
    $s = is_string($v) ? $v : '';
    $s = str_replace(["\r\n", "\r"], "\n", $s);
    $s = preg_replace('/[\x00-\x09\x0B-\x1F\x7F]+/u', ' ', $s) ?? '';
    return mb_substr(trim($s), 0, $max);
}

function cabecera_utf8(string $texto): string
{
    return '=?UTF-8?B?' . base64_encode($texto) . '?=';
}

/** Límite de envíos por IP. Si no se puede escribir en el directorio temporal, no bloquea. */
function demasiados_envios(string $ip): bool
{
    $f = rtrim(sys_get_temp_dir(), '/') . '/rh-contacto-' . hash('sha256', $ip) . '.json';
    $ahora = time();
    $previos = [];
    if (is_file($f)) {
        $d = json_decode((string) @file_get_contents($f), true);
        if (is_array($d)) {
            $previos = array_values(array_filter($d, fn($t) => is_int($t) && $t > $ahora - 3600));
        }
    }
    if (count($previos) >= MAX_ENVIOS_HORA) {
        return true;
    }
    $previos[] = $ahora;
    @file_put_contents($f, json_encode($previos), LOCK_EX);
    return false;
}

/**
 * Puntúa un mensaje como publicidad no solicitada (venta de SEO, diseño web, marketing…).
 * Términos inequívocos: 3 puntos. Indicios (enlaces, «su web», «nuestra agencia», texto en inglés): 1 o 2.
 * Con PUNTOS_PUBLICIDAD o más, no se envía y se remite al teléfono y al WhatsApp.
 */
function puntos_publicidad(string $texto): int
{
    $t = mb_strtolower($texto);
    $puntos = 0;
    $fuertes = [
        '/\bseo\b/u', '/\bsem\b/u', '/back ?links?/u', '/link ?building/u', '/guest ?post/u',
        '/posicionamiento\s+(web|seo|org[aá]nico|en\s+(google|buscadores|internet))/u',
        '/primer[ao]s?\s+(p[aá]gina|puestos?|resultados?|posici[oó]n(es)?|lugar(es)?)\s+(de|en)\s+google/u',
        '/(first|top)\s+(page|results?|positions?)\s+(of|on|in)\s+google/u', '/rank(ing)?s?\s+(on|in|en|de)\s+google/u',
        '/tr[aá]fico\s+(web|org[aá]nico|cualificado|de\s+calidad)/u', '/(organic|web|website)\s+traffic/u',
        '/auditor[ií]a\s+(seo|web|gratuita|gratis)/u', '/palabras?\s+clave/u', '/\bkeywords?\b/u',
        '/marketing\s+(digital|online|de\s+contenidos)/u', '/digital\s+marketing/u', '/agencia\s+de\s+(marketing|publicidad|seo|dise[nñ]o)/u',
        '/google\s+ads/u', '/\badwords\b/u', '/dise[nñ]o\s+(web|de\s+p[aá]ginas)/u', '/desarrollo\s+web/u', '/web\s+(design|development)/u',
        '/(captar|captaci[oó]n\s+de|conseguir|atraer|generar)\s+(m[aá]s\s+)?(clientes|leads)/u', '/\bleads\b/u',
        '/(aumentar|incrementar|mejorar|multiplicar)\s+(sus|tus|vuestras|las)\s+(ventas|visitas|conversiones)/u',
        '/visibilidad\s+(online|en\s+(google|internet|buscadores))/u', '/rese[nñ]as\s+(positivas|de\s+5\s+estrellas)/u',
        '/[\x{0400}-\x{04FF}\x{4E00}-\x{9FFF}\x{3040}-\x{30FF}\x{0600}-\x{06FF}]/u', // cirílico, chino, japonés, árabe
    ];
    foreach ($fuertes as $r) {
        if (preg_match($r, $t)) { $puntos += 3; }
    }
    $indicios = [
        '/https?:\/\/|www\./u',
        '/\b(su|tu|vuestra|vuestro)\s+(web|p[aá]gina\s+web|sitio\s+web|sitio|p[aá]gina|negocio|empresa|despacho|bufete)\b/u',
        '/\b(your|ur)\s+(website|site|business|company|firm)\b/u',
        '/\b(nuestra|una)\s+(agencia|empresa|consultora)\b|\bnuestro\s+equipo\b|\bsomos\s+(una|un|especialistas|expertos)\b/u',
        '/sin\s+compromiso|presupuesto\s+gratuito|propuesta\s+(gratuita|personalizada|comercial)|llamada\s+de\s+\d+\s+minutos/u',
        '/\b(ofrecemos|le\s+ofrezco|te\s+ofrezco|ofrecerle|ofrecerte)\b/u',
    ];
    foreach ($indicios as $r) {
        if (preg_match($r, $t)) { $puntos += 1; }
    }
    // Texto mayoritariamente en inglés
    $en = preg_match_all('/\b(the|and|your|our|we|with|for|you|that|this|are|will|have)\b/u', $t);
    $es = preg_match_all('/\b(que|el|la|los|las|de|mi|me|por|con|un|una|no|se|lo)\b/u', $t);
    if ($en >= 6 && $en > $es) { $puntos += 2; }
    return $puntos;
}

/**
 * ¿Se ha recibido ya este mismo mensaje? Solo se guarda una huella (hash) del texto, nunca el texto.
 * Con $registrar = true anota la huella (se llama después de enviar el correo).
 */
function mensaje_repetido(string $mensaje, bool $registrar = false): bool
{
    $norma = preg_replace('/[^\p{L}]+/u', '', mb_strtolower($mensaje)) ?? '';
    if (mb_strlen($norma) < 40) {
        return false; // los mensajes muy cortos («llámeme, por favor») pueden coincidir entre personas distintas
    }
    $huella = hash('sha256', $norma);
    $f = rtrim(sys_get_temp_dir(), '/') . '/rh-contacto-mensajes.json';
    $limite = time() - DIAS_MENSAJE_REPETIDO * 86400;
    $d = is_file($f) ? json_decode((string) @file_get_contents($f), true) : [];
    $d = is_array($d) ? array_filter($d, fn($t) => is_int($t) && $t > $limite) : [];
    if (!$registrar) {
        return isset($d[$huella]);
    }
    $d[$huella] = time();
    @file_put_contents($f, json_encode($d), LOCK_EX);
    return false;
}

/** Rechaza el envío sin mandar correo. En el registro queda solo el motivo, nunca el contenido. */
function rechazar_filtro(string $motivo): never
{
    error_log("contacto.php: envío filtrado ($motivo)");
    responder(422, false, AVISO_FILTRO . AVISO_ALTERNATIVA);
}

/** Envía un correo por SMTP (TLS implícito, puerto 465). Devuelve '' si va bien o el paso que falló. */
function enviar_smtp(array $cfg, string $destino, string $asunto, string $cuerpo, string $respNombre, string $respEmail): string
{
    $servidor = $cfg['servidor'] ?? 'smtp.gmail.com';
    $usuario  = (string) ($cfg['usuario'] ?? '');
    $clave    = str_replace(' ', '', (string) ($cfg['clave'] ?? ''));

    $s = @stream_socket_client("ssl://$servidor:465", $errno, $errstr, 12);
    if (!$s) {
        return "conexion ($errno)";
    }
    stream_set_timeout($s, 12);

    $leer = function () use ($s): int {
        $codigo = 0;
        while (($l = fgets($s, 1024)) !== false) {
            $codigo = (int) substr($l, 0, 3);
            if (strlen($l) < 4 || $l[3] === ' ') {
                break;
            }
        }
        return $codigo;
    };
    $orden = function (string $texto, int $esperado) use ($s, $leer): bool {
        fwrite($s, $texto . "\r\n");
        return $leer() === $esperado;
    };

    $paso = '';
    if ($leer() !== 220) { $paso = 'saludo'; }
    elseif (!$orden('EHLO ' . DOMINIO, 250)) { $paso = 'ehlo'; }
    elseif (!$orden('AUTH LOGIN', 334)) { $paso = 'auth'; }
    elseif (!$orden(base64_encode($usuario), 334)) { $paso = 'usuario'; }
    elseif (!$orden(base64_encode($clave), 235)) { $paso = 'clave'; }
    elseif (!$orden("MAIL FROM:<$usuario>", 250)) { $paso = 'mail from'; }
    elseif (!$orden("RCPT TO:<$destino>", 250)) { $paso = 'rcpt to'; }
    elseif (!$orden('DATA', 354)) { $paso = 'data'; }
    else {
        $cab = [
            'Date: ' . date('r'),
            'From: ' . cabecera_utf8('Formulario web') . " <$usuario>",
            "To: <$destino>",
            'Subject: ' . cabecera_utf8($asunto),
            'Message-ID: <' . bin2hex(random_bytes(12)) . '@' . DOMINIO . '>',
            'MIME-Version: 1.0',
            'Content-Type: text/plain; charset=UTF-8',
            'Content-Transfer-Encoding: base64',
        ];
        if ($respEmail !== '') {
            $cab[] = 'Reply-To: ' . cabecera_utf8($respNombre) . " <$respEmail>";
        }
        // El cuerpo va en base64: no puede contener una línea con un solo punto.
        $mensaje = implode("\r\n", $cab) . "\r\n\r\n" . rtrim(chunk_split(base64_encode($cuerpo), 76, "\r\n"));
        if (!$orden($mensaje . "\r\n.", 250)) { $paso = 'envio'; }
    }
    @fwrite($s, "QUIT\r\n");
    @fclose($s);
    return $paso;
}

// ───────────────────────── Petición ─────────────────────────

if (($_SERVER['REQUEST_METHOD'] ?? '') !== 'POST') {
    header('Allow: POST');
    responder(405, false, 'Este formulario solo admite envíos desde la web.');
}

// Trampa para robots: un campo oculto que una persona no rellena. Se responde como si todo fuera bien.
if (linea($_POST['web'] ?? '', 50) !== '') {
    responder(200, true, 'Consulta recibida. El abogado la lee personalmente y le responde en 24 horas, en días laborables.');
}

$nombre   = linea($_POST['nombre'] ?? '', 100);
$telefono = linea($_POST['telefono'] ?? '', 25);
$email    = linea($_POST['email'] ?? '', 150);
$mensaje  = parrafo($_POST['mensaje'] ?? '', 3000);
$plazo    = linea($_POST['plazo'] ?? '', 150); // opcional: citación o plazo con fecha
$materias = [
    'penal' => 'Penal', 'familia' => 'Familia y divorcios', 'herencias' => 'Herencias',
    'civil' => 'Civil', 'administrativo' => 'Administrativo', 'otra' => 'Otra / no lo sé',
];
$materia = $materias[linea($_POST['materia'] ?? '', 20)] ?? 'Sin indicar';

$errores = [];
if (mb_strlen($nombre) < 2) {
    $errores[] = 'indique su nombre';
}
$digitos = strlen(preg_replace('/\D/', '', $telefono) ?? '');
if ($digitos < 9 || $digitos > 15) {
    $errores[] = 'indique un teléfono válido';
}
if ($email !== '' && !filter_var($email, FILTER_VALIDATE_EMAIL)) {
    $errores[] = 'revise el correo electrónico';
}
if (mb_strlen($mensaje) < 10) {
    $errores[] = 'describa brevemente su caso';
}
if (empty($_POST['privacidad'])) {
    $errores[] = 'acepte la política de privacidad';
}
if ($errores) {
    responder(422, false, 'Por favor, ' . implode(', ', $errores) . '.');
}

// ── Filtro antispam (sin servicios externos ni cookies) ──
// 1) El formulario de la web anota con JavaScript los segundos entre abrir la página y enviar.
//    Los robots que envían directamente al servidor no lo traen, o envían al instante.
$segundos = $_POST['t'] ?? '';
if (!is_string($segundos) || !ctype_digit($segundos) || (int) $segundos < SEGUNDOS_MINIMOS) {
    rechazar_filtro('sin tiempo de lectura');
}
// 2) Publicidad no solicitada (SEO, diseño web, marketing…).
if (puntos_publicidad("$nombre\n$plazo\n$mensaje") >= PUNTOS_PUBLICIDAD) {
    rechazar_filtro('publicidad');
}
// 3) El mismo mensaje que otro ya recibido (aunque venga de otra cuenta o de otra IP).
if (mensaje_repetido($mensaje)) {
    error_log('contacto.php: envío filtrado (mensaje repetido)');
    responder(422, false, 'Esta consulta ya se había recibido. Si quiere añadir algo, ' . lcfirst(AVISO_ALTERNATIVA));
}

if (demasiados_envios($_SERVER['REMOTE_ADDR'] ?? 'desconocida')) {
    responder(429, false, 'Ha enviado varias consultas seguidas. ' . AVISO_ALTERNATIVA);
}

$rutaCfg = dirname($_SERVER['DOCUMENT_ROOT'] ?? __DIR__) . '/private/contacto-config.php';
$cfg = is_file($rutaCfg) ? require $rutaCfg : null;
if (!is_array($cfg) || empty($cfg['usuario']) || empty($cfg['clave'])) {
    error_log('contacto.php: falta la configuración de correo (private/contacto-config.php)');
    responder(503, false, 'El formulario no está disponible en este momento. ' . AVISO_ALTERNATIVA);
}
$destino = filter_var($cfg['destino'] ?? '', FILTER_VALIDATE_EMAIL) ?: DESTINO_POR_DEFECTO;

$origen = ($_POST['origen'] ?? '') === 'contacto' ? 'la página de contacto' : 'la portada';

$cuerpo = "Consulta recibida desde el formulario de $origen\n"
        . "====================================================\n\n"
        . "Nombre:   $nombre\n"
        . "Teléfono: $telefono\n"
        . 'Correo:   ' . ($email !== '' ? $email : '(no indicado)') . "\n"
        . "Materia:  $materia\n"
        . 'Plazo:    ' . ($plazo !== '' ? $plazo : '(no indicado)') . "\n\n"
        . "Mensaje:\n$mensaje\n\n"
        . "----------------------------------------------------\n"
        . 'Enviado el ' . date('d/m/Y \a \l\a\s H:i') . ' desde ' . DOMINIO . ".\n"
        . ($email !== '' ? "Puede contestar a este correo: la respuesta le llegará a la persona que escribió.\n" : '');

$fallo = enviar_smtp($cfg, $destino, 'Consulta web · ' . ($plazo !== '' ? 'CON PLAZO · ' : '') . "$materia · $nombre", $cuerpo, $nombre, $email);
if ($fallo !== '') {
    error_log("contacto.php: no se pudo enviar el correo (paso: $fallo)");
    responder(502, false, 'No se ha podido enviar la consulta. ' . AVISO_ALTERNATIVA);
}

mensaje_repetido($mensaje, true); // anota la huella del mensaje enviado

responder(200, true, 'Consulta recibida. El abogado la lee personalmente y le responde en 24 horas, en días laborables.');
