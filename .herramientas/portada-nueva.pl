#!/usr/bin/perl
# Genera index-nuevo.html: propuesta de rediseño de la portada, a partir de index.html.
# YA APLICADO el 09/12/2026: index.html ya contiene el rediseño. NO volver a ejecutarlo sobre la portada actual
# (duplicaría los bloques). Se conserva como registro de lo que se cambió.
use strict; use warnings; use utf8;
open my $i, '<:encoding(UTF-8)', 'index.html' or die $!; local $/; my $t = <$i>; close $i;
sub rep { my ($re, $new, $que) = @_; $t =~ s/$re/$new/ or die "No encontrado: $que\n" }

# ── Vista previa: que no se indexe ──
rep(qr{<meta content="index, follow[^"]*" name="robots"/>}, '<meta content="noindex, nofollow" name="robots"/>', 'robots');

# ── Estilos del rediseño ──
my $css = <<'CSS';
<style>
/* ══ Rediseño de la portada (dic. 2026) ══ */
/* Cabecera en dos columnas: texto y foto */
.hero-home { padding: 84px 0 80px; }
.hero-n { display: grid; grid-template-columns: minmax(0, 7fr) minmax(0, 5fr); gap: 64px; align-items: center; }
.hero-n .hero-objecion { max-width: 620px; }
.hero-n-datos { list-style: none; display: flex; flex-wrap: wrap; gap: 10px 12px; margin: 30px 0 0; padding: 0; }
.hero-n-datos li { font-family: var(--font-ui); font-size: 0.875rem !important; font-weight: 600; color: rgba(255,255,255,0.92); background: rgba(255,255,255,0.07); border: 1px solid rgba(255,255,255,0.16); border-radius: 999px; padding: 7px 14px; }
.hero-n-datos a { color: var(--gold-light); text-decoration: none; }
.hero-n-datos a:hover, .hero-n-datos a:focus-visible { text-decoration: underline; }
.hero-n-foto { position: relative; isolation: isolate; justify-self: end; width: 100%; max-width: 400px; margin-right: 18px; }
.hero-n-foto::before { content: ''; position: absolute; inset: 18px -18px -18px 18px; border: 2px solid var(--gold); border-radius: 18px; z-index: -1; }
.hero-n-foto img { display: block; width: 100%; height: auto; border-radius: 18px; box-shadow: 0 26px 60px rgba(0,0,0,0.45); }
.hero-n-sello { position: absolute; left: -22px; bottom: 26px; background: var(--white); color: var(--navy); border-radius: 12px; padding: 12px 16px; box-shadow: 0 12px 30px rgba(0,0,0,0.3); font-family: var(--font-ui); line-height: 1.25; text-decoration: none; }
.hero-n-sello strong { display: block; font-size: 1.15rem; color: var(--navy); }
.hero-n-sello span { font-size: 0.8rem; color: #4b5563; }
a.hero-n-sello:hover, a.hero-n-sello:focus-visible { outline: 2px solid var(--gold); outline-offset: 2px; }
@media (max-width: 991.98px) {
  .hero-home { padding: 60px 0 64px; }
  .hero-n { grid-template-columns: 1fr; gap: 44px; }
  .hero-n-foto { justify-self: center; max-width: 300px; margin-right: 0; }
  .hero-n-sello { left: -10px; }
}

/* Presentación: una sola columna, más legible */
.intro-n { max-width: 860px; margin: 0 auto; }

/* Banda «Qué ocurre cuando contacta» */
.pasos-n-section { background: linear-gradient(135deg, #071229 0%, #0d2050 100%); padding: 80px 0; border-top: 3px solid var(--gold); }
.pasos-n-section h2 { color: var(--white); text-align: center; font-size: clamp(1.5rem, 3vw, 2.1rem); margin: 0 0 10px; }
.pasos-n-sub { color: rgba(255,255,255,0.8); text-align: center; font-family: var(--font-ui); max-width: 640px; margin: 0 auto 44px; }
.pasos-n-grid { list-style: none; display: grid; grid-template-columns: repeat(3, 1fr); gap: 24px; margin: 0; padding: 0; counter-reset: paso; }
.pasos-n-grid li { counter-increment: paso; background: rgba(255,255,255,0.05); border: 1px solid rgba(255,255,255,0.14); border-radius: 16px; padding: 30px 26px 26px; color: rgba(255,255,255,0.86); font-family: var(--font-ui); line-height: 1.6; }
.pasos-n-grid li::before { content: counter(paso); display: flex; align-items: center; justify-content: center; width: 46px; height: 46px; border-radius: 50%; background: var(--gold); color: var(--navy); font-family: var(--font-display); font-weight: 700; font-size: 1.3rem; margin-bottom: 18px; }
.pasos-n-grid h3 { color: var(--white); font-size: 1.2rem; margin: 0 0 10px; }
.pasos-n-grid p { margin: 0; color: rgba(255,255,255,0.86); }
@media (max-width: 860px) { .pasos-n-section { padding: 60px 0; } .pasos-n-grid { grid-template-columns: 1fr; } }

/* Franja final de llamada */
.cta-n-band { background: var(--cream); border-top: 1px solid var(--gray-200); padding: 68px 0; text-align: center; }
.cta-n-band h2 { font-size: clamp(1.5rem, 3vw, 2.1rem); margin: 0 0 12px; }
.cta-n-band p { font-family: var(--font-ui); color: var(--text-muted); max-width: 620px; margin: 0 auto 28px; }
.cta-n-band .hero-cta-group { justify-content: center; }
.cta-n-form { font-family: var(--font-ui); font-weight: 700; color: var(--navy); text-decoration: underline; text-underline-offset: 3px; padding: 14px 8px; }

/* Tarjetas de áreas: un poco más de relieve al pasar el ratón */
.dark-card { border-radius: 16px; }
.servicios-section { padding-top: 8px; padding-bottom: 80px; }
</style>
CSS
rep(qr{</head>}, "$css</head>", '</head>');

# ── Cabecera: dos columnas con foto ──
rep(qr{(<section aria-label="Robledillo &amp; Herrera Abogados" class="hero-home">\n<div class="container-rh"[^>]*>\n)}, sub { '' }, 'hero inicio') if 0;
$t =~ s{(<section aria-label="Robledillo &amp; Herrera Abogados" class="hero-home">\n<div class="container-rh"[^>]*>\n)(.*?)(</div>\n</section>)}{
  my ($a, $dentro, $c) = ($1, $2, $3);
  $a . qq{<div class="hero-n">\n<div class="hero-n-texto">\n} . $dentro
  . qq{<ul class="hero-n-datos">\n}
  . qq{<li>⭐ <a href="https://maps.app.goo.gl/aGWepRQaFHhLS4JQ8" rel="noopener" target="_blank">4,9 en Google</a></li>\n}
  . qq{<li>Más de 15 años en los juzgados de Granada</li>\n}
  . qq{<li>Colegiado nº 6631 del ICAGR</li>\n}
  . qq{<li>Urgencias penales 24 h</li>\n}
  . qq{</ul>\n</div>\n}
  . qq{<div class="hero-n-foto">\n}
  . qq{<img alt="Fernando José Robledillo Melguizo, abogado en Granada, en su despacho de Robledillo &amp; Herrera Abogados en el Zaidín" decoding="async" fetchpriority="high" height="798" src="/assets/img/fernando-jose-robledillo-melguizo-abogado-granada.jpg" width="600"/>\n}
  . qq{<a class="hero-n-sello" href="/fernando-jose-robledillo-melguizo.html"><strong>Fernando José Robledillo</strong><span>Su abogado, de principio a fin</span></a>\n}
  . qq{</div>\n</div>\n} . $c
}se or die "No encontrado: hero\n";

# ── Presentación: sin la foto (ya está en la cabecera) ──
rep(qr{<div class="col-lg-7">\n<div class="intro-copy">}, qq{<div class="col-12">\n<div class="intro-copy intro-n">}, 'intro col');
rep(qr{<div class="col-lg-5 intro-foto text-center">\n<img[^>]*>\n</div>\n}, '', 'intro foto');

# ── Banda de tres pasos, antes del bloque del abogado ──
my $pasos = <<'HTML';
<section aria-labelledby="pasos-title" class="pasos-n-section">
<div class="container-rh">
<h2 id="pasos-title">Qué ocurre cuando contacta con el despacho</h2>
<p class="pasos-n-sub">Tres pasos, sin compromiso hasta que usted decida encargar el asunto.</p>
<ol class="pasos-n-grid">
<li><h3>Cuenta su caso, gratis</h3><p>Por teléfono, por WhatsApp o con el <a href="#formulario-contacto" style="color:var(--gold-light);">formulario</a>. En esa primera valoración sabrá si su caso tiene solución y cómo se plantearía.</p></li>
<li><h3>Recibe un precio cerrado</h3><p>Antes de empezar, el presupuesto por escrito. Sabe desde el primer día cuánto le va a costar, sin letra pequeña.</p></li>
<li><h3>Su abogado lo lleva hasta el final</h3><p>Fernando José Robledillo estudia el asunto, redacta los escritos y acude al juicio. Usted habla siempre con la misma persona.</p></li>
</ol>
</div>
</section>
HTML
rep(qr{(<section aria-labelledby="fernando-title" class="fernando-section">)}, sub { '' }, 'x') if 0;
$t =~ s{((?:<!--[^\n]*\n[^\n]*\n[^\n]*-->\n)?<section aria-labelledby="fernando-title" class="fernando-section">)}{$pasos$1} or die "No encontrado: fernando\n";

# ── Franja final, antes de cerrar <main> ──
my $wa = 'https://wa.me/34610184963?text=Hola%2C%20quisiera%20hacer%20una%20consulta';
my $band = <<"HTML";
<section aria-labelledby="cta-final-title" class="cta-n-band">
<div class="container-rh">
<h2 id="cta-final-title">¿Tiene un problema legal? Empiece por saber si tiene solución</h2>
<p>La primera valoración por teléfono es gratuita. En unos minutos sabrá qué puede hacerse y cuánto costaría.</p>
<div class="hero-cta-group">
<a class="btn-hero-primary" href="tel:+34958194663">📞 Llamar al 958 19 46 63</a>
<a class="btn-hero-urgencia" href="$wa" rel="noopener" target="_blank">Enviar WhatsApp</a>
<a class="cta-n-form" href="#formulario-contacto">o escribir por el formulario</a>
</div>
</div>
</section>
HTML
rep(qr{</main>}, "$band</main>", '</main>');

open my $o, '>:encoding(UTF-8)', 'index-nuevo.html' or die $!; print $o $t; close $o;
print "Creada index-nuevo.html\n";
