#!/usr/bin/perl
# ==========================================================================
# Menú principal (escritorio y móvil) de todas las páginas.
#   perl .herramientas/menu.pl
# Reescribe <nav id="desktop-nav"> y <nav id="mobileMenu"> en las páginas de
# la raíz, de las carpetas de sección (/abogado-de-familia-granada/…), del
# blog y de las fuentes del blog, marca la página actual y fija
# las versiones de style.css y main.js. Es idempotente: ejecutarlo también
# después de regenerar una subpágina con su crear-*.pl.
# ==========================================================================
use strict; use warnings; use utf8;
use File::Basename qw(dirname); use Cwd qw(abs_path); use File::Glob ':bsd_glob';
binmode STDOUT, ':encoding(UTF-8)';
my $ROOT = abs_path(dirname(abs_path($0)) . '/..');
my $CSS_V = '3.4'; my $JS_V = '2.3';

# Menú: [url, texto, title, texto oculto, submenú [[url, texto]], id, páginas de la sección]
my @MENU = (
  ['/', 'El despacho', 'El despacho · Fernando J. Robledillo, abogado en Granada', ''],
  ['/abogado-penalista-granada/', 'Penal', 'Abogado penalista en Granada', 'abogado penalista en Granada',
    [ ['/abogado-penalista-granada/violencia-genero/', 'Violencia de género'] ],
    'penal', '', [qw(/abogado-penalista-granada/violencia-genero/)] ],
  ['/abogado-de-familia-granada/', 'Familia', 'Abogado de familia en Granada', 'abogado de familia en Granada',
    [ ['/abogado-de-familia-granada/divorcios/', 'Divorcios'],
      ['/abogado-de-familia-granada/custodia-compartida/', 'Custodia compartida'],
      ['/abogado-de-familia-granada/regimen-visitas/', 'Régimen de visitas'],
      ['/abogado-de-familia-granada/patria-potestad/', 'Patria potestad'],
      ['/abogado-de-familia-granada/visitas-abuelos/', 'Visitas de los abuelos'],
      ['/abogado-de-familia-granada/pension-alimentos/', 'Pensión de alimentos'],
      ['/abogado-de-familia-granada/pension-alimentos-hijos-mayores/', 'Pensión de hijos mayores'],
      ['/abogado-de-familia-granada/pension-compensatoria/', 'Pensión compensatoria'],
      ['/abogado-de-familia-granada/vivienda-familiar/', 'Vivienda familiar'],
      ['/abogado-de-familia-granada/liquidacion-gananciales/', 'Liquidación de gananciales'],
      ['/abogado-de-familia-granada/modificacion-medidas/', 'Modificación de medidas'] ],
    'familia', 'Ver todo Derecho de Familia',
    [map { "/abogado-de-familia-granada/$_/" } qw(divorcios custodia-compartida regimen-visitas patria-potestad visitas-abuelos
        pension-alimentos pension-alimentos-hijos-mayores pension-compensatoria vivienda-familiar
        liquidacion-gananciales modificacion-medidas)] ],
  ['/abogado-herencias-granada/', 'Herencias', 'Abogado de herencias en Granada', 'abogado de herencias en Granada',
    [ ['/abogado-herencias-granada/herencia-sin-testamento/', 'Herencia sin testamento'] ],
    'herencias', '', [qw(/abogado-herencias-granada/herencia-sin-testamento/)] ],
  ['/abogado-civil-granada/', 'Civil', 'Abogado civil en Granada', 'abogado civil e inmobiliario en Granada'],
  ['/abogado-administrativo-granada/', 'Administrativo', 'Abogado de derecho administrativo en Granada', 'abogado de derecho administrativo en Granada'],
  # Blog: en el menú de escritorio y en el móvil, entre Administrativo y Contacto, destacado con contorno dorado
  ['/blog/', 'Blog', 'Blog jurídico', ''],
  ['/contacto/', 'Contacto', 'Contactar con Robledillo &amp; Herrera Abogados', ''],
);
# Destino de «Ver todo …» en cada submenú (por defecto, la página de la sección)
my %TODO_ANCLA = (familia => '#todos-los-asuntos');
my $ACT = ' aria-current="page" style="color:var(--gold);"';
my $SEC = ' style="color:var(--gold);"';

