#!/usr/bin/perl
# Propuesta de rediseño de las 6 páginas de área: cabecera en dos columnas con la foto de cada página
# y disposición nueva del contenido (franja de datos, índice, banda de llamada, aparición suave).
# YA APLICADO el 09/12/2026 a las 6 páginas. NO volver a ejecutarlo: duplicaría los bloques. Se conserva como registro.
use strict; use warnings; use utf8;
binmode STDOUT, ':encoding(UTF-8)';

# página => [foto, ancho, alto, alt (solo si la página no tiene ya la foto), etiqueta]
my %P = (
  'abogado-penalista-granada'      => ['/assets/img/abogado-penalista-en-granada.webp', 300, 200, '', 'Derecho penal'],
  'abogado-divorcios-granada'      => ['/assets/img/Abogado-de-divorcio-en-Granada.webp', 300, 200, 'Balanza de la justicia junto a las siluetas de un padre, una madre y un hijo cogidos de la mano', 'Divorcios'],
  'abogado-de-familia-granada'     => ['/assets/img/Abogados-de-Familia-en-Granada-720.webp', 720, 480, '', 'Derecho de familia'],
  'abogado-herencias-granada'      => ['/assets/img/Abogados-herencias-Granada.webp', 300, 200, '', 'Herencias'],
  'abogado-civil'                  => ['/assets/img/Abogado-civil-granada.webp', 300, 200, '', 'Derecho civil'],
  'abogado-derecho-administrativo' => ['/assets/img/Abogados-derecho-administrativo-granada.webp', 300, 200, 'Expediente titulado «Procedimiento administrativo» y una estatua de la justicia ante la fachada de un ayuntamiento', 'Derecho administrativo'],
);

# página => [titular de la banda de llamada, texto del WhatsApp]
my %B = (
  'abogado-penalista-granada'      => ['¿Le han detenido, citado o denunciado?', 'Hola%2C%20quisiera%20consultar%20un%20asunto%20penal'],
  'abogado-divorcios-granada'      => ['¿Está pensando en divorciarse?', 'Hola%2C%20quisiera%20consultar%20sobre%20un%20divorcio'],
  'abogado-de-familia-granada'     => ['¿Tiene un asunto de familia que resolver?', 'Hola%2C%20quisiera%20consultar%20sobre%20un%20divorcio%20o%20un%20asunto%20de%20familia'],
  'abogado-herencias-granada'      => ['¿Tiene una herencia pendiente o bloqueada?', 'Hola%2C%20quisiera%20consultar%20sobre%20una%20herencia'],
  'abogado-civil'                  => ['¿Tiene una deuda que reclamar o un conflicto de vivienda?', 'Hola%2C%20quisiera%20consultar%20un%20asunto%20civil'],
  'abogado-derecho-administrativo' => ['¿Le ha llegado una multa o una resolución de la Administración?', 'Hola%2C%20quisiera%20consultar%20un%20asunto%20administrativo'],
);

