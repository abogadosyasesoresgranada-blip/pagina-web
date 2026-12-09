<?php
/**
 * Modelo de la configuración de correo del formulario de contacto (assets/php/contacto.php).
 *
 * NO poner aquí la contraseña real: este archivo está en el repositorio.
 * La copia con la contraseña va SOLO en el servidor, fuera de public_html:
 *   /home/abogados/web/abogadosyasesoresgranada.es/private/contacto-config.php
 * con permisos 600.
 *
 * «clave» es una CONTRASEÑA DE APLICACIÓN de Google (16 letras), no la contraseña de la cuenta:
 *   myaccount.google.com → Seguridad → Verificación en dos pasos (activada) → Contraseñas de aplicaciones.
 * Si se revoca o se cambia la contraseña de la cuenta, el formulario deja de enviar (responde
 * «El formulario no está disponible…» o «No se ha podido enviar…») hasta poner una nueva.
 */
return [
    'usuario' => 'CUENTA@gmail.com',          // cuenta de Gmail que envía
    'clave'   => 'xxxx xxxx xxxx xxxx',       // contraseña de aplicación
    'destino' => 'CUENTA@gmail.com',          // dónde llegan las consultas
];
