"""Genera el grafo de jerarquía de clases, el diagrama de módulos y las tablas
de la ontología (Markdown) a partir de ontologia.ttl."""
import sys, rdflib
from rdflib.namespace import RDF, RDFS, OWL, XSD
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch

TTL, OUT = sys.argv[1], sys.argv[2]
g = rdflib.Graph().parse(TTL)
loc = lambda u: str(u).split("#")[-1]
clases = sorted(c for c in g.subjects(RDF.type, OWL.Class) if isinstance(c, rdflib.URIRef))
padre = {c: next((p for p in g.objects(c, RDFS.subClassOf) if p != OWL.Thing), None) for c in clases}
hijos = {}
for c, p in padre.items():
    hijos.setdefault(p, []).append(c)

# ---------- grafo de jerarquía (árbol horizontal) ----------
pos, y = {}, [0]
def colocar(n, d):
    hs = sorted(hijos.get(n, []), key=loc)
    if not hs:
        pos[n] = (d, y[0]); y[0] -= 1
    else:
        for h in hs: colocar(h, d + 1)
        pos[n] = (d, sum(pos[h][1] for h in hs) / len(hs))
for r in sorted(hijos[None], key=loc):
    colocar(r, 1)
pos["Thing"] = (0, sum(pos[r][1] for r in hijos[None]) / len(hijos[None]))
fig, ax = plt.subplots(figsize=(13, 0.42 * (-y[0]) + 1))
dx = 3.3
def caja(x, yy, txt, col):
    ax.add_patch(FancyBboxPatch((x * dx - 1.45, yy - 0.32), 2.9, 0.64, boxstyle="round,pad=0.02",
                                fc=col, ec="#333333", lw=0.8))
    ax.text(x * dx, yy, txt, ha="center", va="center", fontsize=8.5)
cols = ["#e8e8e8", "#cfe2f3", "#d9ead3", "#fff2cc", "#f4cccc"]
for c in clases:
    x, yy = pos[c]
    px, py = pos[padre[c]] if padre[c] else pos["Thing"]
    ax.plot([px * dx + 1.45, x * dx - 1.45], [py, yy], color="#777777", lw=0.8)
caja(*pos["Thing"], "owl:Thing", cols[0])
for c in clases:
    x, yy = pos[c]
    n = sum(1 for _ in g.subjects(RDF.type, c))
    caja(x, yy, loc(c) + (f"  ({n})" if n else ""), cols[min(x, 4)])
ax.set_xlim(-1.6, max(p[0] for p in pos.values()) * dx + 1.6)
ax.set_ylim(y[0] + 0.3, 0.7)
ax.axis("off")
ax.set_title("Jerarquía de clases de la ontología (entre paréntesis, nº de instancias)", fontsize=11)
plt.tight_layout(); plt.savefig(f"{OUT}/jerarquia.png", dpi=170); plt.close()

# ---------- diagrama de módulos ----------
fig, ax = plt.subplots(figsize=(13, 3.2))
mods = [("PREGUNTAS", "Adquisición de datos\n(cribado, enfermedades,\ncondición, disponibilidad)"),
        ("ABSTRACCION", "Abstracción de datos\n(grupo edad, IMC, fragilidad,\nriesgo caídas, condición, nivel)"),
        ("ASOCIACION", "Asociación heurística\n(objetivos y pesos,\nrestricciones, parámetros)"),
        ("REFINAMIENTO", "Refinamiento / construcción\n(filtrado, plantilla semanal,\nhuecos, selección, dosis)"),
        ("SALIDA", "Presentación y\nexplicación\n(programa + justificación)")]
for i, (m, d) in enumerate(mods):
    x = i * 2.6
    ax.add_patch(FancyBboxPatch((x, 0), 2.1, 1.6, boxstyle="round,pad=0.05", fc=cols[1 + i % 4], ec="#333"))
    ax.text(x + 1.05, 1.3, m, ha="center", fontsize=10, weight="bold")
    ax.text(x + 1.05, 0.65, d, ha="center", va="center", fontsize=8)
    if i < 4: ax.annotate("", (x + 2.55, 0.8), (x + 2.2, 0.8), arrowprops=dict(arrowstyle="->", lw=1.5))