sub menus { my $url = shift;   # $url = ruta de la página ("/", "/contacto/", "/blog/", "/blog/<slug>/"…)
  my (@d, @m);
  for my $e (@MENU) {
    my ($href, $txt, $title, $sr, $sub, $id, $todo, $hijas) = @$e;
    my $srh = $sr ? qq{<span class="sr-only"> · $sr</span>} : '';
    my $es_blog = $href eq '/blog/';
    my $en_seccion = $es_blog ? scalar($url =~ m{^/blog/.}) : ($hijas && grep { $_ eq $url } @$hijas);   # un artículo marca «Blog» como su sección
    my $marca = $url eq $href ? $ACT : $en_seccion ? $SEC : '';
    if ($es_blog) {   # destacado con contorno dorado (.menu-blog y .mobile-blog en style.css); relleno dorado en el blog y sus artículos
      my $cl = $marca ? 'menu-blog menu-blog-activo' : 'menu-blog';
      my $clm = $marca ? 'mobile-blog mobile-blog-activo' : 'mobile-blog';
      my $ac = $url eq $href ? ' aria-current="page"' : '';
      push @d, qq{<li class="$cl"><a href="$href"$ac title="$title">$txt</a></li>};
      push @m, qq{<a class="$clm" href="$href"$ac><span>$txt</span></a>};
      next }
    unless ($sub) {
      push @d, qq{<li><a href="$href"$marca title="$title">$txt$srh</a></li>};
      push @m, qq{<a href="$href"$marca>$txt$srh</a>};
      next }
    my $sd = join "\n", (map { my ($u, $t) = @$_; my $a = $u eq $url ? ' aria-current="page"' : '';
      qq{<li><a href="$u"$a>$t</a></li>} } @$sub), ($todo ? qq{<li class="sub-todo"><a href="$href} . ($TODO_ANCLA{$id} // '') . qq{">$todo</a></li>} : ());
    my $sm = join '', (map { my ($u, $t) = @$_; my $a = $u eq $url ? ' aria-current="page"' : '';
      qq{<a class="submenu-link" href="$u"$a>$t</a>} } @$sub), ($todo ? qq{<a class="submenu-link" href="$href} . ($TODO_ANCLA{$id} // '') . qq{">$todo</a>} : ());
    my $abierto = 0;  # en el móvil los submenús salen siempre plegados (se abren con la flecha); la sección actual va marcada en dorado
    push @d, qq{<li class="has-sub"><a href="$href"$marca title="$title">$txt$srh</a><button aria-controls="sub-$id" aria-expanded="false" aria-label="Mostrar apartados de $txt" class="sub-toggle" type="button"><span aria-hidden="true" class="chev"></span></button>\n<ul class="submenu" id="sub-$id">\n$sd\n</ul></li>};
    push @m, qq{<div class="mobile-group"><div class="mobile-group-row"><a href="$href"$marca>$txt$srh</a><button aria-controls="msub-$id" aria-expanded="} . ($abierto ? 'true' : 'false') . qq{" aria-label="Mostrar apartados de $txt" class="mobile-sub-toggle" type="button"><span aria-hidden="true" class="chev"></span></button></div><div class="mobile-submenu" id="msub-$id"} . ($abierto ? '' : ' hidden') . qq{>$sm</div></div>};
  }
  ("<ul>\n" . join("\n", @d) . "\n</ul>", join("\n", @m));
}

# Barra superior: el blog ya no va aquí; desde el 18/12/2026 está en el menú principal («Blog», antes de Contacto).
# Si alguna página (por ejemplo, una fuente antigua del blog) todavía trae el enlace, se quita (en el bucle de abajo).

# Carpetas de sección: la página del área es su index.html y cada subpágina va en su propia carpeta
# (/abogado-de-familia-granada/ y /abogado-de-familia-granada/divorcios/, desde el 18/12/2026;
# penal y herencias, igual: /abogado-penalista-granada/ y /abogado-herencias-granada/).
# Desde el 20/12/2026 ninguna dirección lleva «.html»: todas las páginas son el index.html de su
# carpeta (/contacto/, /abogado-civil-granada/, /blog/<slug>/…). En la raíz solo queda index.html.
my @files = (bsd_glob("$ROOT/*.html"), bsd_glob("$ROOT/*/index.html"), bsd_glob("$ROOT/*/*/index.html"),
             bsd_glob("$ROOT/.herramientas/blog/fuentes/*.html"), bsd_glob("$ROOT/.herramientas/blog/aparcados/*.html"),
             "$ROOT/.herramientas/blog/plantilla-portada.html");
my ($cambiados, $puentes, @avisos) = (0, 0);
for my $f (@files) {
  open my $i, '<:encoding(UTF-8)', $f or die "$f: $!"; local $/; my $t = <$i>; close $i; my $o = $t;
  # Páginas puente (dirección antigua que salta a la nueva): no llevan menú
  if ($t =~ /http-equiv="refresh"/) { $puentes++; next }
  (my $rel = $f) =~ s{^\Q$ROOT\E}{}; $rel =~ s{\\}{/}g;
  (my $url = $rel) =~ s{/index\.html$}{/};   # "/index.html" -> "/", "/blog/index.html" -> "/blog/", "/carpeta/x/index.html" -> "/carpeta/x/"
  $url = '/blog/' . ($rel =~ m{([^/]+)\.html$})[0] . '/' if $rel =~ m{^/\.herramientas/};   # fuentes: se publican en /blog/<slug>/
  $url = '/blog/' if $rel =~ m{plantilla-portada\.html$};
  my ($dm, $mm) = menus($url);
  $t =~ s{(<div class="top-bar[^"]*">(?:(?!</ul>).)*?)<li><a href="/blog/">(?:(?!</li>).)*</li>\n?}{$1}s;
  my $nd = ($t =~ s{(<nav[^>]*id="desktop-nav"[^>]*>).*?(</nav>)}{$1\n$dm\n$2}s);
  my $nm = ($t =~ s{(<nav[^>]*id="mobileMenu"[^>]*>)\s*(<button[^>]*id="closeMenuBtn".*?</button>).*?(</nav>)}{$1\n$2\n$mm\n$3}s);
  push @avisos, "$rel: menú de escritorio no encontrado" unless $nd;
  push @avisos, "$rel: menú móvil no encontrado" unless $nm;
  $t =~ s{/assets/css/style\.css\?v=[0-9.]+}{/assets/css/style.css?v=$CSS_V}g;
  $t =~ s{/assets/js/main\.js\?v=[0-9.]+}{/assets/js/main.js?v=$JS_V}g;
  next if $t eq $o;
  open my $w, '>:encoding(UTF-8)', $f or die; print $w $t; close $w; $cambiados++;
}
print "Páginas actualizadas: $cambiados de ", scalar(@files) - $puentes, "\n";
print "Páginas puente omitidas: $puentes\n" if $puentes;
print "AVISO: $_\n" for @avisos;
