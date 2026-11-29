#!/usr/bin/perl
# Genera las ilustraciones de los artículos del blog: assets/img/blog/<slug>.svg
# (fondo azul marino de la web, icono de línea en dorado). Una por artículo y una genérica (blog.svg),
# que blog.pl usa cuando un artículo todavía no tiene la suya. Para un artículo nuevo: añadir aquí
# su slug con el dibujo (trazos en una caja de 120 × 120) y ejecutar: perl .herramientas/blog/ilustraciones.pl
use strict; use warnings; use utf8;
use File::Basename; use File::Path qw(make_path);
my $ROOT = dirname(dirname(dirname(File::Spec->rel2abs(__FILE__)))); use File::Spec;
my $DIR = "$ROOT/assets/img/blog"; make_path($DIR);

my $DOC = 'M30 12 H74 L92 30 V108 H30 Z M74 12 V30 H92';
my %ICONO = (
  'blog' => 'M60 14 V104 M36 104 H84 M24 34 H96 M24 34 L12 66 H36 Z M96 34 L84 66 H108 Z',
  'alcoholemia-positiva-penas-juicio-rapido' => 'M15 78 L25 56 Q28 50 36 50 L84 50 Q92 50 95 56 L105 78 V94 H15 Z M38 94 m-9 0 a9 9 0 1 0 18 0 a9 9 0 1 0 -18 0 M82 94 m-9 0 a9 9 0 1 0 18 0 a9 9 0 1 0 -18 0 M51 8 H69 L65 24 H55 Z M60 24 V34 M53 34 H67',
  'denuncia-violencia-genero-primeras-72-horas' => 'M60 12 L98 26 V58 Q98 90 60 108 Q22 90 22 58 V26 Z M60 42 V62 L74 70',
  'gastos-extraordinarios-pension-alimentos' => 'M34 14 H86 V106 L76 98 L68 106 L60 98 L52 106 L44 98 L34 106 Z M46 34 H74 M46 50 H74 M46 66 H62',
  'reducir-pension-alimentos-paro' => 'M20 20 V100 H104 M30 36 L52 56 L68 48 L96 84 M96 84 L82 82 M96 84 L94 70',
  'dispensa-declarar-416-lecrim' => 'M18 22 H102 V78 H56 L38 98 V78 H18 Z M48 38 L72 62 M72 38 L48 62',
  'pension-compensatoria-nueva-pareja' => 'M46 62 m-26 0 a26 26 0 1 0 52 0 a26 26 0 1 0 -52 0 M76 62 m-26 0 a26 26 0 1 0 52 0 a26 26 0 1 0 -52 0',
  'suspension-pena-prision-requisitos' => 'M24 16 H96 V104 H24 Z M42 16 V104 M60 16 V104 M78 16 V104',
  'cambio-residencia-menor-sin-consentimiento' => 'M14 62 L48 32 L82 62 M24 54 V98 H72 V54 M82 84 H108 M98 74 L108 84 L98 94',
  'prescripcion-delitos-plazos' => 'M32 14 H88 M32 106 H88 M36 14 Q36 46 60 60 Q84 74 84 106 M84 14 Q84 46 60 60 Q36 74 36 106',
  'desheredar-hijo-causas' => "$DOC M42 46 H80 M42 58 H80 M48 72 L72 94 M72 72 L48 94",
  'desahucio-precario-familiar' => 'M38 60 m-20 0 a20 20 0 1 0 40 0 a20 20 0 1 0 -40 0 M58 60 H104 M90 60 V76 M104 60 V72',
  'reclamar-deuda-procedimiento-monitorio' => "$DOC M74 62 Q62 50 52 62 Q46 73 52 84 Q62 96 74 84 M42 68 H64 M42 78 H64",
  'desahucio-impago-alquiler-plazos-fases' => 'M16 58 L60 20 L104 58 M28 50 V102 H92 V50 M52 102 V72 H68 V102',
  'incumplimiento-contrato-resolucion-indemnizacion' => 'M26 12 H58 L50 36 L60 56 L48 80 L56 108 H26 Z M70 12 H94 V108 H68 L60 80 L72 56 L62 36 Z',
  'cancelacion-antecedentes-penales' => "$DOC M42 46 H80 M44 78 L56 90 L80 64",
);

for my $slug (sort keys %ICONO) {
  my $svg = <<"SVG";
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 640 360" role="img" aria-hidden="true">
<defs><linearGradient id="f" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#0a1628"/><stop offset="1" stop-color="#1f3557"/></linearGradient></defs>
<rect width="640" height="360" fill="url(#f)"/>
<circle cx="320" cy="180" r="132" fill="#bfa15f" fill-opacity=".08"/>
<circle cx="320" cy="180" r="132" fill="none" stroke="#bfa15f" stroke-opacity=".35" stroke-width="1.5"/>
<path d="M0 330 H640" stroke="#bfa15f" stroke-width="6"/>
<g transform="translate(224 84) scale(1.6)" fill="none" stroke="#d9bf7f" stroke-width="4.5" stroke-linecap="round" stroke-linejoin="round"><path d="$ICONO{$slug}"/></g>
</svg>
SVG
  open my $o, '>:encoding(UTF-8)', "$DIR/$slug.svg" or die "$slug: $!"; print $o $svg; close $o;
}
print scalar(keys %ICONO), " ilustraciones en assets/img/blog/\n";
