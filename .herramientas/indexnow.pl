#!/usr/bin/perl
# Avisa a Bing (y al resto de buscadores de IndexNow: Yandex, Seznam, Naver...)
# de las URL nuevas o cambiadas, para que las rastreen sin esperar.
#
# Uso (desde la raíz del proyecto, DESPUÉS de desplegar):
#   perl .herramientas/indexnow.pl                      -> todas las URL del sitemap
#   perl .herramientas/indexnow.pl /blog/articulo/      -> solo las indicadas
#
# La clave es el archivo <clave>.txt de la raíz (32 caracteres hexadecimales).
# Debe estar publicado en el servidor; si se borra, IndexNow deja de funcionar.
use strict;
use warnings;
use IPC::Open2;

my $HOST = 'abogadosyasesoresgranada.es';
my $BASE = "https://$HOST";

my ($keyfile) = grep { /^[0-9a-f]{32}\.txt$/ } glob('*.txt');
die "No encuentro el archivo de clave <32 hex>.txt en la raíz\n" unless $keyfile;
(my $key = $keyfile) =~ s/\.txt$//;

my @urls;
if (@ARGV) {
    for (@ARGV) {
        my $u = /^https?:/ ? $_ : $BASE . (m{^/} ? $_ : "/$_");
        push @urls, $u;
    }
} else {
    open my $fh, '<:encoding(UTF-8)', 'sitemap.xml' or die "sitemap.xml: $!\n";
    local $/;
    my $xml = <$fh>;
    @urls = $xml =~ m{<loc>\s*([^<\s]+)\s*</loc>}g;
}
@urls = grep { m{^\Q$BASE\E/} } @urls;
die "No hay URL que enviar\n" unless @urls;

my $json = sprintf '{"host":"%s","key":"%s","keyLocation":"%s/%s","urlList":[%s]}',
    $HOST, $key, $BASE, $keyfile, join(',', map { qq{"$_"} } @urls);

print "Enviando ", scalar(@urls), " URL a IndexNow...\n";
# El JSON va a curl por la entrada estándar, sin archivo temporal: desde Git Bash, el perl de MSYS crea
# el temporal en /tmp y el curl de Windows no sabe leer esa ruta (falló el 29/12/2026).
my $pid = open2(my $out, my $in, 'curl', '-s', '-o', '-', '-w', '%{http_code}', '-X', 'POST',
    '-H', 'Content-Type: application/json; charset=utf-8', '--data-binary', '@-',
    'https://api.indexnow.org/indexnow');
binmode $in, ':encoding(UTF-8)';
print $in $json;
close $in;
my $resp = do { local $/; <$out> } // '';
waitpid $pid, 0;
my ($code) = $resp =~ /(\d{3})\s*\z/;
$code //= '';
my %txt = (
    200 => 'OK: URL recibidas',
    202 => 'Aceptado: la clave se está validando (normal la primera vez)',
    400 => 'Petición mal formada',
    403 => 'Clave no válida: el archivo de clave no está en el servidor o no coincide',
    422 => 'Alguna URL no es del dominio o la clave no coincide',
    429 => 'Demasiadas peticiones: esperar y repetir',
);
print "Respuesta $code: ", ($txt{$code} // 'desconocida'), "\n";
exit($code =~ /^20[02]$/ ? 0 : 1);
