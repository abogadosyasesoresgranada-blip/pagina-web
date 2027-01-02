#!/usr/bin/perl
# ==========================================================================
# Blog de abogadosyasesoresgranada.es · generador
#
#   perl .herramientas/blog/blog.pl                 regenera todo
#   perl .herramientas/blog/blog.pl publicar [FECHA] publica el siguiente de
#                                                    la cola (FECHA = AAAA-MM-DD,
#                                                    por defecto hoy) y regenera
#   perl .herramientas/blog/blog.pl estado          muestra publicados y cola
#
# Fuentes:   .herramientas/blog/fuentes/<slug>.html (artículo completo, con
#            todos los enlaces cruzados; la fecha de la fuente se sustituye)
# Calendario: .herramientas/blog/calendario.txt  ("slug fecha" = publicado;
#            "slug" sin fecha = en cola, por orden)
# La carpeta .herramientas no se publica (el deploy excluye ficheros ocultos).
#
# Genera: blog/<slug>/index.html (dirección /blog/<slug>/, sin «.html» desde el
# 20/12/2026), blog/index.html, entradas /blog/ de sitemap.xml,
# sección «Blog jurídico» de llms.txt, bloque «Artículos del blog» en la
# página de servicio de cada artículo y enlace «Blog jurídico» en el pie de
# todas las páginas. Los enlaces a artículos aún no publicados se ocultan.
# ==========================================================================
use strict; use warnings; use utf8;
use JSON::PP; use File::Basename qw(dirname); use Cwd qw(abs_path);
use File::Glob ':bsd_glob';   # glob() sin partir rutas con espacios
binmode STDOUT, ':encoding(UTF-8)'; binmode STDERR, ':encoding(UTF-8)';

my $HERR = dirname(abs_path($0));
my $ROOT = abs_path("$HERR/../..");
my $DOM  = 'https://abogadosyasesoresgranada.es';
my @MES  = qw(enero febrero marzo abril mayo junio julio agosto septiembre octubre noviembre diciembre);
my $J    = JSON::PP->new->utf8(0)->canonical(1);

sub leer { my $f = shift; open my $i, '<:encoding(UTF-8)', $f or die "$f: $!"; local $/; my $t = <$i>; close $i; $t }
sub escribir { my ($f, $t) = @_; my $old = -e $f ? leer($f) : '';
  return 0 if $old eq $t; open my $o, '>:encoding(UTF-8)', $f or die "$f: $!"; print $o $t; close $o; 1 }
