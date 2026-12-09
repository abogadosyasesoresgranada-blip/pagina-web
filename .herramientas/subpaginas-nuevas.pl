#!/usr/bin/perl
# Disposición nueva de las subpáginas (dic. 2026): los estilos van en assets/css/subpagina.css (v1.3);
# este script solo sube la versión del CSS y añade el script de aparición suave. Se puede repetir sin duplicar nada.
use strict; use warnings; use utf8;
my $js = <<'JS';
<script>
/* aparicion-suave */
(function () {
  if (!('IntersectionObserver' in window)) return;
  var els = document.querySelectorAll('.contenido .indice-contenidos, .contenido .caja, .contenido .tabla-datos-wrap, .cta-cierre');
  if (!els.length) return;
  document.documentElement.classList.add('n-anim');
  var o = new IntersectionObserver(function (es) {
    es.forEach(function (e) { if (e.isIntersecting) { e.target.classList.add('n-visto'); o.unobserve(e.target); } });
  }, { rootMargin: '0px 0px -8% 0px' });
  els.forEach(function (el) { el.classList.add('n-ver'); o.observe(el); });
})();
</script>
JS
for my $f (glob '*.html') {
  open my $i, '<:encoding(UTF-8)', $f or die; my $t = do { local $/; <$i> }; close $i;
  next unless $t =~ s{subpagina\.css\?v=1\.2}{subpagina.css?v=1.3};
  if ($t =~ /class="indice-contenidos"/ && $t !~ /aparicion-suave/) { $t =~ s{</body>}{$js</body>} or die "$f: body\n" }
  open my $o, '>:encoding(UTF-8)', $f or die; print $o $t; close $o;
  print "$f\n";
}