ax.add_patch(FancyBboxPatch((2.6, -1.25), 7.3, 0.7, boxstyle="round,pad=0.05", fc="#eeeeee", ec="#333"))
ax.text(6.25, -0.9, "MAIN: plantillas compartidas (perfil, prioridad, restriccion-activa, parametros, candidato, hueco...) + instancias de la ontología",
        ha="center", va="center", fontsize=8)
ax.text(10.75, -0.9, "contraindicación absoluta:\nPREGUNTAS → SALIDA", ha="center", va="center", fontsize=8, color="#990000")
ax.set_xlim(-0.2, 12.9); ax.set_ylim(-1.5, 1.8); ax.axis("off")
plt.tight_layout(); plt.savefig(f"{OUT}/modulos.png", dpi=170); plt.close()

# ---------- tablas ----------
md = []
md.append("| Clase | Superclase | Descripción | Instancias |\n|---|---|---|---|")
for c in clases:
    n = sum(1 for _ in g.subjects(RDF.type, c))
    md.append(f"| {loc(c)} | {loc(padre[c]) if padre[c] else 'Thing'} | {g.value(c, RDFS.comment) or ''} | {n} |")
open(f"{OUT}/tabla_clases.md", "w").write("\n".join(md) + "\n")

def dominio(p):
    d = g.value(p, RDFS.domain)
    if d is None: return ""
    if isinstance(d, rdflib.BNode):
        lst = g.value(d, OWL.unionOf)
        return ", ".join(loc(x) for x in rdflib.collection.Collection(g, lst))
    return loc(d)
md = ["| Propiedad | Tipo | Dominio | Rango | Funcional | Descripción |\n|---|---|---|---|---|---|"]
props = [(p, "objeto") for p in g.subjects(RDF.type, OWL.ObjectProperty)] + \
        [(p, "dato") for p in g.subjects(RDF.type, OWL.DatatypeProperty)]
for p, t in sorted(props, key=lambda x: (dominio(x[0]), x[1] , loc(x[0]))):
    r = g.value(p, RDFS.range)
    f = "sí" if (p, RDF.type, OWL.FunctionalProperty) in g else "no"
    md.append(f"| {loc(p)} | {t} | {dominio(p)} | {loc(r) if r else ''} | {f} | {g.value(p, RDFS.comment) or ''} |")
open(f"{OUT}/tabla_propiedades.md", "w").write("\n".join(md) + "\n")

# instancias de condiciones con su conocimiento
md = ["| Condición | Clase | Obj. prioritario | Restricciones (contraindica) | Recomienda | Borg máx. | Días |\n|---|---|---|---|---|---|---|"]
NS = rdflib.Namespace("http://www.fib.upc.edu/ia/sbc-ejercicio-mayores#")
conds = [s for s, o in g.subject_objects(RDF.type) if isinstance(o, rdflib.URIRef) and
         (o, RDFS.subClassOf, NS.Enfermedad) in g or o == NS.SituacionFuncional]
for c in sorted(set(conds), key=loc):
    cl = loc(next(o for o in g.objects(c, RDF.type) if o != OWL.NamedIndividual))
    v = lambda p: ", ".join(sorted(loc(x) for x in g.objects(c, NS[p])))
    lit = lambda p: str(g.value(c, NS[p]) or "")
    md.append(f"| {g.value(c, NS.nombre)} | {cl} | {v('objetivo_prioritario')} | {v('contraindica')} | {v('recomienda_actividad')} | {lit('borg_maximo')} | {lit('dias_recomendados')} |")
open(f"{OUT}/tabla_condiciones.md", "w").write("\n".join(md) + "\n")
print("ok", len(clases), "clases", len(props), "propiedades", len(set(conds)), "condiciones")
