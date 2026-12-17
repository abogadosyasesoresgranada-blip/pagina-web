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
my $CSS_V = '3.2'; my $JS_V = '2.2';

# Menú: [url, texto, title, texto oculto, submenú [[url, texto]], id, páginas de la sección]
my @MENU = (
  ['/', 'El despacho', 'El despacho · Fernando J. Robledillo, abogado en Granada', ''],
  ['/abogado-penalista-granada/', 'Penal', 'Abogado penalista en Granada', 'abogado penalista en Granada',
    [ ['/abogado-penalista-granada/violencia-genero/', 'Violencia de género'] ],
    'penal', '', [qw(/abogado-penalista-granada/violencia-genero/)] ],
  ['/abogado-de-familia-granada/', 'Familia y divorcios', 'Abogado de familia en Granada', 'abogado de familia en Granada',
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
  ['/abogado-civil.html', 'Civil', 'Abogado civil en Granada', 'abogado civil e inmobiliario en Granada'],
  ['/abogado-derecho-administrativo.html', 'Administrativo', 'Abogado de derecho administrativo en Granada', 'abogado de derecho administrativo en Granada'],
  ['/contacto.html', 'Contacto', 'Contactar con Robledillo &amp; Herrera Abogados', ''],
);
# Destino de «Ver todo …» en cada submenú (por defecto, la página de la sección)
my %TODO_ANCLA = (familia => '#todos-los-asuntos');
my $ACT = ' aria-current="page" style="color:var(--gold);"';
my $SEC = ' style="color:var(--gold);"';

sub menus { my $url = shift;   # $url = ruta de la página ("/", "/x.html", "/blog/…")
  my (@d, @m);
  for my $e (@MENU) {
    my ($href, $txt, $title, $sr, $sub, $id, $todo, $hijas) = @$e;
    my $srh = $sr ? qq{<span class="sr-only"> · $sr</span>} : '';
    my $en_seccion = $hijas && grep { $_ eq $url } @$hijas;
    my $marca = $url eq $href ? $ACT : $en_seccion ? $SEC : '';
    unless ($sub) {
      push @d, qq{<li><a href="$href"$marca title="$title">$txt$srh</a></li>};
      push @m, qq{<a href="$href"$marca>$txt$srh</a>}; next }
    my $sd = join "\n", (map { my ($u, $t) = @$_; my $a = $u eq $url ? ' aria-current="page"' : '';
      qq{<li><a href="$u"$a>$t</a></li>} } @$sub), ($todo ? qq{<li class="sub-todo"><a href="$href} . ($TODO_ANCLA{$id} // '') . qq{">$todo</a></li>} : ());
    my $sm = join '', (map { my ($u, $t) = @$_; my $a = $u eq $url ? ' aria-current="page"' : '';
      qq{<a class="submenu-link" href="$u"$a>$t</a>} } @$sub), ($todo ? qq{<a class="submenu-link" href="$href} . ($TODO_ANCLA{$id} // '') . qq{">$todo</a>} : ());
    my $abierto = 0;  # en el móvil los submenús salen siempre plegados (se abren con la flecha); la sección actual va marcada en dorado
    push @d, qq{<li class="has-sub"><a href="$href"$marca title="$title">$txt$srh</a><button aria-controls="sub-$id" aria-expanded="false" aria-label="Mostrar apartados de $txt" class="sub-toggle" type="button"><span aria-hidden="true" class="chev"></span></button>\n<ul class="submenu" id="sub-$id">\n$sd\n</ul></li>};
    push @m, qq{<div class="mobile-group"><div class="mobile-group-row"><a href="$href"$marca>$txt$srh</a><button aria-controls="msub-$id" aria-expanded="} . ($abierto ? 'true' : 'false') . qq{" aria-label="Mostrar apartados de $txt" class="mobile-sub-toggle" type="button"><span aria-hidden="true" class="chev"></span></button></div><div class="mobile-submenu" id="msub-$id"} . ($abierto ? '' : ' hidden') . qq{>$sm</div></div>};
  }
  # Móvil: «Blog jurídico» al final (en escritorio va en la barra superior)
  my $mb = $url eq '/blog/' ? $ACT : $url =~ m{^/blog/} ? $SEC : '';
  push @m, qq{<a href="/blog/"$mb>Blog jurídico</a>};
  ("<ul>\n" . join("\n", @d) . "\n</ul>", join("\n", @m));
}

# Barra superior (escritorio y tableta): enlace al blog antes de la dirección
my $BLOG_TOP = q{<li><a href="/blog/"><svg aria-hidden="true" fill="currentColor" height="14" viewBox="0 0 16 16" width="14" xmlns="http://www.w3.org/2000/svg"><path d="M5 10.5a.5.5 0 0 1 .5-.5h2a.5.5 0 0 1 0 1h-2a.5.5 0 0 1-.5-.5zm0-2a.5.5 0 0 1 .5-.5h5a.5.5 0 0 1 0 1h-5a.5.5 0 0 1-.5-.5zm0-2a.5.5 0 0 1 .5-.5h5a.5.5 0 0 1 0 1h-5a.5.5 0 0 1-.5-.5zm0-2a.5.5 0 0 1 .5-.5h5a.5.5 0 0 1 0 1h-5a.5.5 0 0 1-.5-.5z"/><path d="M3 0h10a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2v-1h1v1a1 1 0 0 0 1 1h10a1 1 0 0 0 1-1V2a1 1 0 0 0-1-1H3a1 1 0 0 0-1 1v1H1V2a2 2 0 0 1 2-2z"/><path d="M1 5v-.5a.5.5 0 0 1 1 0V5h.5a.5.5 0 0 1 0 1h-2a.5.5 0 0 1 0-1H1zm0 3v-.5a.5.5 0 0 1 1 0V8h.5a.5.5 0 0 1 0 1h-2a.5.5 0 0 1 0-1H1zm0 3v-.5a.5.5 0 0 1 1 0v.5h.5a.5.5 0 0 1 0 1h-2a.5.5 0 0 1 0-1H1z"/></svg> Blog jurídico</a></li>
};

# Carpetas de sección: la página del área es su index.html y cada subpágina va en su propia carpeta
# (/abogado-de-familia-granada/ y /abogado-de-familia-granada/divorcios/, desde el 18/12/2026;
# penal y herencias, igual: /abogado-penalista-granada/ y /abogado-herencias-granada/).
my @files = (bsd_glob("$ROOT/*.html"), bsd_glob("$ROOT/blog/*.html"),
             bsd_glob("$ROOT/abogado-*/index.html"), bsd_glob("$ROOT/abogado-*/*/index.html"),
             bsd_glob("$ROOT/.herramientas/blog/fuentes/*.html"), bsd_glob("$ROOT/.herramientas/blog/aparcados/*.html"),
             "$ROOT/.herramientas/blog/plantilla-portada.html");
my ($cambiados, @avisos) = (0);
for my $f (@files) {
  open my $i, '<:encoding(UTF-8)', $f or die "$f: $!"; local $/; my $t = <$i>; close $i; my $o = $t;
  (my $rel = $f) =~ s{^\Q$ROOT\E}{}; $rel =~ s{\\}{/}g;
  (my $url = $rel) =~ s{/index\.html$}{/};   # "/index.html" -> "/", "/blog/index.html" -> "/blog/", "/carpeta/x/index.html" -> "/carpeta/x/"
  $url = '/blog/' . ($rel =~ m{([^/]+)$})[0] if $rel =~ m{^/\.herramientas/};   # fuentes: se publican en /blog/
  $url = '/blog/' if $rel =~ m{plantilla-portada\.html$};
  my ($dm, $mm) = menus($url);
  if ($t =~ m{<div class="top-bar[^"]*">(.*?)</ul>}s && $1 !~ m{href="/blog/"}) {
    $t =~ s{(<div class="top-bar[^"]*">(?:(?!</ul>).)*?)(<li class="d-none d-lg-block"><a[^>]*href="https://maps\.app)}{$1$BLOG_TOP$2}s
      or push @avisos, "$rel: no se pudo añadir el blog a la barra superior" }
  my $nd = ($t =~ s{(<nav[^>]*id="desktop-nav"[^>]*>).*?(</nav>)}{$1\n$dm\n$2}s);
  my $nm = ($t =~ s{(<nav[^>]*id="mobileMenu"[^>]*>)\s*(<button[^>]*id="closeMenuBtn".*?</button>).*?(</nav>)}{$1\n$2\n$mm\n$3}s);
  push @avisos, "$rel: menú de escritorio no encontrado" unless $nd;
  push @avisos, "$rel: menú móvil no encontrado" unless $nm;
  $t =~ s{/assets/css/style\.css\?v=[0-9.]+}{/assets/css/style.css?v=$CSS_V}g;
  $t =~ s{/assets/js/main\.js\?v=[0-9.]+}{/assets/js/main.js?v=$JS_V}g;
  next if $t eq $o;
  open my $w, '>:encoding(UTF-8)', $f or die; print $w $t; close $w; $cambiados++;
}
print "Páginas actualizadas: $cambiados de ", scalar @files, "\n";
print "AVISO: $_\n" for @avisos;
