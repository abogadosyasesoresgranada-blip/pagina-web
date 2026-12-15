/* Herramientas de los artículos del blog y de la página de Derecho administrativo. Todo se calcula en el navegador: no se envía ni se guarda ningún dato.
   No se usa <form>: main.js registra cualquier envío de formulario como contacto. */
(function () {
  "use strict";
  var WA = "https://wa.me/34610184963?text=";

  function medir(nombre) { // solo con cookies aceptadas, y solo el nombre de la herramienta
    if (typeof window.gtag === "function") window.gtag("event", "usar_herramienta", { herramienta: nombre });
  }
  function mostrar(caja, html, error) {
    caja.classList.toggle("herr-error", !!error);
    caja.innerHTML = html;
  }

  /* ---------- Cancelación de antecedentes (arts. 33 y 136 CP) ---------- */
  function sumar(f, a, m, d) {
    var r = new Date(Date.UTC(f.getUTCFullYear() + a, f.getUTCMonth() + m, 1));
    var ult = new Date(Date.UTC(r.getUTCFullYear(), r.getUTCMonth() + 1, 0)).getUTCDate();
    r.setUTCDate(Math.min(f.getUTCDate(), ult) + d);
    return r;
  }
  function fecha(s) {
    var p = /^(\d{4})-(\d\d)-(\d\d)$/.exec(s || "");
    return p && +p[1] >= 1950 && +p[1] <= 2100 ? new Date(Date.UTC(+p[1], p[2] - 1, +p[3])) : null;
  }
  function humana(f) {
    return f.toLocaleDateString("es-ES", { day: "numeric", month: "long", year: "numeric", timeZone: "UTC" });
  }
  // Plazo en meses. La duración se compara en años y meses: «1 año» supera los 12 meses (STS 141/2018).
  function plazo(tipo, a, m, d, imprudente) {
    if (tipo === "absoluta" || tipo === "patria") return imprudente ? 24 : 120;
    var dias = a * 365 + m * 30 + d;
    m += Math.floor(d / 30); d = d % 30; // penas expresadas en días
    var meses = a * 12 + m;
    function supera(n) { return meses > n || (meses === n && d > 0); }
    var leve = {
      multa: !supera(3), localizacion: !supera(3), tbc: dias <= 30,
      conducir: !supera(12), armas: !supera(12), alejamiento: meses < 6
    }[tipo] || false;
    if (leve) return 6;
    if (imprudente) return 24;
    var grave = {
      prision: supera(60), inhabilitacion: supera(60), alejamiento: supera(60),
      conducir: supera(96), armas: supera(96)
    }[tipo] || false;
    if (grave) return 120;
    if (a === 0 && !supera(12)) return 24;
    return meses < 36 ? 36 : 60;
  }
  function textoPlazo(n) { return n === 6 ? "6 meses" : n / 12 + " años"; }
  // penas: [{tipo, a, m, d, fecha, suspendida, remitida}]
  function calcular(penas, imprudente) {
    var r = { plazo: 0, extincion: null, pendiente: false };
    penas.forEach(function (p) {
      var n = plazo(p.tipo, p.a, p.m, p.d, imprudente);
      var ext = p.suspendida ? sumar(p.fecha, p.a, p.m, p.d) : p.fecha;
      if (n > r.plazo) r.plazo = n;
      if (!r.extincion || ext > r.extincion) r.extincion = ext;
      if (p.suspendida && !p.remitida) r.pendiente = true;
    });
    r.inicio = sumar(r.extincion, 0, 0, 1);
    r.desde = sumar(sumar(r.extincion, 0, r.plazo, 0), 0, 0, 1);
    return r;
  }

  var calc = document.getElementById("calculadora-antecedentes");
  if (calc) {
    var lista = calc.querySelector("[data-penas]"), plantilla = calc.querySelector("template");
    var res = calc.querySelector(".herr-resultado"), cuenta = 0;
    var sinDuracion = { absoluta: 1, patria: 1 };
    var ajustar = function (fs) {
      var q = function (c) { return fs.querySelector('[data-c="' + c + '"]'); };
      var t = q("tipo").value, prision = t === "prision", susp = prision && q("suspendida").checked;
      fs.querySelector("[data-duracion]").hidden = !!sinDuracion[t];
      fs.querySelector("[data-prision]").hidden = !prision;
      fs.querySelector("[data-remision]").hidden = !susp;
      fs.querySelector("[data-fecha-label]").textContent = susp
        ? "Fecha en que se concedió la suspensión"
        : "Fecha en que quedó cumplida (o en que terminará)";
    };
    var numerar = function () {
      var f = lista.querySelectorAll("fieldset");
      f.forEach(function (x, i) {
        x.querySelector("legend").textContent = "Pena " + (i + 1);
        x.querySelector(".herr-quitar").hidden = f.length === 1;
      });
      calc.querySelector("[data-anadir]").hidden = f.length >= 6;
    };
    var anadir = function () {
      var fs = plantilla.content.firstElementChild.cloneNode(true);
      cuenta++;
      fs.querySelectorAll("[data-c]").forEach(function (c) {
        var id = "pena" + cuenta + "-" + c.getAttribute("data-c"), l = fs.querySelector('[data-para="' + c.getAttribute("data-c") + '"]');
        c.id = id; if (l) l.htmlFor = id;
      });
      fs.addEventListener("change", function () { ajustar(fs); });
      fs.querySelector(".herr-quitar").addEventListener("click", function () {
        fs.remove(); numerar(); res.innerHTML = ""; calc.querySelector("[data-anadir]").focus();
      });
      lista.appendChild(fs); ajustar(fs); numerar();
      return fs;
    };
    anadir();
    calc.querySelector("[data-anadir]").addEventListener("click", function () { anadir().querySelector("select").focus(); });
    calc.addEventListener("change", function () { res.innerHTML = ""; });
    calc.querySelector("[data-calcular]").addEventListener("click", function () {
      var penas = [], error = "";
      lista.querySelectorAll("fieldset").forEach(function (fs, i) {
        var v = function (c) { return fs.querySelector('[data-c="' + c + '"]'); };
        var n = function (c) { var x = v(c).value.trim(); return x === "" ? 0 : Number(x); };
        var t = v("tipo").value, fija = sinDuracion[t];
        var p = { tipo: t, a: fija ? 0 : n("anos"), m: fija ? 0 : n("meses"), d: fija ? 0 : n("dias"), fecha: fecha(v("fecha").value),
          suspendida: t === "prision" && v("suspendida").checked, remitida: v("remitida").value === "si" };
        if (error) return;
        if (![p.a, p.m, p.d].every(function (x) { return Number.isInteger(x) && x >= 0; }) || p.a > 40 || p.m > 480 || p.d > 400) error = "Revise la duración de la pena " + (i + 1) + ": use números enteros.";
        else if (!fija && p.a + p.m + p.d === 0) error = "Indique la duración de la pena " + (i + 1) + ".";
        else if (!p.fecha) error = "Indique la fecha de la pena " + (i + 1) + ".";
        penas.push(p);
      });
      if (error) return mostrar(res, "<p>" + error + "</p>", true);
      medir("calculadora_antecedentes");
      var cta = '<p><a class="enlace-tema" href="' + WA + encodeURIComponent("Hola, he usado la calculadora de cancelación de antecedentes penales y quería consultar mi caso.") + '" target="_blank" rel="noopener">Comprobar este resultado con el despacho por WhatsApp →</a></p>';
      if (calc.querySelector("[data-posterior]").value === "si") {
        return mostrar(res, '<p class="herr-titular">Con una condena por hechos posteriores, esta cuenta no sirve.</p><p>Si el nuevo delito se cometió antes de que terminara el plazo, la cancelación de la primera condena queda interrumpida y normalmente hay que esperar al plazo de la última. Conviene calcular todas las condenas a la vez.</p>' + cta);
      }
      var r = calcular(penas, calc.querySelector("[data-imprudente]").checked);
      var h = new Date(), hoy = new Date(Date.UTC(h.getFullYear(), h.getMonth(), h.getDate())), cumplido = r.desde <= hoy;
      var tit = r.pendiente
        ? (cumplido ? "El plazo ya habría transcurrido, pero falta la remisión definitiva." : "Fecha estimada: a partir del " + humana(r.desde) + ", si antes se acuerda la remisión definitiva.")
        : (cumplido ? "El plazo ya se habría cumplido: puede pedir la cancelación desde el " + humana(r.desde) + "." : "Podrá pedir la cancelación a partir del " + humana(r.desde) + ".");
      var li = "<li>Plazo aplicado: <strong>" + textoPlazo(r.plazo) + "</strong>" + (penas.length > 1 ? " (el más largo de las penas indicadas)" : "") + ".</li>"
        + "<li>Empieza a contar el <strong>" + humana(r.inicio) + "</strong>" + (penas.length > 1 ? ", cuando ya están cumplidas todas las penas" : "") + ".</li>";
      if (penas.some(function (p) { return p.suspendida; })) li += "<li>En la prisión suspendida se cuenta como si la pena se hubiera cumplido desde el día siguiente a la suspensión (art. 136.2 CP).</li>";
      if (r.pendiente) li += "<li>Sin la remisión definitiva no se puede cancelar todavía: hay que pedir al juzgado que la acuerde cuando termine el plazo de suspensión.</li>";
      mostrar(res, '<p class="herr-titular">' + tit + "</p><ul>" + li + "</ul>" + cta);
    });
  }

  /* ---------- Test de suspensión (art. 2 RDL 29/2026, arts. 22.6 y 441 LEC) ---------- */
  function suspension(tipo, dueno, vuln, alt) {
    var juridica = dueno === "juridica" || dueno === "fondo";
    var filtro = "En todo caso, si la vivienda es la residencia habitual del ocupante, el tribunal puede suspender antes el proceso hasta " + (juridica ? "cuatro" : "dos") + " meses para que actúen los servicios sociales (art. 441.6 LEC).";
    if (vuln === "no") return { t: "En principio, no.", l: ["Las suspensiones del Real Decreto-ley 29/2026 exigen que el ocupante acredite una situación de vulnerabilidad.", "El juzgado avisará igualmente a los servicios sociales si la vivienda es su residencia habitual (art. 441.5 LEC)."] };
    var duda = vuln === "nose" ? ["Este resultado solo vale si se acredita la vulnerabilidad económica. Como regla general, el juez mira si los ingresos del hogar no llegan a tres veces el IPREM y si la renta, en los desahucios por impago, más los suministros superan el 30 % de esos ingresos (art. 441.7 LEC)."] : [];
    if (dueno === "fondo") {
      if (alt === "si") return { t: "En principio, no: el ocupante tiene alternativa habitacional.", l: [filtro].concat(duda) };
      return { t: "Sí: el proceso puede quedar suspendido hasta el 31 de diciembre de 2030.", l: ["Es el régimen del art. 2.1 del Real Decreto-ley 29/2026, sin el límite de tres años ni la compensación del art. 2.2."].concat(duda) };
    }
    if (tipo === "impago" && vuln !== "social") {
      var l = ["La Administración tiene dos meses para ofrecer alojamiento al inquilino o pagar toda la deuda y las costas. Durante ese tiempo el proceso queda suspendido.", "Si no hace ninguna de las dos cosas, pasa a ser deudora en lugar del inquilino, pero no hay lanzamiento y el contrato sigue hasta su expiración mientras dure la vulnerabilidad."];
      if (dueno === "p2") l.push("La excepción para el particular con dos viviendas o menos está en el art. 2.2 del Real Decreto-ley, no en el art. 22.6 LEC. En un impago no conviene contar con ella.");
      return { t: "El desahucio puede paralizarse, pero por otra vía: la del art. 22.6 LEC.", l: l.concat([filtro], duda) };
    }
    if (alt === "si") return { t: "En principio, no: el ocupante tiene alternativa habitacional.", l: ["La suspensión del art. 2.2 del Real Decreto-ley 29/2026 exige que carezca de ella.", filtro].concat(duda) };
    if (dueno === "p2" && vuln !== "social") return { t: "En principio, no: está en la excepción del propietario con dos viviendas o menos.", l: ["La vulnerabilidad económica del ocupante no prevalece cuando el demandante es una persona física titular de dos viviendas o menos (art. 2.2 del Real Decreto-ley 29/2026). Conviene acreditarlo desde la demanda.", filtro].concat(duda) };
    var s = ["Si la Administración no responde o no tiene alojamiento que ofrecer, el tribunal suspende el proceso, lo revisa cada doce meses y levanta la suspensión, como máximo, a los tres años (art. 2.2 del Real Decreto-ley 29/2026)."];
    if (dueno === "p2") s.unshift("La excepción del propietario con dos viviendas o menos solo menciona la vulnerabilidad económica. Si la del ocupante es social, la cuestión puede discutirse.");
    if (dueno === "p2" || dueno === "p3") s.push("No procede si el tribunal aprecia que debe prevalecer la vulnerabilidad del propio propietario.");
    if (dueno === "juridica") s.push("La compensación a cargo de la Administración solo alcanza a las personas jurídicas dedicadas al alquiler asequible o social.");
    else if (tipo === "precario") s.push("El auto debe fijar una compensación a cargo de la Administración. Como en el precario no hay renta pactada, puede quedar reducida a los suministros impagados y las costas.");
    else s.push("El auto debe fijar una compensación a cargo de la Administración: como máximo, la renta dejada de percibir, los suministros impagados y las costas.");
    return { t: dueno === "p2" ? "Puede afectarle: dependerá de cómo lo valore el tribunal." : "Sí, puede afectarle: hasta tres años de suspensión.", l: s.concat([filtro], duda) };
  }

  var test = document.getElementById("test-suspension");
  if (test) {
    var rt = test.querySelector(".herr-resultado");
    test.addEventListener("change", function () { rt.innerHTML = ""; });
    test.querySelector("[data-comprobar]").addEventListener("click", function () {
      var v = ["tipo", "dueno", "vuln", "alt"].map(function (c) { return test.querySelector('[data-c="' + c + '"]').value; });
      if (v.indexOf("") > -1) return mostrar(rt, "<p>Responda a las cuatro preguntas para ver el resultado.</p>", true);
      medir("test_suspension_desahucio");
      var r = suspension(v[0], v[1], v[2], v[3]);
      mostrar(rt, '<p class="herr-titular">' + r.t + "</p><ul><li>" + r.l.join("</li><li>") + '</li></ul><p><a class="enlace-tema" href="' + WA + encodeURIComponent("Hola, he hecho el test sobre la suspensión de desahucios y quería consultar mi caso.") + '" target="_blank" rel="noopener">Consultar este resultado con el despacho por WhatsApp →</a></p>');
    });
  }

  /* ---------- Plazos para recurrir (arts. 30, 67, 73, 122 y 124 Ley 39/2015; 46 y 128 LJCA; 71 LRJS) ----------
     Solo se descuentan los festivos nacionales que no se pueden sustituir. Los autonómicos y locales
     alargarían el plazo, nunca lo acortarían: así, la fecha que sale es siempre la más prudente. */
  function viernesSanto(y) {
    var a = y % 19, b = Math.floor(y / 100), c = y % 100, d = Math.floor(b / 4), e = b % 4, f = Math.floor((b + 8) / 25);
    var g = Math.floor((b - f + 1) / 3), h = (19 * a + b - d - g + 15) % 30, i = Math.floor(c / 4), k = c % 4;
    var l = (32 + 2 * e + 2 * i - h - k) % 7, m = Math.floor((a + 11 * h + 22 * l) / 451), n = h + l - 7 * m + 114;
    return new Date(Date.UTC(y, Math.floor(n / 31) - 1, n % 31 + 1 - 2));
  }
  function inhabil(f) {
    var s = f.getUTCDay(), md = (f.getUTCMonth() + 1) * 100 + f.getUTCDate();
    return s === 0 || s === 6 || [101, 501, 815, 1012, 1101, 1206, 1208, 1225].indexOf(md) > -1 || +f === +viernesSanto(f.getUTCFullYear());
  }
  function dia(f, n) { return new Date(+f + n * 864e5); }
  function vencimiento(tipo, f) {
    var fin, i;
    if (tipo === "alegaciones" || tipo === "previa") {
      fin = f;
      for (i = tipo === "previa" ? 30 : 10; i > 0; i--) { do { fin = dia(fin, 1); } while (inhabil(fin)); }
      return { fin: fin };
    }
    if (tipo === "patrimonial") return { fin: sumar(f, 1, 0, 0) };
    if (tipo === "recurso") fin = sumar(f, 0, 1, 0);
    else { // contencioso: agosto no corre
      var y = f.getUTCFullYear(), ago = new Date(Date.UTC(y, 7, 1)), finAgo = new Date(Date.UTC(y, 7, 31));
      fin = f >= ago && f <= finAgo ? new Date(Date.UTC(y, 9, 31)) : sumar(f, 0, 2, 0);
      var agosto = f <= finAgo && fin >= ago;
      if (agosto && f < ago) fin = sumar(f, 0, 3, 0);
    }
    var base = fin;
    while (inhabil(fin)) fin = dia(fin, 1);
    return { fin: fin, prorroga: +fin !== +base, agosto: !!agosto };
  }

  var cp = document.getElementById("calculadora-plazos");
  if (cp) {
    var rp = cp.querySelector(".herr-resultado"), tp = cp.querySelector('[data-c="tipo"]'), fp = cp.querySelector('[data-c="fecha"]');
    var info = {
      alegaciones: ["presentar alegaciones", "<li>Son <strong>10 días hábiles</strong>: no cuentan sábados, domingos ni festivos (art. 30.2 de la Ley 39/2015). Compruebe si su notificación fija otro plazo.</li><li>No presentar alegaciones no le impide recurrir después la resolución, pero lo que pudo alegar y no alegó puede quedar fuera del recurso (art. 118 de la Ley 39/2015).</li>"],
      recurso: ["presentar el recurso de alzada o de reposición", "<li>Es <strong>un mes</strong>, de fecha a fecha: vence el mismo día del mes siguiente, y agosto cuenta como cualquier otro mes (art. 30.4 de la Ley 39/2015).</li><li>Si no contestan, el recurso se entiende rechazado, como regla general, a los tres meses en la alzada y al mes en la reposición, y queda abierta la vía judicial.</li>"],
      contencioso: ["presentar el recurso contencioso-administrativo", "<li>Son <strong>dos meses</strong> desde la notificación de la resolución que pone fin a la vía administrativa (art. 46 LJCA).</li><li>Si la resolución no pone fin a esa vía, antes hay que presentar el recurso de alzada, que tiene un plazo de un mes.</li>"],
      previa: ["presentar la reclamación previa", "<li>Son <strong>30 días hábiles</strong> (art. 71 de la Ley reguladora de la jurisdicción social). Para impugnar un alta médica el plazo es mucho más corto: no use esta fecha.</li><li>El organismo tiene 45 días para contestar. Desde que rechaza la reclamación, o desde que se entiende rechazada, hay otros 30 días para demandar.</li>"],
      patrimonial: ["reclamar la indemnización a la Administración", "<li>Es <strong>un año</strong> (art. 67 de la Ley 39/2015). Si hubo lesiones, se cuenta desde la curación o desde que se determinan las secuelas, no desde el accidente.</li>"]
    };
    var rotular = function () {
      cp.querySelector("[data-fecha-label]").textContent = tp.value === "patrimonial"
        ? "Fecha del daño o, si hubo lesiones, de la curación o de la determinación de las secuelas" : "Fecha en que se le notificó";
      cp.querySelector("[data-ayuda]").hidden = tp.value === "patrimonial";
    };
    rotular();
    cp.addEventListener("change", function () { rp.innerHTML = ""; rotular(); });
    cp.querySelector("[data-calcular]").addEventListener("click", function () {
      var t = tp.value, f = fecha(fp.value), h = new Date(), hoy = new Date(Date.UTC(h.getFullYear(), h.getMonth(), h.getDate()));
      if (!t) return mostrar(rp, "<p>Elija qué quiere presentar.</p>", true);
      if (!f) return mostrar(rp, "<p>Indique la fecha.</p>", true);
      if (f > hoy) return mostrar(rp, "<p>La fecha no puede ser posterior a hoy.</p>", true);
      medir("calculadora_plazos_administrativos");
      var r = vencimiento(t, f), quedan = Math.round((r.fin - hoy) / 864e5), x = info[t], li = x[1];
      if (r.agosto) li += "<li>El mes de agosto no corre para este recurso (art. 128.2 LJCA), y ya está descontado.</li>";
      if (r.prorroga) li += "<li>El último día caía en fin de semana o festivo, y el plazo pasa al siguiente día hábil.</li>";
      var tit = quedan < 0 ? "El plazo para " + x[0] + " habría terminado el " + humana(r.fin) + "."
        : "Tiene hasta el " + humana(r.fin) + " para " + x[0] + ".";
      var resto = quedan < 0 ? "<p>No lo dé por perdido sin comprobarlo: si la notificación fue defectuosa, el plazo pudo no empezar ese día. Los festivos autonómicos y locales también pueden haberlo alargado.</p>"
        : "<p>" + (quedan === 0 ? "<strong>Es hoy.</strong>" : quedan === 1 ? "<strong>Es mañana.</strong>" : "Quedan <strong>" + quedan + " días naturales</strong>.") + " No apure: hay que pedir el expediente y preparar el escrito.</p>";
      mostrar(rp, '<p class="herr-titular">' + tit + "</p>" + resto + "<ul>" + li + '</ul><p><a class="enlace-tema" href="' + WA + encodeURIComponent("Hola, he usado la calculadora de plazos para recurrir frente a la Administración y quería consultar mi caso.") + '" target="_blank" rel="noopener">Comprobar el plazo con el despacho por WhatsApp →</a></p>');
    });
  }

  /* ---------- Prueba de la convivencia marital (art. 101 CC, STS 42/2012 y 453/2018) ---------- */
  // v: {situacion, pacto, tiempo, estancias, publica, estable}
  function convivencia(v) {
    if (v.pacto) return { t: "Antes de nada, hay que leer lo que se pactó.", l: ["Si el convenio dice que la pensión se mantiene aunque haya nueva pareja, se estará a lo pactado.", "La redacción exacta de la cláusula decide si todavía puede pedirse la extinción."] };
    if (v.situacion === "casado") return { t: "Sí: el nuevo matrimonio extingue la pensión.", l: ["Se prueba con el certificado de matrimonio del Registro Civil.", "El Tribunal Supremo señala que produce efecto desde la boda, aunque la demanda sea posterior (STS 453/2018)."] };
    var faltan = [];
    if (v.tiempo !== "largo") faltan.push(v.tiempo === "medio" ? "La duración: la relación del caso que resolvió el Supremo duró año y medio. Con menos tiempo hace falta más prueba de que es estable." : "La duración: una relación de menos de seis meses, o de la que no se sabe cuándo empezó, es difícil de presentar como estable.");
    if (!v.estancias) faltan.push("Las estancias: que vivan en la misma casa o que pasen temporadas y noches de forma continuada en casa del otro.");
    if (!v.publica) faltan.push("La publicidad: que familia, amigos o vecinos los tengan por pareja.");
    if (!v.estable) faltan.push("El proyecto común: gastos, cuentas, viajes o cuidados compartidos, y que la relación sea exclusiva.");
    var fecha = "Si el juez da por probada la convivencia, puede fijar la extinción desde la demanda (STS 453/2018). Pídalo expresamente.";
    if (!faltan.length) return { t: "Hay una base razonable para pedir la extinción.", l: ["Lo que indica se parece al caso en que el Tribunal Supremo extinguió la pensión (STS 42/2012): una relación de año y medio, pública, exclusiva y con estancias continuas en casa del otro.", "Falta lo decisivo: poder probarlo con documentos, testigos o un informe de detective.", fecha] };
    var debil = v.tiempo === "corto" || faltan.length > 2;
    return { t: debil ? "Con esto, la demanda sería débil." : "Hay indicios, pero conviene reforzar la prueba.", l: faltan.map(function (x) { return "<strong>Por acreditar.</strong> " + x; }).concat(debil ? "Si se demanda sin prueba suficiente, el riesgo es perder y pagar las costas." : fecha) };
  }

  var tc = document.getElementById("test-convivencia");
  if (tc) {
    var rc = tc.querySelector(".herr-resultado"), cc = function (c) { return tc.querySelector('[data-c="' + c + '"]'); };
    var verCampos = function () { tc.querySelector("[data-indicios]").hidden = cc("situacion").value !== "pareja"; };
    verCampos();
    tc.addEventListener("change", function () { rc.innerHTML = ""; verCampos(); });
    tc.querySelector("[data-comprobar]").addEventListener("click", function () {
      var s = cc("situacion").value;
      if (!s) return mostrar(rc, "<p>Indique si su ex se ha casado o tiene pareja.</p>", true);
      if (s === "pareja" && !cc("tiempo").value) return mostrar(rc, "<p>Indique cuánto dura la relación.</p>", true);
      medir("test_convivencia_compensatoria");
      var r = convivencia({ situacion: s, pacto: cc("pacto").checked, tiempo: cc("tiempo").value, estancias: cc("estancias").checked, publica: cc("publica").checked, estable: cc("estable").checked });
      mostrar(rc, '<p class="herr-titular">' + r.t + "</p><ul><li>" + r.l.join("</li><li>") + '</li></ul><p>Mientras no haya una resolución que la extinga, siga pagando.</p><p><a class="enlace-tema" href="' + WA + encodeURIComponent("Hola, he hecho el test sobre la pensión compensatoria y la nueva pareja y quería consultar mi caso.") + '" target="_blank" rel="noopener">Consultar este resultado con el despacho por WhatsApp →</a></p>');
    });
  }

  /* ---------- ¿Resolver el contrato o reclamar? (arts. 1124, 1100, 1504 CC) ---------- */
  // fallo: nada | inservible | retraso | impago | leve · esencial: si | no · propio: si | pendiente | no · inmueble: bool
  function resolver(fallo, esencial, propio, inmueble) {
    var l = [], t;
    if (propio === "no") return { t: "Cuidado: quien ha incumplido antes no puede resolver.", l: ["El Tribunal Supremo niega la facultad de resolver a quien incumplió primero sus propias obligaciones (STS 615/2016).", "Antes de enviar nada, conviene comprobar quién incumplió primero y si lo suyo estaba justificado: no pagar porque la otra parte no cumple puede ser legítimo (art. 1100 CC)."] };
    if (esencial === "si") {
      t = "En principio, hay base para resolver el contrato.";
      l.push("El propio contrato trata ese incumplimiento como esencial o permite resolver por él. Hay que leer la cláusula: puede exigir un aviso previo o un plazo para corregir.");
    } else if (fallo === "nada" || fallo === "inservible") {
      t = "En principio, hay base para resolver el contrato.";
      l.push(fallo === "nada" ? "Si la otra parte se niega a cumplir o ya no cabe esperar que lo haga, se frustra el fin del contrato (art. 1124 CC)." : "Entregar algo inservible o distinto de lo pactado equivale a no cumplir. Suele hacer falta un informe pericial que lo acredite.");
      l.push("También puede elegir lo contrario: exigir que cumpla, si todavía es posible y le interesa.");
    } else if (fallo === "leve") {
      t = "Mejor no resolver: reclame la reparación o los daños.";
      l.push("Un defecto menor o accesorio no suele justificar la resolución. Quien resuelve sin causa suficiente puede acabar siendo el incumplidor.");
    } else if (fallo === "retraso") {
      t = "Todavía no: primero, un requerimiento con plazo.";
      l.push("Un retraso solo permite resolver si frustra el fin del contrato o si ya no es razonable seguir esperando.", "Un burofax con un plazo concreto pone a la otra parte en mora (art. 1100 CC) y deja prueba de que tuvo su oportunidad.");
    } else {
      t = "Depende de cuánto se deba: primero, un requerimiento de pago.";
      l.push("El impago de la parte principal del precio puede justificar la resolución; el de una cantidad menor, normalmente no.");
      if (!inmueble) l.push('Si solo quiere cobrar una cantidad determinada y documentada, suele ser más rápido el <a class="enlace-tema" href="/blog/reclamar-deuda-procedimiento-monitorio.html">procedimiento monitorio</a>.');
    }
    if (inmueble && fallo === "impago") l.push("Si vendió un inmueble y el comprador no paga, el burofax no basta para resolver: hace falta un requerimiento judicial o notarial (art. 1504 CC).");
    if (propio === "pendiente") l.push("Deje constancia de que usted está dispuesto a cumplir su parte.");
    l.push("En cualquiera de los casos puede reclamar además los daños que pueda probar.");
    return { t: t, l: l };
  }

  var tr = document.getElementById("test-resolver");
  if (tr) {
    var rr = tr.querySelector(".herr-resultado");
    tr.addEventListener("change", function () { rr.innerHTML = ""; });
    tr.querySelector("[data-comprobar]").addEventListener("click", function () {
      var v = ["fallo", "esencial", "propio", "objeto"].map(function (c) { return tr.querySelector('[data-c="' + c + '"]').value; });
      if (v.indexOf("") > -1) return mostrar(rr, "<p>Responda a las cuatro preguntas para ver el resultado.</p>", true);
      medir("test_resolver_contrato");
      var r = resolver(v[0], v[1], v[2], v[3] === "inmueble");
      mostrar(rr, '<p class="herr-titular">' + r.t + "</p><ul><li>" + r.l.join("</li><li>") + '</li></ul><p><a class="enlace-tema" href="#modelo-burofax">Ver el modelo de burofax</a> · <a class="enlace-tema" href="' + WA + encodeURIComponent("Hola, he hecho el test sobre incumplimiento de contrato y quería consultar mi caso.") + '" target="_blank" rel="noopener">Consultar este resultado por WhatsApp →</a></p>');
    });
  }

  /* ---------- Copiar un modelo ---------- */
  document.querySelectorAll("[data-copiar]").forEach(function (b) {
    b.addEventListener("click", function () {
      var el = document.getElementById(b.getAttribute("data-copiar")), aviso = b.parentNode.querySelector("[role=status]");
      var seleccionar = function () {
        var s = window.getSelection(), g = document.createRange();
        g.selectNodeContents(el); s.removeAllRanges(); s.addRange(g);
        aviso.textContent = "Texto seleccionado: cópielo con su teclado o con el menú.";
      };
      if (!navigator.clipboard) return seleccionar();
      navigator.clipboard.writeText(el.textContent).then(function () { aviso.textContent = "Modelo copiado."; medir(b.getAttribute("data-medir") || "modelo_requerimiento"); }, seleccionar);
    });
  });

  window.__herramientasBlog = { plazo: plazo, calcular: calcular, suspension: suspension, fecha: fecha, vencimiento: vencimiento, convivencia: convivencia, resolver: resolver };
})();
