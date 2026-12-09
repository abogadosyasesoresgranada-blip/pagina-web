#!/usr/bin/perl
# Rediseño de la cabecera de contacto.html (dic. 2026): dos columnas con la foto de la fachada.
# Se ejecuta UNA sola vez sobre contacto.html; si ya está aplicado, no hace nada.
use strict; use warnings; use utf8;
open my $i, '<:encoding(UTF-8)', 'contacto.html' or die $!; local $/; my $t = <$i>; close $i;
if ($t =~ /hero-c-foto/) { print "Ya aplicado\n"; exit }

my $css = <<'CSS';
<style>
/* ══ Rediseño de la cabecera de contacto (dic. 2026) ══ */
.hero-contacto { padding: 72px 0 76px; }
.hero-c { display: grid; grid-template-columns: minmax(0, 7fr) minmax(0, 5fr); gap: 64px; align-items: center; position: relative; z-index: 1; }
.hero-c-lead { font-family: var(--font-ui); font-size: 1.1rem; line-height: 1.65; color: rgba(255,255,255,0.88); max-width: 600px; margin: 0 0 28px; }
.hero-c-lead strong { color: var(--gold-light); }
.hero-c-botones { display: flex; flex-wrap: wrap; gap: 14px; align-items: center; }
.hero-c-btn { display: inline-flex; align-items: center; gap: 8px; font-family: var(--font-ui); font-weight: 700; font-size: 1rem; padding: 14px 24px; border-radius: 10px; text-decoration: none; transition: transform .2s, background .2s; }
.hero-c-btn:hover { transform: translateY(-2px); text-decoration: none; }
.hero-c-btn.tel { background: var(--gold); color: var(--navy) !important; }
.hero-c-btn.tel:hover { background: var(--gold-light); }
.hero-c-btn.wa { background: #0B7A5E; color: #ffffff !important; }
.hero-c-btn.wa:hover { background: #08634C; }
.hero-c-form { font-family: var(--font-ui); font-weight: 700; color: #ffffff; text-decoration: underline; text-underline-offset: 3px; padding: 14px 6px; }
.hero-c-form:hover { color: var(--gold-light); }
.hero-c-datos { list-style: none; display: flex; flex-wrap: wrap; gap: 10px 12px; margin: 30px 0 0; padding: 0; }
.hero-c-datos li { font-family: var(--font-ui); font-size: 0.875rem; font-weight: 600; color: rgba(255,255,255,0.92); background: rgba(255,255,255,0.07); border: 1px solid rgba(255,255,255,0.16); border-radius: 999px; padding: 7px 14px; }
.hero-c-foto { position: relative; isolation: isolate; justify-self: end; width: 100%; max-width: 420px; margin: 0 18px 18px 0; }
.hero-c-foto::before { content: ''; position: absolute; inset: 18px -18px -18px 18px; border: 2px solid var(--gold); border-radius: 18px; z-index: -1; }
.hero-c-foto img { display: block; width: 100%; height: auto; border-radius: 18px; box-shadow: 0 26px 60px rgba(0,0,0,0.45); }
.hero-c-sello { position: absolute; left: -22px; bottom: 26px; background: var(--white); color: var(--navy); border-radius: 12px; padding: 12px 16px; box-shadow: 0 12px 30px rgba(0,0,0,0.3); font-family: var(--font-ui); line-height: 1.25; text-decoration: none; }
.hero-c-sello strong { display: block; font-size: 1.05rem; color: var(--navy); }
.hero-c-sello span { font-size: 0.8rem; color: #4b5563; }
a.hero-c-sello:hover, a.hero-c-sello:focus-visible { outline: 2px solid var(--gold); outline-offset: 2px; }
@media (max-width: 991.98px) {
  .hero-contacto { padding: 52px 0 60px; }
  .hero-c { grid-template-columns: 1fr; gap: 40px; }
  .hero-c-foto { justify-self: center; max-width: 320px; margin-right: 0; }
  .hero-c-sello { left: -10px; }
}
</style>
CSS
$t =~ s{</head>}{$css</head>} or die "head\n";

my $wa = 'https://wa.me/34610184963?text=Hola%2C%20quisiera%20hacer%20una%20consulta';
my $hero = <<"HTML";
<div class="container-rh">
<div class="hero-c">
<div class="hero-c-texto">
<h1 class="hero-h1">Contacto y cita previa</h1>
<p class="hero-c-lead">Llame, escriba por WhatsApp o use el formulario. <strong>La primera valoración por teléfono es gratuita</strong> y las visitas al despacho, en el Zaidín (Granada), se atienden con cita previa.</p>
<div class="hero-c-botones">
<a class="hero-c-btn tel" href="tel:+34958194663">📞 958 19 46 63</a>
<a class="hero-c-btn wa" href="$wa" rel="noopener" target="_blank">Enviar WhatsApp</a>
<a class="hero-c-form" href="#formulario-contacto">o escribir por el formulario</a>
</div>
<ul class="hero-c-datos">
<li>Atención telefónica 24 h</li>
<li>Visitas con cita previa</li>
<li>Junto al Palacio de Deportes</li>
</ul>
</div>
<div class="hero-c-foto">
<img alt="Fachada del despacho Robledillo &amp; Herrera Abogados en la calle Torre de Machuca, 4, en el Zaidín (Granada)" decoding="async" fetchpriority="high" height="840" src="/assets/img/despacho-robledillo-herrera-abogados-granada-fachada.jpg" width="840"/>
<a class="hero-c-sello" href="https://maps.app.goo.gl/aGWepRQaFHhLS4JQ8" rel="noopener" target="_blank"><strong>C. Torre de Machuca, 4</strong><span>Zaidín · 18007 Granada · Cómo llegar</span></a>
</div>
</div>
</div>
HTML
$t =~ s{(<section aria-label="Contacto con Robledillo &amp; Herrera Abogados" class="hero-contacto">\n)<div class="container-rh">\n<h1 class="hero-h1">Contacto y cita previa</h1>\n</div>\n}{$1$hero} or die "hero\n";

open my $o, '>:encoding(UTF-8)', 'contacto.html' or die $!; print $o $t; close $o;
print "Cabecera de contacto rediseñada\n";
