#!/usr/bin/perl
# Disposición nueva de los artículos del blog (dic. 2026): los estilos van en assets/css/blog.css (v1.7).
# Este script añade a las FUENTES (y aparcados) el script de aparición suave; luego hay que ejecutar blog.pl.
# Se puede repetir sin duplicar nada.
use strict; use warnings; use utf8;
my $js = <<'JS';
<script>
/* aparicion-suave */
(function () {
  if (!('IntersectionObserver' in window)) return;
  var els = document.querySelectorAll('.content-col .resumen-tldr, .content-col .indice-contenidos, .content-col .tabla-datos-wrap, .content-col .aviso, .cta-articulo, .rel-card');
  if (!els.length) return;
  document.documentElement.classList.add('n-anim');
  var o = new IntersectionObserver(function (es) {
    es.forEach(function (e) { if (e.isIntersecting) { e.target.classList.add('n-visto'); o.unobserve(e.target); } });
  }, { rootMargin: '0px 0px -8% 0px' });
  els.forEach(function (el) { el.classList.add('n-ver'); o.observe(el); });
})();
</script>
JS
for my $f (glob('.herramientas/blog/fuentes/*.html'), glob('.herramientas/blog/aparcados/*.html')) {
  open my $i, '<:encoding(UTF-8)', $f or die; my $t = do { local $/; <$i> }; close $i;
  next if $t =~ /aparicion-suave/;
  $t =~ s{</body>}{$js</body>} or die "$f: body\n";
  open my $o, '>:encoding(UTF-8)', $f or die; print $o $t; close $o;
  print "$f\n";
}