my $css = <<'CSS';
<style>
/* ══ Rediseño de la cabecera de área (dic. 2026) ══ */
.hero-a { display: grid; grid-template-columns: minmax(0, 7fr) minmax(0, 5fr); gap: 64px; align-items: center; position: relative; z-index: 1; }
.hero-a-texto > div[style*="max-width"] { max-width: none !important; }
.hero-a-foto { position: relative; isolation: isolate; justify-self: end; width: 100%; max-width: 400px; margin: 0 18px 18px 0; }
.hero-a-foto::before { content: ''; position: absolute; inset: 18px -18px -18px 18px; border: 2px solid var(--gold, #bfa15f); border-radius: 18px; z-index: -1; }
.hero-a-foto img { display: block; width: 100%; height: auto; aspect-ratio: 3 / 2; object-fit: cover; border-radius: 18px; box-shadow: 0 26px 60px rgba(0,0,0,0.45); }
.hero-a-sello { position: absolute; left: -22px; bottom: 22px; background: #ffffff; color: #0a1628; border-radius: 12px; padding: 11px 16px; box-shadow: 0 12px 30px rgba(0,0,0,0.3); font-family: var(--font-ui, sans-serif); line-height: 1.25; text-decoration: none; }
.hero-a-sello strong { display: block; font-size: 1rem; color: #0a1628; }
.hero-a-sello span { font-size: 0.8rem; color: #4b5563; }
a.hero-a-sello:hover, a.hero-a-sello:focus-visible { outline: 2px solid var(--gold, #bfa15f); outline-offset: 2px; }
@media (max-width: 991.98px) {
  .hero-a { grid-template-columns: 1fr; gap: 40px; }
  .hero-a-foto { justify-self: center; max-width: 340px; margin-right: 0; }
  .hero-a-sello { left: -10px; }
}

/* ══ Disposición nueva del contenido (propuesta) ══ */
/* Índice «En esta página» */
.n-indice { background: #faf8f4; border-bottom: 1px solid #e5e7eb; padding: 34px 0 30px; }
.n-indice-titulo { font-family: var(--font-ui, sans-serif); font-size: 0.75rem; font-weight: 700; letter-spacing: 0.12em; text-transform: uppercase; color: #6b5a2e; margin: 0 0 14px; }
.n-indice ol { list-style: none; margin: 0; padding: 0; display: grid; grid-template-columns: repeat(3, 1fr); gap: 10px 14px; counter-reset: ind; }
.n-indice li { counter-increment: ind; }
.n-indice a { display: flex; gap: 12px; align-items: baseline; height: 100%; background: #ffffff; border: 1px solid #e5e7eb; border-radius: 12px; padding: 12px 14px; font-family: var(--font-ui, sans-serif); font-size: 0.93rem; font-weight: 600; line-height: 1.35; color: #0a1628; text-decoration: none; transition: border-color .2s, transform .2s, box-shadow .2s; }
.n-indice a::before { content: counter(ind, decimal-leading-zero); font-family: var(--font-display, serif); font-weight: 700; color: #8a6d2b; flex: none; }
.n-indice a:hover, .n-indice a:focus-visible { border-color: #bfa15f; transform: translateY(-2px); box-shadow: 0 8px 20px rgba(10,22,40,0.08); }
@media (max-width: 991.98px) { .n-indice ol { grid-template-columns: 1fr 1fr; } }
@media (max-width: 600px) { .n-indice ol { grid-template-columns: 1fr; } }
main h2[id] { scroll-margin-top: 110px; }

/* Tarjetas, cajas y tablas con más relieve */
.servicio-card, .pilar-card, .delito-card, .proceso-step, .razon-item, .caja { border-radius: 16px !important; transition: transform .25s ease, box-shadow .25s ease, opacity .6s ease; }
.servicio-card:hover, .pilar-card:hover, .delito-card:hover, .proceso-step:hover, .razon-item:hover { transform: translateY(-4px); box-shadow: 0 16px 36px rgba(10,22,40,0.12); }
.tabla-datos-wrap { border-radius: 16px; box-shadow: 0 10px 30px rgba(10,22,40,0.08); }
.faq-accordion details.faq-item { border-radius: 14px; overflow: hidden; transition: box-shadow .2s; }
.faq-accordion details.faq-item[open] { box-shadow: 0 10px 28px rgba(10,22,40,0.10); border-left: 3px solid #bfa15f; }

/* Banda de llamada antes de las preguntas frecuentes */
.n-banda { background: linear-gradient(135deg, #071229 0%, #0d2050 100%); border-top: 3px solid #bfa15f; padding: 64px 0; text-align: center; }
.n-banda h2 { color: #ffffff !important; font-size: clamp(1.45rem, 3vw, 2rem); margin: 0 0 12px; }
.n-banda p { font-family: var(--font-ui, sans-serif); color: rgba(255,255,255,0.86); max-width: 640px; margin: 0 auto 26px; }
.n-banda-botones { display: flex; flex-wrap: wrap; gap: 14px; justify-content: center; }
.n-banda-btn { display: inline-flex; align-items: center; gap: 8px; font-family: var(--font-ui, sans-serif); font-weight: 700; padding: 14px 24px; border-radius: 10px; text-decoration: none; transition: transform .2s; }
.n-banda-btn:hover { transform: translateY(-2px); text-decoration: none; }
.n-banda-btn.tel { background: #bfa15f; color: #0a1628 !important; }
.n-banda-btn.wa { background: #0B7A5E; color: #ffffff !important; }

/* Aparición suave al bajar (solo con JavaScript y si no se ha pedido reducir el movimiento) */
@media (prefers-reduced-motion: no-preference) {
  .n-anim .n-ver:not(.n-visto) { opacity: 0; transform: translateY(22px); }
  .n-anim .n-ver { transition: opacity .6s ease, transform .6s ease, box-shadow .25s ease; }
}
/* Familia: las tres tarjetas «por qué este despacho» en una fila, a todo el ancho */
@media (min-width: 1025px) {
  .p-abogado-de-familia-granada .main-layout > article.content-col { display: block; }
  .p-abogado-de-familia-granada .main-layout > article.content-col > section,
  .p-abogado-de-familia-granada .main-layout > article.content-col > h2,
  .p-abogado-de-familia-granada .main-layout > article.content-col > p { display: flow-root; }
  .p-abogado-de-familia-granada .razones-grid { clear: right; grid-template-columns: repeat(3, minmax(0, 1fr)); }
  .p-abogado-de-familia-granada .razones-grid > .razon-item.full-width { grid-column: auto; }
}
/* Administrativo: sin columna lateral, el primer bloque necesita aire arriba */
.p-abogado-derecho-administrativo .content-col.plazos-centrado { padding-top: 48px; }
</style>
CSS

my $js
 = <<'JS';
<script>
(function () {
  if (!('IntersectionObserver' in window)) return;
  document.documentElement.classList.add('n-anim');
  var o = new IntersectionObserver(function (es) {
    es.forEach(function (e) { if (e.isIntersecting) { e.target.classList.add('n-visto'); o.unobserve(e.target); } });
  }, { rootMargin: '0px 0px -8% 0px' });
  document.querySelectorAll('.n-ver').forEach(function (el) { o.observe(el); });
})();
</script>
JS

# Quita de $t el <div> que empieza en $marca, con todo lo que contiene
sub quitar_div {
  my ($t, $marca, $p) = @_;
  my $ini = index($t, $marca); return $t if $ini < 0;
  my ($pos, $prof) = ($ini, 0);
  while ($t =~ m{(<div\b|</div>)}g) {
    next if $-[0] < $ini;
    $prof += $1 eq '</div>' ? -1 : 1;
    if ($prof == 0) { $pos = $+[0]; last }
  }
  die "$p: bloque sin cerrar ($marca)\n" if $prof;
  my $resto = substr($t, $pos); $resto =~ s/^[ \t]*\n//;
  my $cab = substr($t, 0, $ini); $cab =~ s/[ \t]+$//;
  return $cab . $resto;
}

for my $p (sort keys %P) {
  my ($src, $w, $h, $alt, $etq) = @{ $P{$p} };
  open my $i, '<:encoding(UTF-8)', "$p.html" or die "$p: $!"; my $t = do { local $/; <$i> }; close $i;

  # Vista previa: que no se indexe
  $t =~ s{<meta\s+content="index, follow[^"]*"\s+name="robots"\s*/>}{<meta content="noindex, nofollow" name="robots"/>} or die "$p: robots\n";
  $t =~ s{</head>}{$css</head>} or die "$p: head\n";
  $t =~ s{<main\b}{<main class="p-$p"} or die "$p: main\n";

  # La foto que ya está en la página (tarjeta lateral) pasa a la cabecera
  (my $fich = $src) =~ s{.*/}{};
  if ($t =~ s{[ \t]*<img\s+alt="([^"]*)"[^>]*?src="/assets/img/\Q$fich\E"[^>]*>\n}{}s) { $alt = $1 }
  die "$p: sin alt\n" unless $alt;

  # La tarjeta lateral «Su abogado…» se quita entera (la foto va en la cabecera y el autor ya figura al pie)
  $t = quitar_div($t, '<div class="sidebar-abogado">', $p);
  # Administrativo: sin la caja «Estudio de viabilidad», el bloque de dos columnas queda vacío (su índice se muda arriba) y se quita
  if ($p eq 'abogado-derecho-administrativo') {
    $t =~ s{[ \t]*<nav\b[^>]*class="indice-contenidos">.*?</nav>\n?}{<!--indice-->$&}s or die "$p: índice\n";
    my ($ind) = $t =~ m{<!--indice-->(.*?</nav>\n?)}s;
    $t = quitar_div($t, '<div class="main-layout">', $p);
    $t =~ s{(<div class="content-col plazos-centrado">)}{$ind$1} or die "$p: plazos\n";   # el índice sigue disponible para el paso siguiente
  }

  my $foto = qq{<div class="hero-a-foto">\n}
    . qq{<img alt="$alt" decoding="async" fetchpriority="high" height="$h" src="$src" width="$w"/>\n}
    . qq{<a class="hero-a-sello" href="/fernando-jose-robledillo-melguizo.html"><strong>$etq</strong><span>Fernando José Robledillo · Colegiado nº 6631</span></a>\n}
    . qq{</div>\n};

  $t =~ s{(<section[^>]*class="hero-[a-z]+">\s*<div class="container-rh"[^>]*>\n?)(.*?)([ \t]*</div>\s*</section>)}{$1<div class="hero-a">\n<div class="hero-a-texto">\n$2</div>\n$foto</div>\n$3}s or die "$p: hero\n";

  # ── Disposición nueva del contenido ──
  my ($tit, $wa) = @{ $B{$p} };

  # Índice: se aprovecha el que ya tiene la página (nombres cortos y anclas) y se quita de su sitio para no duplicarlo
  my ($antes, $main, $despues) = $t =~ m{^(.*?<main[^>]*>)(.*)(</main>.*)$}s or die "$p: main\n";
  my @ind;
  $main =~ s{[ \t]*<nav\b[^>]*class="indice-contenidos">(.*?)</nav>\n?}{
    my $viejo = $1;
    push @ind, [$1, $2] while $viejo =~ m{<li><a href="#([^"]+)">(.*?)</a></li>}gs;
    ''
  }se or die "$p: índice antiguo\n";
  die "$p: índice vacío\n" unless @ind;
  my $indice = qq{<nav aria-label="En esta página" class="n-indice"><div class="container-rh">\n<p class="n-indice-titulo">En esta página</p>\n<ol>\n}
    . join('', map { qq{<li><a href="#$_->[0]">$_->[1]</a></li>\n} } @ind) . qq{</ol>\n</div></nav>\n};
  $main =~ s{(<nav aria-label="Ruta de navegación" class="breadcrumb-nav">.*?</nav>\n?)}{$1$indice}s or die "$p: migas\n";

  # Banda de llamada antes de las preguntas frecuentes
  my $banda = qq{<section aria-labelledby="n-banda-titulo" class="n-banda"><div class="container-rh">\n}
    . qq{<h2 id="n-banda-titulo">$tit</h2>\n}
    . qq{<p>La primera valoración por teléfono es gratuita: en unos minutos sabrá qué puede hacerse y cuánto costaría.</p>\n}
    . qq{<div class="n-banda-botones">\n<a class="n-banda-btn tel" href="tel:+34958194663">📞 Llamar al 958 19 46 63</a>\n}
    . qq{<a class="n-banda-btn wa" href="https://wa.me/34610184963?text=$wa" rel="noopener" target="_blank">Enviar WhatsApp</a>\n</div>\n</div></section>\n};
  $main =~ s{(<section[^>]*class="faq-section")}{$banda$1} or die "$p: faq\n";

  # Aparición suave de tarjetas y bloques
  $main =~ s{class="((?:servicio-card|pilar-card|delito-item|proceso-step|razon-item|caja|tabla-datos-wrap)\b[^"]*)"}{class="$1 n-ver"}g;
  $despues =~ s{</body>}{$js</body>} or die "$p: body\n";
  $t = $antes . $main . $despues;

  open my $o, '>:encoding(UTF-8)', "$p-nuevo.html" or die $!; print $o $t; close $o;
  print "Creada $p-nuevo.html (", scalar(@ind), " apartados en el índice)\n";
}
