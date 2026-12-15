/* Herramientas de los artículos del blog. Todo se calcula en el navegador: no se envía ni se guarda ningún dato.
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

  /* ---------- Copiar el modelo de requerimiento ---------- */
  document.querySelectorAll("[data-copiar]").forEach(function (b) {
    b.addEventListener("click", function () {
      var el = document.getElementById(b.getAttribute("data-copiar")), aviso = b.parentNode.querySelector("[role=status]");
      var seleccionar = function () {
        var s = window.getSelection(), g = document.createRange();
        g.selectNodeContents(el); s.removeAllRanges(); s.addRange(g);
        aviso.textContent = "Texto seleccionado: cópielo con su teclado o con el menú.";
      };
      if (!navigator.clipboard) return seleccionar();
      navigator.clipboard.writeText(el.textContent).then(function () { aviso.textContent = "Modelo copiado."; medir("modelo_requerimiento"); }, seleccionar);
    });
  });

  window.__herramientasBlog = { plazo: plazo, calcular: calcular, suspension: suspension, fecha: fecha };
})();