sub humana { my ($y, $m, $d) = split /-/, shift; ($d + 0) . " de $MES[$m-1] de $y" }
sub hoy { my @t = localtime; sprintf '%04d-%02d-%02d', $t[5] + 1900, $t[4] + 1, $t[3] }
sub texto { my $h = shift; $h =~ s{</(?:p|li|ul|ol)>\s*(?=<(?:p|li|ul|ol)\b)}{ }g; $h =~ s/<[^>]+>//g;
  my %e = (amp => '&', lt => '<', gt => '>', quot => '"', nbsp => ' ', '#39' => "'");
  $h =~ s/&(amp|lt|gt|quot|nbsp|#39);/$e{$1}/g; $h =~ s/\s+/ /g; $h =~ s/^ | $//g; $h }
# Texto alternativo de la foto de un artículo: su título (H1) en texto plano, escapado para un atributo.
# Bing Site Scan avisa de las imágenes con alt="" (05/12), y el alt ayuda en la búsqueda de imágenes.
# Quita de $t el <div> que empieza en $marca, con todo lo que contiene
sub quitar_div {
  my ($t, $marca) = @_;
  my $ini = index($t, $marca); return $t if $ini < 0;
  my ($pos, $prof) = ($ini, 0);
  while ($t =~ m{(<div\b|</div>)}g) {
    next if $-[0] < $ini;
    $prof += $1 eq '</div>' ? -1 : 1;
    if ($prof == 0) { $pos = $+[0]; last }
  }
  return $t if $prof;
  my $resto = substr($t, $pos); $resto =~ s/^[ \t]*\n//;
  return substr($t, 0, $ini) . $resto;
}

sub alt_foto { my $x = texto(shift // ''); $x =~ s/&/&amp;/g; $x =~ s/"/&quot;/g; $x =~ s/</&lt;/g; $x }

# ---------- calendario ----------
my $CAL = "$HERR/calendario.txt";
my (@pub, @cola, %fecha);
sub cargar_cal { @pub = @cola = (); %fecha = ();
  for (split /\n/, leer($CAL)) { s/#.*//; next unless /\S/; my ($s, $f) = split;
    die "fuente inexistente: $s\n" unless -e "$HERR/fuentes/$s.html";
    if ($f) { die "fecha mal escrita: $f\n" unless $f =~ /^\d{4}-\d\d-\d\d$/; push @pub, $s; $fecha{$s} = $f } else { push @cola, $s } } }
cargar_cal();

my $cmd = shift // 'generar';
if ($cmd eq 'estado') {
  print "Publicados:\n"; print "  $fecha{$_}  $_\n" for @pub;
  print "En cola:\n"; print "  $_\n" for @cola; exit }
if ($cmd eq 'publicar') {
  my $f = shift // hoy(); die "fecha mal escrita: $f\n" unless $f =~ /^\d{4}-\d\d-\d\d$/;
  die "No queda ningún artículo en la cola.\n" unless @cola;
  my $s = $cola[0]; my $t = leer($CAL);
  $t =~ s/^(\Q$s\E)[ \t]*$/sprintf('%-48s %s', $1, $f)/me or die "no se pudo actualizar el calendario\n";
  escribir($CAL, $t); print "Publicado: $s ($f)\n"; cargar_cal();
} elsif ($cmd ne 'generar') { die "Orden desconocida: $cmd\n" }

my %publicado = map { $_ => 1 } @pub;
for (glob "$HERR/fuentes/*.html") { my ($s) = m{([^/\\]+)\.html$}; warn "AVISO: $s está en fuentes pero no en el calendario\n" unless exists $fecha{$s} or grep { $_ eq $s } @cola }

# ---------- arreglos comunes de pie ----------
sub pie { my ($t, $blog) = @_;
  $blog and $t =~ s{(<h4>SERVICIOS</h4>\s*<ul>\s*<li><a href="/contacto/">Contacto y Cita Previa</a></li>)(\s*+)(?!<li><a href="/abogado-penalista-granada/">)}{$1$2<li><a href="/abogado-penalista-granada/">Abogado penalista</a></li>$2};
  $t =~ s{(<h4>SERVICIOS</h4>\s*<ul>(?:(?!</ul>).)*?)(\s*</ul>)}{ my ($a, $b) = ($1, $2); $a =~ m{href="/blog/"} ? "$a$b" : "$a\n<li><a href=\"/blog/\">Blog jurídico</a></li>$b" }se;
  $t }

# ---------- artículos ----------
my (%meta, @avisos);
mkdir "$ROOT/blog" unless -d "$ROOT/blog";
for my $s (@pub) {
  my $t = leer("$HERR/fuentes/$s.html");
  # Enlaces al BOE: Código Civil usa #artNN; LECrim arts. 800-803 usan #asNNN
  $t =~ s{(BOE-A-1889-4763#)a(\d+\w*)"}{$1art$2"}g;
  $t =~ s{(BOE-A-1882-6036#)a(80[0-3])"}{$1as$2"}g;
  # Fecha
  my ($orig) = $t =~ /"datePublished":"(\d{4}-\d\d-\d\d)"/ or die "$s: sin datePublished\n";
  my $nueva = $fecha{$s};
  if ($orig ne $nueva) { my ($ho, $hn) = (humana($orig), humana($nueva)); $t =~ s/\Q$orig\E/$nueva/g; $t =~ s/\Q$ho\E/$hn/g }
  $t = pie($t, 1);
  # Enlaces a artículos aún no publicados
  my $oculto = sub { my $x = shift; $x ne $s && !$publicado{$x} };
  $t =~ s{<li><a href="/blog/([^"/]+)/">[^<]*</a></li>}{ $oculto->($1) ? '' : $& }ge;
  $t =~ s{<div class="rel-card"><a href="/blog/([^"/]+)/">.*?</div>}{ $oculto->($1) ? '' : $& }ge;
  $t =~ s{<a\b[^>]*href="/blog/([^"/]+)/"[^>]*>(.*?)</a>}{ $oculto->($1) ? $2 : $& }ge;
  $t =~ s{<div class="sidebar-relacionados"><p class="rel-titulo">[^<]*</p><ul></ul></div>}{}g;
  # FAQPage = texto de las FAQ visibles
  my @faq;
  while ($t =~ m{<details class="faq-item"><summary>(.*?)<span[^>]*class="faq-chevron"[^>]*>.*?</span></summary><div class="faq-body">(.*?)</div></details>}gs) {
    push @faq, { '@type' => 'Question', name => texto($1), acceptedAnswer => { '@type' => 'Answer', text => texto($2) } } }
  $t =~ s{(<script type="application/ld\+json">)(.*?)(</script>)}{
    my ($a, $j, $c) = ($1, $2, $3); my $d = $J->decode($j);
    my @g = grep { !($_->{'@type'} eq 'FAQPage' && !@faq) } @{ $d->{'@graph'} };
    $_->{mainEntity} = \@faq for grep { $_->{'@type'} eq 'FAQPage' } @g;
    $d->{'@graph'} = \@g; $a . $J->encode($d) . $c }se;
  # Foto del artículo (la misma de la portada y de la home): va en la cabecera, a dos columnas, como en las páginas de área.
  # La tarjeta lateral del abogado, que antes llevaba la foto, se quita entera (el autor ya figura en la firma).
  $t =~ s{<figure class="post-foto">.*?</figure>\s*}{}s;
  $t = quitar_div($t, '<div class="sidebar-abogado">');
  # Un artículo sin imagen propia (ni foto ni ilustración con su slug) no lleva foto en la cabecera; en las tarjetas usa la genérica (blog.svg).
  if (grep { -e "$ROOT/assets/img/blog/$s.$_" } qw(webp jpg png svg)) { my $src = imagen($s);
    my ($hh) = $t =~ m{<h1 class="hero-h1">(.*?)</h1>}s; my $alt = alt_foto($hh);
    my ($tit) = $t =~ m{<title>(.*?)</title>}s;   # title de la foto: nombre del abogado y title de la página (29/12/2026)
    # ...salvo que la fuente traiga <meta content="…" name="blog:titulo-foto"/>: entonces ese texto (palabra clave y despacho; 02/01/2027)
    my ($tf) = $t =~ m{<meta content="([^"]*)" name="blog:titulo-foto"/>}; $tf //= "Fernando José Robledillo Melguizo · $tit";
    my $foto = qq{<div class="hero-a-foto">\n<img alt="$alt" decoding="async" fetchpriority="high" height="540" src="$src" title="$tf" width="960"/>\n}
      . qq{<a class="hero-a-sello" href="/fernando-jose-robledillo-melguizo/"><strong>Fernando José Robledillo</strong><span>Abogado colegiado nº 6631 del ICAGR</span></a>\n</div>\n};
    $t =~ s{(<section[^>]*class="hero-[a-z]+">\s*<div class="container-rh"[^>]*>\n?)(.*?)([ \t]*</div>\s*</section>)}{$1<div class="hero-a">\n<div class="hero-a-texto">\n$2</div>\n$foto</div>\n$3}s
      or push @avisos, "$s: no se ha podido poner la foto en la cabecera"; }
  # Datos para la portada, el sitemap y las páginas de servicio
  my ($h1)   = $t =~ m{<h1 class="hero-h1">(.*?)</h1>}s;
  my ($desc) = $t =~ m{<meta content="([^"]*)" name="description"/>};
  my ($sec)  = $t =~ m{<meta content="([^"]*)" property="article:section"/>};
  # Página de servicio: "carpeta/" o "carpeta/sub/" (todas las páginas son el index.html de su carpeta)
  my ($land) = $t =~ m{Más información[^<]*<a class="enlace-tema" href="/((?:[^"/#?]+/)+)"};
  push @avisos, "$s: no indica página de servicio («Más información…»)" unless $land;
  push @avisos, "$s: el título lleva raya (—)" if $h1 =~ /—/;
  # Texto opcional del enlace en la página de servicio (si no, el H1)
  my ($ancla) = $t =~ m{<meta content="([^"]*)" name="blog:ancla-servicio"/>};
  my ($mod) = $t =~ /"dateModified":"(\d{4}-\d\d-\d\d)/;
  $meta{$s} = { h1 => $h1, mod => $mod, desc => $desc, sec => $sec // 'Blog', land => $land, ancla => $ancla // $h1, n => scalar @faq };
  mkdir "$ROOT/blog/$s" unless -d "$ROOT/blog/$s";
  print "blog/$s/index.html", (escribir("$ROOT/blog/$s/index.html", $t) ? ' (actualizado)' : ''), "\n";
}
mkdir "$ROOT/blog" unless -d "$ROOT/blog";
# Retira la carpeta de los artículos que ya no están publicados. Las páginas puente blog/<slug>.html
# (dirección antigua, mientras la redirección 301 no esté en Nginx) no se tocan aquí.
for (glob "$ROOT/blog/*/index.html") { my ($x) = m{([^/\\]+)/index\.html$}; next if $publicado{$x}; unlink $_; rmdir "$ROOT/blog/$x"; print "retirado: blog/$x/\n" }

# Orden: más recientes primero; a igual fecha, el orden del calendario
my %pos; @pos{@pub} = 0 .. $#pub;
my @orden = sort { $fecha{$b} cmp $fecha{$a} || $pos{$a} <=> $pos{$b} } @pub;
my $ultima = @orden ? $fecha{$orden[0]} : hoy();
# Imagen de un artículo: foto (webp/jpg/png) con su slug en assets/img/blog/; si no, su ilustración SVG; si no, la genérica.
sub imagen { my $s = shift; my ($img) = grep { -e "$ROOT/assets/img/blog/$_" } "$s.webp", "$s.jpg", "$s.png", "$s.svg"; '/assets/img/blog/' . ($img // 'blog.svg') }
sub esc { my $x = shift; $x =~ s/&(?!amp;|lt;|gt;|quot;|#)/&amp;/g; $x }

# ---------- portada ----------
{ my $t = leer("$HERR/plantilla-portada.html");
  my $cards = join '', map { my $m = $meta{$_};
    my $tag = $m->{sec} =~ /penal/i ? 'tag-penal' : 'tag-familia';
    my $src = imagen($_); my $alt = alt_foto($m->{h1});
    qq{<article class="blog-card"><a aria-hidden="true" href="/blog/$_/" tabindex="-1"><img alt="$alt" class="blog-card-img" decoding="async" height="540" loading="lazy" src="$src" width="960"/></a><span class="tag $tag">$m->{sec}</span><h2><a href="/blog/$_/">$m->{h1}</a></h2><p>$m->{desc}</p><time datetime="$fecha{$_}">} . humana($fecha{$_}) . qq{</time></article>} } @orden;
  $t =~ s{(<div class="blog-grid">).*?(?=</div></div>\s*</main>)}{$1$cards}s or die "plantilla de portada sin blog-grid\n";
  $t =~ s{(<script type="application/ld\+json">)(.*?)(</script>)}{
    my ($a, $j, $c) = ($1, $2, $3); my $d = $J->decode($j);
    for my $n (@{ $d->{'@graph'} }) { next unless $n->{'@type'} eq 'Blog';
      $n->{blogPost} = [ map { { '@type' => 'BlogPosting', headline => texto($meta{$_}{h1}), url => "$DOM/blog/$_/", datePublished => $fecha{$_} } } @orden ] }
    $a . $J->encode($d) . $c }se;
  $t = pie($t, 1);
  print "blog/index.html", (escribir("$ROOT/blog/index.html", $t) ? ' (actualizado)' : ''), "\n" }

# ---------- sitemap ----------
{ my $f = "$ROOT/sitemap.xml"; my $t = leer($f);
  # Fecha de cada página: la más reciente entre la de publicación, el dateModified de la fuente y la que ya tenía el sitemap. Regenerar nunca la atrasa.
  my %mod; $mod{$1} = $2 while $t =~ m{<loc>\Q$DOM\E/blog/([^<]*)</loc>\s*<lastmod>(\d{4}-\d\d-\d\d)}g;
  my $lm = sub { my ($pag, @f) = @_; my @o = sort grep { defined } @f, $mod{$pag}; $o[-1] };
  $t =~ s{<url>\s*<loc>\Q$DOM\E/blog/[^<]*</loc>.*?</url>\s*}{}gs;
  my $u = sub { my ($loc, $d) = @_; "<url>\n<loc>$loc</loc>\n<lastmod>${d}T00:00:00+00:00</lastmod>\n<priority>0.60</priority>\n</url>\n" };
  my $add = $u->("$DOM/blog/", $lm->('', $ultima)) . join '', map { $u->("$DOM/blog/$_/", $lm->("$_/", $fecha{$_}, $meta{$_}{mod})) } @orden;
  $t =~ s{</urlset>}{$add</urlset>} or die "sitemap sin </urlset>\n";
  print "sitemap.xml", (escribir($f, $t) ? ' (actualizado)' : ''), "\n" }

# ---------- llms.txt ----------
{ my $f = "$ROOT/llms.txt"; my $t = leer($f);
  my $sec = "## Blog jurídico\n\nArtículos divulgativos firmados por Fernando José Robledillo Melguizo ($DOM/blog/):\n\n"
    . join('', map { "- [" . texto($meta{$_}{h1}) . "]($DOM/blog/$_/): " . texto($meta{$_}{desc}) . " Publicado el " . humana($fecha{$_}) . ".\n" } @orden) . "\n";
  $t =~ s{## Blog jurídico\n.*?(?=## )}{}s;
  $t =~ s{(?=## Páginas legales)}{$sec} or die "llms.txt sin «## Páginas legales»\n";
  print "llms.txt", (escribir($f, $t) ? ' (actualizado)' : ''), "\n" }

# ---------- páginas de la web: pie y bloque de artículos ----------
my %por_land; push @{ $por_land{ $meta{$_}{land} } }, $_ for grep { $meta{$_}{land} } @orden;
for my $f ("$ROOT/index.html", (grep { !m{/blog/index\.html$} } glob("$ROOT/*/index.html")), glob("$ROOT/abogado-*/*/index.html")) {
  # $base = ruta de la página sin la barra inicial: "index.html" para la portada; "carpeta/" o "carpeta/sub/" para las demás
  (my $base = $f) =~ s{\\}{/}g; $base =~ s{^\Q$ROOT\E/}{}; $base =~ s{(?<=/)index\.html$}{};
  my $t = leer($f); my $o = $t;
  $t = pie($t);
  $t =~ s{\n?<!-- blog:inicio -->.*?<!-- blog:fin -->}{}s;
  if (my $arts = $por_land{$base}) {
    # Tarjetas: foto, materia, título (ancla o H1), resumen (meta description), fecha y llamada a leer. Estilos: .blog-rel en assets/css/style.css
    my $li = join '', map { my $m = $meta{$_}; my $src = imagen($_); my $alt = alt_foto($m->{h1});
      qq{<li class="blog-rel-card"><a class="blog-rel-link" href="/blog/$_/"><img alt="$alt" class="blog-rel-img" decoding="async" height="540" loading="lazy" src="$src" width="960"/><span class="blog-rel-body"><span class="blog-rel-tag">$m->{sec}</span><span class="blog-rel-title">$m->{ancla}</span><span class="blog-rel-desc">$m->{desc}</span><span class="blog-rel-meta"><time datetime="$fecha{$_}">} . humana($fecha{$_}) . qq{</time><span class="blog-rel-more" aria-hidden="true">Leer el artículo →</span></span></span></a></li>} } @$arts;
    my $blk = qq{\n<!-- blog:inicio --><section aria-labelledby="articulos-blog-titulo" class="section-rh blog-rel" id="articulos-blog"><div class="container-rh"><div class="blog-rel-head"><h2 id="articulos-blog-titulo">Artículos del blog sobre este tema</h2><p class="blog-rel-sub">Guías prácticas, sin tecnicismos, para entender su situación antes de la primera consulta.</p></div><ul class="blog-rel-grid">$li</ul><p class="blog-rel-all"><a class="blog-rel-btn" href="/blog/">Ver todos los artículos del blog jurídico</a></p></div></section><!-- blog:fin -->};
    # Sitio del bloque: tras «servicios relacionados»; en civil, tras las preguntas frecuentes (petición del cliente, 17/12)
    my $sitio = $base eq 'abogado-civil-granada/' ? qr{id="preguntas-frecuentes".*?</section>}s : qr{id="servicios-relacionados".*?</section>}s;
    $t =~ s{($sitio)}{$1$blk} or push @avisos, "$base: sin la sección tras la que va el bloque del blog, no se ha añadido";
  }
  # Home: carrusel con los 12 últimos artículos (3 a la vista en ordenador, flechas para pasar) con su ilustración (assets/img/blog/<slug>.svg; si falta, blog.svg) y barra de acceso al blog.
  # Estilos: .blog-home en el <style> de index.html. Ilustraciones: perl .herramientas/blog/ilustraciones.pl
  if ($base eq 'index.html' && $t =~ /<!-- blog-home:inicio -->/) {
    my @ult = @orden[0 .. ($#orden < 11 ? $#orden : 11)];
    my $cards = join '', map { my $m = $meta{$_}; my ($img) = grep { -e "$ROOT/assets/img/blog/$_" } "$_.webp", "$_.jpg", "$_.png", "$_.svg"; $img //= 'blog.svg';  # una foto (webp/jpg/png) tiene preferencia sobre la ilustración
      my $alt = alt_foto($m->{h1});
      qq{<li class="blog-home-card"><a class="blog-home-link" href="/blog/$_/"><img alt="$alt" class="blog-home-img" decoding="async" height="360" loading="lazy" src="/assets/img/blog/$img" width="640"/><span class="blog-home-body"><span class="blog-home-tag">$m->{sec}</span><span class="blog-home-title">$m->{h1}</span><span class="blog-home-desc">$m->{desc}</span><span class="blog-home-meta"><time datetime="$fecha{$_}">} . humana($fecha{$_}) . qq{</time><span aria-hidden="true">Leer el artículo →</span></span></span></a></li>} } @ult;
    my $total = scalar @orden;
    my $home = qq{<!-- blog-home:inicio --><div class="blog-home-carrusel"><button aria-controls="blog-home-pista" aria-label="Artículos anteriores" class="blog-home-flecha blog-home-prev" disabled type="button"><span aria-hidden="true">‹</span></button><ul aria-label="Artículos del blog" class="blog-home-grid" id="blog-home-pista" tabindex="0">$cards</ul><button aria-controls="blog-home-pista" aria-label="Artículos siguientes" class="blog-home-flecha blog-home-next" type="button"><span aria-hidden="true">›</span></button></div><div class="blog-home-barra"><p>Hay <strong>$total artículos</strong> publicados sobre penal, familia, herencias y civil.</p><a class="blog-home-btn" href="/blog/">Ver todos los artículos del blog →</a></div><!-- blog-home:fin -->};
    $t =~ s{<!-- blog-home:inicio -->.*?<!-- blog-home:fin -->}{$home}s;
  }
  print "$base (actualizado)\n" if $t ne $o and escribir($f, $t);
}

# ---------- comprobaciones ----------
for my $f ("$ROOT/blog/index.html", map { "$ROOT/blog/$_/index.html" } @pub) {
  my $t = leer($f);
  while ($t =~ m{<script type="application/ld\+json">(.*?)</script>}gs) { eval { $J->decode($1); 1 } or push @avisos, "$f: JSON-LD inválido" }
  while ($t =~ m{href="/blog/([^"/]+)/"}g) { push @avisos, "$f: enlaza a /blog/$1/, que no está publicado" unless $publicado{$1} }
  while ($t =~ m{href="/([^"#?]+\.html)"}g) { push @avisos, "$f: enlace a una dirección con .html: /$1" }
  while ($t =~ m{href="/((?:[^"/#?]+/)+)(?:[#?][^"]*)?"}g) { push @avisos, "$f: enlace roto /$1" unless -e "$ROOT/$1index.html" }
}
print "\nPublicados: ", scalar @pub, " · en cola: ", scalar @cola, ($cola[0] ? " · siguiente: $cola[0]" : ''), "\n";
print "AVISO: $_\n" for @avisos;
