# -*- coding: utf-8 -*-
"""
Genera la ontología (OWL, formato Turtle compatible con Protégé 5) del SBC
de recomendación de programas de ejercicio para personas mayores.

Uso: python3 generar_ontologia.py salida.ttl
"""
import sys
from rdflib import Graph, Namespace, Literal, URIRef, RDF, RDFS, OWL, XSD

EX = Namespace("http://www.fib.upc.edu/ia/sbc-ejercicio-mayores#")
g = Graph()
g.bind("", EX)
g.bind("owl", OWL)
g.bind("rdfs", RDFS)
g.bind("xsd", XSD)

onto = URIRef("http://www.fib.upc.edu/ia/sbc-ejercicio-mayores")
g.add((onto, RDF.type, OWL.Ontology))
g.add((onto, RDFS.comment, Literal(
    "Ontología del sistema basado en el conocimiento que genera programas semanales de "
    "ejercicio físico para personas de 65 o más años según su edad, su nivel de forma "
    "física y sus enfermedades crónicas.", lang="es")))

# ---------------------------------------------------------------------------
# CLASES
# ---------------------------------------------------------------------------
CLASES = [
    # (nombre, padre, comentario)
    ("ActividadFisica", None, "Cualquier ejercicio o actividad que puede formar parte de una sesión del programa."),
    ("Ejercicio", "ActividadFisica", "Ejercicio físico planificado y estructurado que se describe en las guías de los expertos."),
    ("EjercicioCalentamiento", "Ejercicio", "Ejercicio de movilidad articular suave que inicia la sesión (inicio suave)."),
    ("EjercicioAerobico", "Ejercicio", "Ejercicio de resistencia cardiorrespiratoria que moviliza grandes grupos musculares de forma continuada."),
    ("EjercicioFuerza", "Ejercicio", "Ejercicio de fortalecimiento muscular con el propio peso, pesas o banda elástica."),
    ("EjercicioEquilibrio", "Ejercicio", "Ejercicio lento para mejorar la estabilidad y prevenir caídas."),
    ("EjercicioFlexibilidad", "Ejercicio", "Estiramiento mantenido que aumenta la amplitud de movimiento. Se usa en la vuelta a la calma."),
    ("EjercicioRespiratorio", "Ejercicio", "Ejercicio de control de la respiración, útil en la vuelta a la calma y en enfermedades respiratorias."),
    ("ActividadDeportiva", "ActividadFisica", "Deporte o actividad recreativa indicada para mayores que puede sustituir o complementar a los ejercicios (natación, golf, tai chi...)."),
    ("Condicion", None, "Circunstancia de salud de la persona que modifica la recomendación de ejercicio."),
    ("Enfermedad", "Condicion", "Enfermedad crónica que afecta a la elección de los ejercicios."),
    ("EnfermedadCardiovascular", "Enfermedad", "Enfermedades del corazón y de los vasos sanguíneos."),
    ("EnfermedadRespiratoria", "Enfermedad", "Enfermedades crónicas del aparato respiratorio."),
    ("EnfermedadMetabolica", "Enfermedad", "Alteraciones del metabolismo (glucosa, grasas, peso corporal)."),
    ("EnfermedadMusculoesqueletica", "Enfermedad", "Enfermedades de huesos, articulaciones y músculos."),
    ("EnfermedadNeuropsicologica", "Enfermedad", "Alteraciones del estado de ánimo o de las funciones cognitivas."),
    ("EnfermedadOtra", "Enfermedad", "Otras enfermedades crónicas citadas por las fuentes (renal, urinaria...)."),
    ("SituacionFuncional", "Condicion", "Circunstancia física que no es una enfermedad pero condiciona el ejercicio (caídas previas, movilidad reducida, prótesis, fragilidad)."),
    ("Objetivo", None, "Capacidad física que trabaja un ejercicio: resistencia, fuerza, equilibrio o flexibilidad."),
    ("Restriccion", None, "Característica de riesgo de un ejercicio que puede estar contraindicada por una condición (alto impacto, esfuerzo isométrico...)."),
    ("Material", None, "Elemento necesario para hacer un ejercicio (silla, mancuernas, colchoneta, piscina...)."),
    ("ParteCuerpo", None, "Zona corporal que trabaja un ejercicio. Permite alternar grupos musculares entre días."),
    ("NivelPrograma", None, "Nivel del programa de ejercicio según el tiempo que la persona lleva haciendo ejercicio: inicial, mejora o mantenimiento."),
    ("Persona", None, "Persona mayor de 65 años para la que se genera el programa."),
    ("Programa", None, "Solución del sistema: programa semanal de sesiones adaptado a la persona."),
    ("Sesion", None, "Sesión diaria del programa, con calentamiento, parte principal y vuelta a la calma."),
    ("EjercicioProgramado", None, "Ejercicio o actividad concreta dentro de una sesión, con su dosificación (series, repeticiones, minutos, intensidad)."),
]

for nombre, padre, com in CLASES:
    c = EX[nombre]
    g.add((c, RDF.type, OWL.Class))
    g.add((c, RDFS.comment, Literal(com, lang="es")))
    g.add((c, RDFS.subClassOf, EX[padre] if padre else OWL.Thing))

# ---------------------------------------------------------------------------
# PROPIEDADES
# ---------------------------------------------------------------------------
def objprop(nombre, dominio, rango, com, funcional=False):
    p = EX[nombre]
    g.add((p, RDF.type, OWL.ObjectProperty))
    if funcional:
        g.add((p, RDF.type, OWL.FunctionalProperty))
    g.add((p, RDFS.domain, EX[dominio]))
    g.add((p, RDFS.range, EX[rango]))
    g.add((p, RDFS.comment, Literal(com, lang="es")))

DOMINIOS = {}
def dataprop(nombre, dominio, tipo, com, funcional=True):
    p = EX[nombre]
    g.add((p, RDF.type, OWL.DatatypeProperty))
    if funcional:
        g.add((p, RDF.type, OWL.FunctionalProperty))
    DOMINIOS.setdefault(nombre, []).append(EX[dominio])
    g.add((p, RDFS.range, tipo))
    if (p, RDFS.comment, None) not in g:
        g.add((p, RDFS.comment, Literal(com, lang="es")))

def cerrar_dominios():
    from rdflib import BNode
    from rdflib.collection import Collection
    for nombre, doms in DOMINIOS.items():
        p = EX[nombre]
        if len(doms) == 1:
            g.add((p, RDFS.domain, doms[0]))
        else:
            b = BNode(); lst = BNode()
            Collection(g, lst, doms)
            g.add((b, RDF.type, OWL.Class))
            g.add((b, OWL.unionOf, lst))
            g.add((p, RDFS.domain, b))

S, I, F = XSD.string, XSD.integer, XSD.float

# ActividadFisica
objprop("trabaja_objetivo", "ActividadFisica", "Objetivo", "Capacidades físicas que mejora la actividad.")
objprop("trabaja_parte", "ActividadFisica", "ParteCuerpo", "Zonas del cuerpo que trabaja la actividad.")
objprop("requiere_material", "ActividadFisica", "Material", "Material imprescindible para hacer la actividad.")
objprop("tiene_caracteristica", "ActividadFisica", "Restriccion", "Características de riesgo de la actividad.")
objprop("nivel_minimo", "ActividadFisica", "NivelPrograma", "Nivel de programa a partir del cual se puede proponer la actividad.", True)
dataprop("nombre", "ActividadFisica", S, "Nombre legible.")
dataprop("descripcion", "ActividadFisica", S, "Cómo se realiza la actividad, según las guías.")
dataprop("met", "ActividadFisica", F, "Gasto energético aproximado en METs (Tabla IV de la guía de riesgo cardiovascular).")
dataprop("duracion_bloque", "ActividadFisica", I, "Minutos aproximados que ocupa en la sesión (con sus series o repeticiones).")
dataprop("por_cada_lado", "ActividadFisica", S, "'si' si las repeticiones se hacen con cada brazo o pierna.")
dataprop("fuente", "ActividadFisica", S, "Documento de expertos de donde se ha extraído.")
dataprop("uso_especifico", "ActividadFisica", S, "'si' si es una actividad terapéutica que solo se propone cuando la recomienda alguna condición de la persona.")

# Condicion
objprop("objetivo_prioritario", "Condicion", "Objetivo", "Objetivos que la condición hace imprescindible trabajar (peso alto en la asociación heurística).")
objprop("objetivo_secundario", "Condicion", "Objetivo", "Objetivos que la condición aconseja trabajar (peso medio).")
objprop("contraindica", "Condicion", "Restriccion", "Características de ejercicio que la condición desaconseja.")
objprop("recomienda_actividad", "Condicion", "ActividadFisica", "Actividades especialmente indicadas para la condición.")
dataprop("nombre", "Condicion", S, "Nombre legible.")
dataprop("borg_maximo", "Condicion", I, "Esfuerzo percibido máximo (escala de Borg 6-20) recomendado con esta condición.")
dataprop("dias_recomendados", "Condicion", I, "Número mínimo de días semanales de actividad que aconsejan las guías para esta condición.")
dataprop("ejercicio_intermitente", "Condicion", S, "'si' si el ejercicio aeróbico debe fraccionarse en bloques cortos con descansos.")
dataprop("aerobico_antes_fuerza", "Condicion", S, "'si' si las guías piden hacer el trabajo aeróbico antes que el de fuerza.")
dataprop("deteccion", "Condicion", S, "Cómo la detecta el sistema: 'pregunta' (lista de enfermedades), 'complicacion-diabetes' (pregunta condicionada) o 'abstraccion' (se deduce de otros datos).")
dataprop("precauciones", "Condicion", S, "Precauciones que se deben comunicar a la persona.", funcional=False)

# Objetivo, Restriccion, Material, ParteCuerpo
dataprop("nombre", "Objetivo", S, "Nombre legible.")
dataprop("beneficio", "Objetivo", S, "Para qué sirve trabajar este objetivo.")
dataprop("nombre", "Restriccion", S, "Nombre legible.")
dataprop("descripcion", "Restriccion", S, "Explicación de la característica de riesgo.")
dataprop("nombre", "Material", S, "Nombre legible.")
dataprop("nombre", "ParteCuerpo", S, "Nombre legible.")
dataprop("zona", "ParteCuerpo", S, "superior, inferior, tronco, global o especifica. Sirve para no trabajar la fuerza del mismo grupo dos días seguidos.")

# NivelPrograma
dataprop("nombre", "NivelPrograma", S, "Nombre legible.")
dataprop("orden", "NivelPrograma", I, "1 inicial, 2 mejora, 3 mantenimiento.")
dataprop("dias_base", "NivelPrograma", I, "Días de ejercicio por semana de referencia para el nivel.")
dataprop("duracion_base", "NivelPrograma", I, "Minutos por sesión de referencia para el nivel.")
dataprop("series", "NivelPrograma", I, "Series por ejercicio de fuerza.")
dataprop("repeticiones_min", "NivelPrograma", I, "Repeticiones mínimas por serie de fuerza.")
dataprop("repeticiones_max", "NivelPrograma", I, "Repeticiones máximas por serie de fuerza.")
dataprop("borg_min", "NivelPrograma", I, "Esfuerzo percibido mínimo en la parte principal (Borg 6-20).")
dataprop("borg_max", "NivelPrograma", I, "Esfuerzo percibido máximo en la parte principal (Borg 6-20).")
dataprop("porcentaje_fc_min", "NivelPrograma", I, "Porcentaje mínimo de la frecuencia cardiaca máxima.")
dataprop("porcentaje_fc_max", "NivelPrograma", I, "Porcentaje máximo de la frecuencia cardiaca máxima.")
dataprop("segundos_estiramiento", "NivelPrograma", I, "Segundos que se mantiene cada estiramiento.")

# Persona
dataprop("nombre", "Persona", S, "Nombre.")
dataprop("edad", "Persona", I, "Edad en años.")
dataprop("sexo", "Persona", S, "hombre o mujer.")
dataprop("peso", "Persona", F, "Peso en kg.")
dataprop("altura", "Persona", I, "Altura en cm.")
dataprop("imc", "Persona", F, "Índice de masa corporal calculado.")
dataprop("caidas_ultimo_anyo", "Persona", I, "Número de caídas en los últimos 12 meses.")
dataprop("movilidad", "Persona", S, "independiente, limitada o muy-limitada.")
dataprop("dias_activos", "Persona", I, "Días por semana con al menos 30 minutos de actividad física.")
dataprop("tiempo_ejercicio", "Persona", S, "Tiempo que lleva haciendo ejercicio regular: nunca, menos-6-meses o mas-6-meses.")
dataprop("borg_esfuerzo_test", "Persona", I, "Esfuerzo percibido (Borg 6-20) tras subir dos pisos o caminar 10 minutos rápido.")
dataprop("dias_disponibles", "Persona", I, "Días por semana que puede dedicar (3-7).")
dataprop("minutos_disponibles", "Persona", I, "Minutos máximos por sesión (30-90).")
objprop("padece", "Persona", "Condicion", "Enfermedades y situaciones funcionales de la persona.")
objprop("dispone_material", "Persona", "Material", "Material que la persona tiene a su alcance.")
objprop("prefiere_actividad", "Persona", "ActividadFisica", "Actividades que le gustan.")
objprop("tiene_nivel", "Persona", "NivelPrograma", "Nivel de programa asignado por el sistema.", True)

# Programa / Sesion / EjercicioProgramado
objprop("programa_de", "Programa", "Persona", "Persona a la que va dirigido.", True)
objprop("tiene_sesion", "Programa", "Sesion", "Sesiones del programa semanal.")
objprop("nivel_programa", "Programa", "NivelPrograma", "Nivel del programa.", True)
dataprop("dias_semana", "Programa", I, "Número de sesiones semanales.")
dataprop("duracion_sesion", "Programa", I, "Duración objetivo de cada sesión en minutos.")
dataprop("fc_maxima", "Programa", I, "Frecuencia cardiaca máxima estimada (Tanaka: 208 - 0,7·edad).")
dataprop("fc_objetivo_min", "Programa", I, "Límite inferior de la frecuencia cardiaca de entrenamiento.")
dataprop("fc_objetivo_max", "Programa", I, "Límite superior de la frecuencia cardiaca de entrenamiento.")
dataprop("borg_objetivo_min", "Programa", I, "Esfuerzo percibido mínimo en la parte principal.")
dataprop("borg_objetivo_max", "Programa", I, "Esfuerzo percibido máximo en la parte principal.")
dataprop("justificacion", "Programa", S, "Explicaciones de las decisiones tomadas.", funcional=False)
dataprop("numero_dia", "Sesion", I, "Orden de la sesión en la semana.")
dataprop("dia_semana", "Sesion", S, "Día de la semana (lunes...domingo).")
dataprop("enfoque", "Sesion", S, "Tipo de sesión: A (fuerza tren inferior), B (fuerza tren superior y tronco) o C (equilibrio, flexibilidad y actividad).")
dataprop("duracion_total", "Sesion", I, "Minutos totales de la sesión.")
objprop("tiene_ejercicio", "Sesion", "EjercicioProgramado", "Ejercicios de la sesión, ordenados.")
objprop("actividad", "EjercicioProgramado", "ActividadFisica", "Ejercicio o actividad del catálogo.", True)
dataprop("fase", "EjercicioProgramado", S, "calentamiento, principal o vuelta-calma.")
dataprop("orden_en_sesion", "EjercicioProgramado", I, "Posición dentro de la sesión.")
dataprop("series_prog", "EjercicioProgramado", I, "Series (0 si es por tiempo).")
dataprop("repeticiones_prog", "EjercicioProgramado", S, "Repeticiones o segundos por serie.")
dataprop("minutos_prog", "EjercicioProgramado", I, "Minutos asignados.")
dataprop("intensidad_prog", "EjercicioProgramado", S, "Indicación de intensidad (Borg, frecuencia cardiaca o carga).")

cerrar_dominios()

# ---------------------------------------------------------------------------
# INSTANCIAS
# ---------------------------------------------------------------------------
def ind(_id, clase, **props):
    s = EX[_id]
    g.add((s, RDF.type, OWL.NamedIndividual))
    g.add((s, RDF.type, EX[clase]))
    for k, v in props.items():
        vals = v if isinstance(v, list) else [v]
        for x in vals:
            if isinstance(x, URIRef):
                g.add((s, EX[k], x))
            elif isinstance(x, bool):
                raise ValueError
            elif isinstance(x, int):
                g.add((s, EX[k], Literal(x, datatype=XSD.integer)))
            elif isinstance(x, float):
                g.add((s, EX[k], Literal(x, datatype=XSD.float)))
            else:
                g.add((s, EX[k], Literal(x, datatype=XSD.string)))
    return s

R = lambda *names: [EX[n] for n in names]

# Objetivos
ind("Resistencia", "Objetivo", nombre="Resistencia",
    beneficio="Mejora la función cardiovascular y respiratoria, baja la tensión arterial, la glucosa y el colesterol.")
ind("Fuerza", "Objetivo", nombre="Fuerza",
    beneficio="Frena la pérdida de masa muscular, mantiene la autonomía, previene osteoporosis y caídas.")
ind("Equilibrio", "Objetivo", nombre="Equilibrio",
    beneficio="Mejora la estabilidad y la marcha; reduce las caídas y las fracturas.")
ind("Flexibilidad", "Objetivo", nombre="Flexibilidad",
    beneficio="Mantiene la amplitud de movimiento necesaria para las actividades de la vida diaria.")

# Niveles (Guía riesgo CV: fases inicial, mejora, mantenimiento; SEGG y 'Ejercicio físico es salud')
ind("Inicial", "NivelPrograma", nombre="Inicial", orden=1, dias_base=3, duracion_base=35, series=1,
    repeticiones_min=8, repeticiones_max=10, borg_min=10, borg_max=12, porcentaje_fc_min=50,
    porcentaje_fc_max=60, segundos_estiramiento=15)
ind("Mejora", "NivelPrograma", nombre="Mejora", orden=2, dias_base=4, duracion_base=50, series=2,
    repeticiones_min=10, repeticiones_max=12, borg_min=12, borg_max=13, porcentaje_fc_min=60,
    porcentaje_fc_max=70, segundos_estiramiento=20)
ind("Mantenimiento", "NivelPrograma", nombre="Mantenimiento", orden=3, dias_base=5, duracion_base=60, series=3,
    repeticiones_min=10, repeticiones_max=15, borg_min=12, borg_max=14, porcentaje_fc_min=65,
    porcentaje_fc_max=80, segundos_estiramiento=30)

# Partes del cuerpo
for n, nom, z in [("Cuello", "Cuello", "superior"), ("Hombros", "Hombros", "superior"),
                  ("Brazos", "Brazos", "superior"), ("Pecho", "Pecho", "superior"),
                  ("Espalda", "Espalda", "tronco"), ("Abdomen", "Abdomen", "tronco"),
                  ("SueloPelvico", "Suelo pélvico", "especifica"), ("Cadera", "Cadera y glúteos", "inferior"),
                  ("Piernas", "Piernas", "inferior"), ("Tobillos", "Tobillos y pies", "inferior"),
                  ("CuerpoCompleto", "Cuerpo completo", "global")]:
    ind(n, "ParteCuerpo", nombre=nom, zona=z)

# Material
for n, nom in [("Silla", "Silla o mesa estable"), ("Mancuernas", "Mancuernas o botellas de agua/arena"),
               ("BandaElastica", "Banda elástica"), ("Colchoneta", "Colchoneta"),
               ("Toalla", "Toalla"), ("PesasTobillo", "Pesas de tobillo"),
               ("BicicletaEstatica", "Bicicleta estática"), ("Piscina", "Acceso a piscina"),
               ("Escaleras", "Escaleras"), ("PalosGolf", "Equipo y campo de golf"),
               ("Bicicleta", "Bicicleta de exterior")]:
    ind(n, "Material", nombre=nom)

# Restricciones (características de riesgo de los ejercicios)
RESTR = [
    ("AltoImpacto", "Alto impacto", "Carrera, saltos o golpes repetidos sobre las articulaciones."),
    ("CargaArticular", "Carga articular", "Carga elevada sobre rodillas y caderas (escaleras, sentadillas)."),
    ("AltaIntensidad", "Alta intensidad", "Esfuerzo vigoroso (más de 6 METs) o actitud competitiva."),
    ("EsfuerzoIsometrico", "Esfuerzo isométrico", "Contracción mantenida o con apnea (maniobra de Valsalva) que eleva la tensión arterial."),
    ("CabezaBaja", "Cabeza baja", "Posturas con la cabeza por debajo del corazón."),
    ("EnSuelo", "En el suelo", "Obliga a tumbarse y levantarse del suelo."),
    ("FlexionTronco", "Flexión de tronco", "Flexión anterior de la columna con carga (abdominales)."),
    ("TorsionTronco", "Torsión de tronco", "Rotación amplia o brusca de la columna."),
    ("FlexionCaderaProfunda", "Flexión profunda de cadera", "Doblar la cadera más de 90 grados."),
    ("RotacionCadera", "Rotación o cruce de cadera", "Cruzar las piernas o rotar la cadera hacia dentro."),
    ("ApoyoMonopodal", "Apoyo sobre una pierna", "Mantenerse sobre una sola pierna, aunque sea con apoyo de las manos."),
    ("EquilibrioAvanzado", "Equilibrio avanzado", "Ejercicio de equilibrio sin sujeción o con los ojos cerrados."),
    ("MarchaProlongada", "Marcha prolongada", "Caminar de forma autónoma más de 20 minutos seguidos."),
    ("RiesgoCaida", "Riesgo de caída", "Actividad con riesgo propio de caída (bicicleta de exterior, terreno irregular)."),
]
for n, nom, d in RESTR:
    ind(n, "Restriccion", nombre=nom, descripcion=d)

CM = "Guía Caja Madrid / SEGG"
ML = "Guía HRU Málaga (cardiopatía)"
AM = "Ayuntamiento de Madrid"
ES = "Ejercicio físico es salud"
RC = "Guía riesgo cardiovascular SEH-LELHA"
SC = "Sentido común (validado con el experto simulado)"

# ----- Calentamiento -----
CAL = [
    ("MarchaSuave", "Marcha suave en el sitio o paseo lento", "Caminar despacio o marcar el paso en el sitio aumentando poco a poco el ritmo.", ["Piernas", "CuerpoCompleto"], [], [], "Inicial", 2.0, 3, "no", RC),
    ("LateralizacionCuello", "Lateralización de cuello", "Con los hombros relajados, acercar la oreja al hombro, volver al centro y repetir al otro lado.", ["Cuello"], [], [], "Inicial", 1.5, 1, "no", ML),
    ("DiagonalCuello", "Diagonal de cuello", "Llevar la mirada arriba a la derecha y después abajo a la izquierda; repetir en sentido contrario.", ["Cuello"], [], [], "Inicial", 1.5, 1, "no", ML),
    ("FlexionHombrosCalentamiento", "Flexión de hombros", "Cruzar las manos sobre la cabeza y extender los codos llevando las palmas hacia el techo.", ["Hombros"], [], [], "Inicial", 1.5, 1, "no", ML),
    ("ExtensionHombros", "Extensión de hombros", "Entrelazar las manos detrás del cuerpo con los brazos extendidos y separarlas de la espalda.", ["Hombros"], [], [], "Inicial", 1.5, 1, "no", ML),
    ("RotadoresHombro", "Rotadores de hombro", "Un brazo por arriba y otro por abajo para unir las manos a la espalda (con una toalla o pica si no se llega).", ["Hombros"], [], [], "Inicial", 1.5, 1, "si", ML),
    ("CrucesBrazos", "Cruces de brazos", "Cruzar los brazos delante del cuerpo y subirlos descruzándolos; bajar cruzando.", ["Brazos", "Hombros"], [], [], "Inicial", 1.5, 1, "no", ML),
    ("LateralizacionTronco", "Lateralización de tronco", "Inclinar el tronco a un lado cogiendo aire y volver al centro echándolo.", ["Espalda"], [], [], "Inicial", 1.5, 1, "si", ML),
    ("GirosCintura", "Giros de cintura", "Con las manos en la cintura, hacer círculos amplios con la cadera alternando el sentido.", ["Espalda", "Cadera"], [], ["TorsionTronco"], "Inicial", 1.5, 1, "no", ML),
    ("RotacionesCadera", "Rotaciones de cadera", "Tocar con una mano el tobillo contrario, alternando ambos lados.", ["Cadera", "Espalda"], [], ["FlexionTronco", "FlexionCaderaProfunda"], "Mejora", 2.0, 1, "no", ML),
    ("MovilidadTobillos", "Movilidad de tobillos sentado", "Sentado, flexionar y extender los tobillos y hacer círculos con los pies.", ["Tobillos"], ["Silla"], [], "Inicial", 1.0, 1, "no", ML),
    ("ElevacionTalones", "Elevación de talones", "De pie, con los pies alineados con la cadera, subir y bajar los talones despacio.", ["Tobillos", "Piernas"], [], [], "Inicial", 1.5, 1, "no", ML),
]
for (n, nom, d, partes, mat, car, niv, met, dur, lado, fte) in CAL:
    ind(n, "EjercicioCalentamiento", nombre=nom, descripcion=d, trabaja_objetivo=R("Flexibilidad"),
        trabaja_parte=R(*partes), requiere_material=R(*mat), tiene_caracteristica=R(*car),
        nivel_minimo=EX[niv], met=met, duracion_bloque=dur, por_cada_lado=lado, fuente=fte)

# ----- Aeróbicos -----
AER = [
    ("PaseoCorto", "Paseos cortos con ayuda", "Varios paseos cortos al día con bastón, andador o acompañante, sin llegar a cansarse.", ["Resistencia", "Equilibrio"], ["Piernas"], [], [], "Inicial", 2.0, 10, AM),
    ("CaminarRitmo", "Caminar a paso ligero", "Caminar con la espalda recta y la cabeza alineada a un ritmo que permita hablar. Actividad aeróbica más accesible y de menor riesgo.", ["Resistencia"], ["Piernas", "CuerpoCompleto"], [], ["MarchaProlongada"], "Inicial", 3.5, 20, CM),
    ("CaminarIntervalos", "Caminar en bloques de 8-10 minutos", "Caminar a ritmo moderado en 2-3 bloques de 8-10 minutos con 2-3 minutos de descanso entre ellos.", ["Resistencia"], ["Piernas"], [], [], "Inicial", 3.0, 20, ES),
    ("BicicletaEstaticaEj", "Bicicleta estática", "Pedalear a ritmo propio con resistencia baja. Alternativa sin impacto y sin riesgo de caída.", ["Resistencia"], ["Piernas"], ["BicicletaEstatica"], [], "Inicial", 3.5, 15, CM),
    ("SubirEscaleras", "Subir y bajar escaleras", "Subir y bajar un tramo de escaleras con moderación, agarrado a la barandilla.", ["Resistencia", "Fuerza"], ["Piernas"], ["Escaleras"], ["CargaArticular"], "Mejora", 4.5, 10, CM),
    ("MarchaDirecciones", "Caminar en distintas direcciones y ritmos", "Bloques de marcha hacia delante, de lado y hacia atrás cambiando el ritmo, en un espacio sin obstáculos.", ["Resistencia", "Equilibrio"], ["Piernas"], [], [], "Mejora", 3.0, 10, ES),
]
for (n, nom, d, obj, partes, mat, car, niv, met, dur, fte) in AER:
    ind(n, "EjercicioAerobico", nombre=nom, descripcion=d, trabaja_objetivo=R(*obj), trabaja_parte=R(*partes),
        requiere_material=R(*mat), tiene_caracteristica=R(*car), nivel_minimo=EX[niv], met=met,
        duracion_bloque=dur, por_cada_lado="no", fuente=fte)

# ----- Fuerza -----
FUE = [
    ("LevantarseSilla", "Levantarse y sentarse de una silla", "Sentado en una silla sin brazos, levantarse despacio usando las manos si hace falta y volver a sentarse.", ["Fuerza", "Equilibrio"], ["Piernas", "Cadera"], ["Silla"], [], "Inicial", "no", CM),
    ("FlexionPlantar", "Flexión plantar (ponerse de puntillas)", "De pie, agarrado al respaldo de una silla, ponerse de puntillas, mantener 3 segundos y bajar despacio.", ["Fuerza", "Equilibrio"], ["Tobillos", "Piernas"], ["Silla"], [], "Inicial", "no", CM),
    ("FlexionRodilla", "Flexión de rodilla de pie", "Agarrado a una silla, doblar la rodilla llevando el talón hacia el glúteo sin mover el muslo.", ["Fuerza", "Equilibrio"], ["Piernas"], ["Silla"], ["ApoyoMonopodal"], "Inicial", "si", CM),
    ("ExtensionRodilla", "Extensión de rodilla sentado", "Sentado, extender una pierna hasta dejarla paralela al suelo, flexionar el pie hacia la cabeza y bajar despacio.", ["Fuerza"], ["Piernas"], ["Silla"], [], "Inicial", "si", CM),
    ("ExtensionCadera", "Extensión de cadera", "Inclinado unos 45º sobre una mesa o silla, elevar la pierna estirada hacia atrás y bajar despacio.", ["Fuerza", "Equilibrio"], ["Cadera"], ["Silla"], ["ApoyoMonopodal"], "Inicial", "si", CM),
    ("FlexionCaderaPie", "Flexión de cadera de pie", "Agarrado a una silla, elevar la rodilla hacia el pecho sin doblar la cintura.", ["Fuerza", "Equilibrio"], ["Cadera"], ["Silla"], ["ApoyoMonopodal", "FlexionCaderaProfunda"], "Inicial", "si", CM),
    ("ElevacionLateralPierna", "Elevación lateral de pierna", "Agarrado a una silla, separar la pierna estirada hacia el lado 15-20 cm y bajar despacio.", ["Fuerza", "Equilibrio"], ["Cadera"], ["Silla"], ["ApoyoMonopodal"], "Inicial", "si", CM),
    ("SentadillaParcial", "Sentadilla parcial", "De pie con las piernas a la anchura de la cadera, flexionar como para sentarse y volver a subir.", ["Fuerza"], ["Piernas", "Cadera"], [], ["CargaArticular"], "Mejora", "no", ML),
    ("LevantarseSillaRapido", "Levantarse de la silla con rapidez (potencia)", "Levantarse de la silla lo más rápido posible con control y sentarse despacio.", ["Fuerza"], ["Piernas", "Cadera"], ["Silla"], [], "Mantenimiento", "no", ES),
    ("ElevacionLateralBrazos", "Elevación lateral de brazos (deltoides)", "Con una pesa en cada mano, subir los brazos estirados hasta la altura de los hombros y bajar.", ["Fuerza"], ["Hombros"], ["Mancuernas"], [], "Inicial", "no", ML),
    ("FlexionBiceps", "Flexión de bíceps", "Sentado o de pie, con una pesa en cada mano, doblar los codos llevando las manos hacia los hombros.", ["Fuerza"], ["Brazos"], ["Mancuernas"], [], "Inicial", "no", CM),
    ("ExtensionTriceps", "Extensión de tríceps", "Con la pesa sobre la cabeza, bajarla detrás de la nuca doblando el codo y volver a estirar.", ["Fuerza"], ["Brazos"], ["Mancuernas"], [], "Mejora", "si", CM),
    ("AperturasPectoral", "Aperturas de pectoral", "Brazos a la altura de los hombros con los codos doblados; juntar las pesas por delante y separar.", ["Fuerza"], ["Pecho", "Hombros"], ["Mancuernas"], [], "Inicial", "no", ML),
    ("TrapeciosCandelabro", "Brazos en candelabro (trapecios)", "Con los brazos en candelabro, juntarlos por delante de la cara y llevarlos atrás sin pasar la línea de los hombros.", ["Fuerza"], ["Hombros", "Espalda"], ["Mancuernas"], [], "Inicial", "no", ML),
    ("RemoBanda", "Remo con banda elástica", "Sentado, con la banda sujeta delante, tirar de ella llevando los codos atrás y juntando las escápulas.", ["Fuerza"], ["Espalda", "Brazos"], ["BandaElastica", "Silla"], [], "Inicial", "no", CM),
    ("FlexionesPared", "Flexiones contra la pared", "De pie frente a la pared, apoyar las manos a la altura del pecho y doblar los codos acercando el cuerpo.", ["Fuerza"], ["Pecho", "Brazos"], [], [], "Inicial", "no", SC),
    ("Puente", "Puente de glúteos", "Tumbado boca arriba con las rodillas dobladas, subir la cadera separando los glúteos del suelo y bajar.", ["Fuerza"], ["Cadera", "Espalda"], ["Colchoneta"], ["EnSuelo"], "Inicial", "no", ML),
    ("AbdominalesHombros", "Abdominales (despegar hombros)", "Tumbado, despegar los hombros de la colchoneta echando aire, sin tirar del cuello, y volver.", ["Fuerza"], ["Abdomen"], ["Colchoneta"], ["EnSuelo", "FlexionTronco"], "Mejora", "no", ML),
    ("AbdominalesOblicuos", "Abdominales oblicuos", "Tumbado con los hombros despegados, inclinarse para tocar el tobillo del mismo lado, alternando.", ["Fuerza"], ["Abdomen"], ["Colchoneta"], ["EnSuelo", "FlexionTronco", "TorsionTronco"], "Mejora", "no", ML),
    ("PedaleoTumbado", "Flexo-extensión alterna de piernas tumbado", "Tumbado, flexionar y extender las piernas de forma alterna y coordinada sin contener la respiración.", ["Fuerza"], ["Abdomen", "Piernas"], ["Colchoneta"], ["EnSuelo"], "Inicial", "no", ML),
    ("FondosSilla", "Empuje desde los brazos de la silla", "Sentado en una silla con brazos, agarrarse a ellos y empujar hasta despegar el cuerpo del asiento; mantener 1 s y bajar despacio inspirando.", ["Fuerza"], ["Brazos", "Hombros"], ["Silla"], [], "Inicial", "no", CM),
    ("IncorporacionSemiechado", "Incorporación desde semi-echado", "Sentado al borde de la silla con un cojín en el respaldo, recostarse y levantar la parte superior del cuerpo sin ayudarse de las manos, con la espalda recta.", ["Fuerza"], ["Abdomen"], ["Silla"], ["FlexionTronco"], "Inicial", "no", CM),
    ("Kegel", "Ejercicios de suelo pélvico (Kegel)", "Contraer los músculos del suelo pélvico 5 segundos y relajarlos otros 5, sentado o tumbado.", ["Fuerza"], ["SueloPelvico"], [], [], "Inicial", "no", CM),
]
for (n, nom, d, obj, partes, mat, car, niv, lado, fte) in FUE:
    ind(n, "EjercicioFuerza", nombre=nom, descripcion=d, trabaja_objetivo=R(*obj), trabaja_parte=R(*partes),
        requiere_material=R(*mat), tiene_caracteristica=R(*car), nivel_minimo=EX[niv], met=3.0,
        duracion_bloque=4, por_cada_lado=lado, fuente=fte)

# ----- Equilibrio -----
EQU = [
    ("TransferenciaPeso", "Transferencias de peso", "De pie junto a una silla, pasar el peso del cuerpo de una pierna a otra despacio.", ["Piernas"], ["Silla"], [], "Inicial", "no", ES),
    ("PosicionSemitandem", "Posición tándem y semitándem", "Con apoyo en la silla, colocar un pie delante del otro (medio pie o talón con punta) y mantener la posición.", ["Piernas", "Tobillos"], ["Silla"], [], "Inicial", "no", ES),
    ("PataCojaApoyo", "Apoyo sobre un pie con sujeción", "Agarrado a una silla, mantenerse sobre una pierna y después sobre la otra.", ["Piernas", "Tobillos"], ["Silla"], ["ApoyoMonopodal"], "Inicial", "si", CM),
    ("CaminarLinea", "Caminar en línea recta talón-punta", "Caminar sobre una línea juntando el talón del pie de delante con los dedos del de atrás, cerca de una pared.", ["Piernas", "Tobillos"], [], [], "Mejora", "no", CM),
    ("LevantarseSinManos", "Levantarse de la silla sin usar las manos", "Levantarse y sentarse en una silla con los brazos cruzados sobre el pecho.", ["Piernas", "Cadera"], ["Silla"], [], "Mejora", "no", CM),
    ("FlexionPlantarSinApoyo", "Flexión plantar sin sujeción", "Ponerse de puntillas sin agarrarse (con la silla cerca por seguridad).", ["Tobillos"], ["Silla"], ["EquilibrioAvanzado"], "Mejora", "no", CM),
    ("PataCojaSinApoyo", "Apoyo sobre un pie sin sujeción", "Mantenerse sobre una pierna sin agarrarse; como progresión, con los ojos cerrados y alguien cerca.", ["Piernas", "Tobillos"], [], ["ApoyoMonopodal", "EquilibrioAvanzado"], "Mantenimiento", "si", CM),
    ("DesplazamientosLastre", "Desplazamientos multidireccionales con peso", "Desplazarse hacia delante, atrás y a los lados llevando un peso ligero (2-4 kg).", ["Piernas", "CuerpoCompleto"], ["Mancuernas"], ["EquilibrioAvanzado"], "Mantenimiento", "no", ES),
]
for (n, nom, d, partes, mat, car, niv, lado, fte) in EQU:
    ind(n, "EjercicioEquilibrio", nombre=nom, descripcion=d, trabaja_objetivo=R("Equilibrio") + (R("Fuerza") if n in ("LevantarseSinManos",) else []),
        trabaja_parte=R(*partes), requiere_material=R(*mat), tiene_caracteristica=R(*car), nivel_minimo=EX[niv],
        met=2.0, duracion_bloque=3, por_cada_lado=lado, fuente=fte)

# ----- Flexibilidad -----
FLE = [
    ("EstiramientoIsquiosSilla", "Estiramiento de isquiotibiales de pie", "Detrás de una silla, agarrado al respaldo, inclinar el cuerpo flexionando las caderas con la espalda recta.", ["Piernas"], ["Silla"], [], "Inicial", "no", CM),
    ("EstiramientoIsquiosBanco", "Estiramiento de isquiotibiales en banco", "Sentado de lado en un banco con una pierna estirada encima, inclinarse hacia delante desde la cadera.", ["Piernas"], [], ["FlexionCaderaProfunda"], "Mejora", "si", CM),
    ("EstiramientoPantorrillas", "Estiramiento de pantorrillas", "Con las manos en la pared, adelantar una pierna y dejar la otra atrás con el talón apoyado.", ["Piernas", "Tobillos"], [], [], "Inicial", "si", CM),
    ("EstiramientoTobillos", "Estiramiento de tobillos", "Sentado y reclinado, estirar las piernas y llevar los dedos de los pies hacia uno mismo y después hacia fuera.", ["Tobillos"], ["Silla"], [], "Inicial", "no", CM),
    ("EstiramientoTricepsToalla", "Estiramiento de tríceps con toalla", "Sujetar una toalla por detrás de la espalda con una mano arriba y otra abajo y acercar las manos.", ["Brazos", "Hombros"], ["Toalla"], [], "Inicial", "si", CM),
    ("EstiramientoMunecas", "Estiramiento de muñecas", "Manos juntas en posición de oración; subir los codos hasta que los antebrazos queden paralelos al suelo.", ["Brazos"], [], [], "Inicial", "no", CM),
    ("EstiramientoPectoral", "Estiramiento de pectorales", "Con las manos entrelazadas en la nuca, abrir y cerrar los codos.", ["Pecho", "Hombros"], [], [], "Inicial", "no", ML),
    ("RotacionHombrosSuelo", "Rotación de hombros tumbado", "Tumbado con los codos doblados en ángulo recto, girar los brazos hacia la cabeza y hacia la cadera.", ["Hombros"], ["Colchoneta"], ["EnSuelo"], "Mejora", "no", CM),
    ("EstiramientoCuadricepsPie", "Estiramiento de cuádriceps de pie", "Apoyado en una silla, coger el pie y llevar el talón hacia el glúteo.", ["Piernas"], ["Silla"], ["ApoyoMonopodal"], "Mejora", "si", ML),
    ("EstiramientoCuadricepsTumbado", "Estiramiento de cuádriceps tumbado de lado", "Tumbado de lado, llevar el talón de la pierna de arriba al glúteo (con toalla si no se llega).", ["Piernas"], ["Colchoneta"], ["EnSuelo"], "Inicial", "si", CM),
    ("RotacionDobleCadera", "Rotación doble de cadera", "Boca arriba con las rodillas dobladas y juntas, dejarlas caer hacia un lado y después al otro.", ["Cadera", "Espalda"], ["Colchoneta"], ["EnSuelo", "RotacionCadera"], "Mejora", "no", CM),
    ("EstiramientoLateralSentado", "Estiramiento lateral sentado", "Sentado con la espalda recta, subir un brazo por encima de la cabeza e inclinarse suavemente hacia el lado contrario.", ["Espalda", "Hombros"], ["Silla"], [], "Inicial", "si", SC),
]
for (n, nom, d, partes, mat, car, niv, lado, fte) in FLE:
    ind(n, "EjercicioFlexibilidad", nombre=nom, descripcion=d, trabaja_objetivo=R("Flexibilidad"),
        trabaja_parte=R(*partes), requiere_material=R(*mat), tiene_caracteristica=R(*car), nivel_minimo=EX[niv],
        met=1.5, duracion_bloque=2, por_cada_lado=lado, fuente=fte)

# ----- Respiratorios -----
ind("RespiracionDiafragmatica", "EjercicioRespiratorio", nombre="Respiración diafragmática",
    descripcion="Sentado, coger aire por la nariz hinchando el abdomen y soltarlo despacio por la boca con los labios fruncidos.",
    trabaja_objetivo=R("Resistencia"), trabaja_parte=R("Abdomen"), requiere_material=R("Silla"),
    nivel_minimo=EX["Inicial"], met=1.0, duracion_bloque=2, por_cada_lado="no", fuente=SC)
ind("RespiracionBrazos", "EjercicioRespiratorio", nombre="Respiración con elevación de brazos",
    descripcion="Subir los brazos cogiendo aire y bajarlos soltándolo despacio, coordinando el movimiento con la respiración.",
    trabaja_objetivo=R("Resistencia", "Flexibilidad"), trabaja_parte=R("Hombros", "Pecho"),
    nivel_minimo=EX["Inicial"], met=1.5, duracion_bloque=2, por_cada_lado="no", fuente=ML)

# ----- Actividades deportivas -----
DEP = [
    ("Natacion", "Natación suave", "Nadar a ritmo suave. El agua descarga las articulaciones; muy indicada en artrosis.", ["Resistencia", "Fuerza", "Flexibilidad"], ["CuerpoCompleto"], ["Piscina"], [], "Inicial", 4.5, 30, CM),
    ("Aquagym", "Aquagym", "Ejercicios aeróbicos guiados dentro del agua, con menor impacto articular.", ["Resistencia", "Flexibilidad"], ["CuerpoCompleto"], ["Piscina"], [], "Inicial", 4.0, 30, RC),
    ("TaiChi", "Tai chi", "Gimnasia suave que combina resistencia y equilibrio; eficaz para reducir las caídas.", ["Equilibrio", "Flexibilidad", "Resistencia"], ["CuerpoCompleto"], [], [], "Inicial", 3.0, 25, CM),
    ("BaileAdaptado", "Baile o aeróbic adaptado", "Moverse al compás de música de ritmo moderado; mejora coordinación, memoria y capacidad cardiovascular.", ["Resistencia", "Equilibrio"], ["CuerpoCompleto"], [], [], "Mejora", 4.5, 25, CM),
    ("Petanca", "Petanca", "Deporte suave y social adecuado para mayores con limitaciones leves.", ["Equilibrio"], ["Brazos", "CuerpoCompleto"], [], [], "Inicial", 2.5, 25, AM),
    ("Golf", "Golf", "Deporte adecuado si hay buena movilidad de hombros y cadera; caminar entre hoyos añade trabajo aeróbico.", ["Resistencia", "Flexibilidad"], ["CuerpoCompleto"], ["PalosGolf"], ["TorsionTronco", "MarchaProlongada"], "Mejora", 4.5, 40, CM),
    ("Senderismo", "Senderismo", "Caminar por el campo a ritmo moderado y en grupo.", ["Resistencia", "Fuerza"], ["Piernas"], [], ["MarchaProlongada", "RiesgoCaida"], "Mantenimiento", 5.0, 40, CM),
    ("CiclismoExterior", "Ciclismo", "Paseo en bicicleta a intensidad ligera-moderada, sin impacto articular.", ["Resistencia"], ["Piernas"], ["Bicicleta"], ["RiesgoCaida"], "Mejora", 5.0, 30, CM),
    ("TenisDobles", "Tenis (dobles)", "Tenis por parejas controlando la intensidad del juego.", ["Resistencia"], ["CuerpoCompleto"], [], ["AltaIntensidad", "AltoImpacto"], "Mantenimiento", 5.0, 40, CM),
    ("FootingSuave", "Footing suave", "Carrera suave; requiere entrenamiento previo, buen calzado y terreno adecuado.", ["Resistencia"], ["Piernas"], [], ["AltoImpacto", "AltaIntensidad"], "Mantenimiento", 7.0, 25, CM),
    ("YogaSuave", "Yoga o pilates suave", "Posturas y estiramientos guiados con control de la respiración.", ["Flexibilidad", "Equilibrio", "Fuerza"], ["CuerpoCompleto"], ["Colchoneta"], ["EnSuelo", "CabezaBaja"], "Mejora", 2.5, 30, ES),
]
for (n, nom, d, obj, partes, mat, car, niv, met, dur, fte) in DEP:
    ind(n, "ActividadDeportiva", nombre=nom, descripcion=d, trabaja_objetivo=R(*obj), trabaja_parte=R(*partes),
        requiere_material=R(*mat), tiene_caracteristica=R(*car), nivel_minimo=EX[niv], met=met,
        duracion_bloque=dur, por_cada_lado="no", fuente=fte)

# ----- Condiciones -----
COND = [
    # (id, clase, nombre, prioritarios, secundarios, contraindica, recomienda, borg_max, dias, intermitente, aer_antes, precauciones)
    ("CardiopatiaIsquemica", "EnfermedadCardiovascular", "Cardiopatía isquémica (angina estable o infarto antiguo)",
     ["Resistencia"], ["Fuerza", "Flexibilidad"], ["AltaIntensidad", "EsfuerzoIsometrico", "AltoImpacto"],
     ["CaminarIntervalos", "BicicletaEstaticaEj"], 13, 3, "si", "si",
     ["No empiece ni continúe el ejercicio si nota dolor u opresión en el pecho, palpitaciones o mareo.",
      "Respete la frecuencia cardiaca indicada por su cardiólogo y controle el pulso durante la sesión.",
      "No haga ejercicio en ayunas: espere 1-2 horas después de una comida ligera.",
      "Evite la actitud competitiva y lleve siempre la medicación de rescate."]),
    ("InsuficienciaCardiaca", "EnfermedadCardiovascular", "Insuficiencia cardiaca estable",
     ["Resistencia"], ["Fuerza"], ["AltaIntensidad", "EsfuerzoIsometrico", "AltoImpacto", "CabezaBaja"],
     ["CaminarIntervalos", "BicicletaEstaticaEj"], 12, 3, "si", "si",
     ["No haga ejercicio si ha ganado más de 2 kg en 1-3 días o si nota más ahogo en reposo.",
      "La frecuencia cardiaca en reposo debería ser menor de 70 latidos por minuto."]),
    ("Hipertension", "EnfermedadCardiovascular", "Hipertensión arterial controlada",
     ["Resistencia"], ["Fuerza", "Flexibilidad"], ["EsfuerzoIsometrico", "AltaIntensidad", "CabezaBaja"],
     ["CaminarRitmo", "Natacion", "BicicletaEstaticaEj"], 13, 4, "no", "no",
     ["No haga ejercicio si la tensión en reposo supera 160/100 mmHg.",
      "No contenga la respiración al hacer fuerza (evite la maniobra de Valsalva): suelte el aire al hacer el esfuerzo.",
      "Si toma betabloqueantes la frecuencia cardiaca no sube: guíese por la escala de Borg.",
      "Alargue la vuelta a la calma si toma fármacos vasodilatadores."]),
    ("Dislipemia", "EnfermedadMetabolica", "Colesterol alto (dislipemia)",
     ["Resistencia"], ["Fuerza"], [], ["CaminarRitmo", "BicicletaEstaticaEj"], 14, 4, "no", "no",
     ["El ejercicio aeróbico moderado y prolongado ayuda a bajar el colesterol LDL y subir el HDL."]),
    ("Diabetes2", "EnfermedadMetabolica", "Diabetes tipo 2",
     ["Resistencia", "Fuerza"], ["Flexibilidad"], [], ["CaminarRitmo", "BicicletaEstaticaEj"], 14, 4, "no", "no",
     ["Mida la glucosa antes y después: no empiece con más de 250 mg/dl (con cetonas) o 300 mg/dl; si está por debajo de 100 mg/dl tome hidratos antes.",
      "Lleve azúcar o un zumo encima y, si puede, haga ejercicio acompañado.",
      "Revise y cuide los pies a diario y use calzado con buena amortiguación.",
      "El efecto del ejercicio sobre la glucosa dura 1-2 días: no deje pasar más de dos días sin actividad."]),
    ("RetinopatiaDiabetica", "EnfermedadMetabolica", "Retinopatía diabética",
     [], [], ["CabezaBaja", "EsfuerzoIsometrico", "AltoImpacto", "AltaIntensidad"], [], 13, 3, "no", "no",
     ["Evite movimientos bruscos de cabeza, saltos y esfuerzos que suban mucho la tensión; consulte con su oftalmólogo."]),
    ("NeuropatiaPeriferica", "EnfermedadMetabolica", "Neuropatía periférica (pérdida de sensibilidad en los pies)",
     ["Equilibrio"], [], ["AltoImpacto", "MarchaProlongada"], ["BicicletaEstaticaEj", "Natacion", "Aquagym"], 14, 3, "no", "no",
     ["Evite carreras y saltos; revise los pies después de cada sesión."]),
    ("Obesidad", "EnfermedadMetabolica", "Obesidad (IMC ≥ 30)",
     ["Resistencia"], ["Fuerza"], ["AltoImpacto", "CargaArticular"], ["CaminarRitmo", "BicicletaEstaticaEj", "Aquagym", "Natacion"], 14, 5, "si", "no",
     ["Al principio haga el aeróbico en bloques cortos y aumente antes la duración que la intensidad.",
      "Combine el ejercicio con una dieta adecuada: es la forma más eficaz de perder peso."]),
    ("EPOC", "EnfermedadRespiratoria", "Enfermedad pulmonar obstructiva crónica (EPOC)",
     ["Resistencia", "Fuerza"], ["Flexibilidad"], ["AltaIntensidad", "EsfuerzoIsometrico"],
     ["CaminarIntervalos", "BicicletaEstaticaEj", "RespiracionDiafragmatica"], 14, 3, "si", "si",
     ["Lleve el inhalador de rescate; si aumenta mucho el ahogo, pare y úselo.",
      "No use la frecuencia cardiaca para medir la intensidad: guíese por la sensación de ahogo y la escala de Borg.",
      "No haga ejercicio en catarros o descompensaciones; con calor, baje el ritmo."]),
    ("Asma", "EnfermedadRespiratoria", "Asma",
     ["Resistencia"], ["Flexibilidad"], ["AltaIntensidad"], ["Natacion", "RespiracionDiafragmatica"], 14, 3, "no", "no",
     ["Haga un calentamiento largo y evite el aire frío y seco; tenga el inhalador a mano."]),
    ("Osteoporosis", "EnfermedadMusculoesqueletica", "Osteoporosis",
     ["Fuerza", "Equilibrio"], ["Resistencia"], ["AltoImpacto", "FlexionTronco", "TorsionTronco", "RiesgoCaida"],
     ["CaminarRitmo", "TaiChi"], 14, 3, "no", "no",
     ["Mantenga la espalda recta en todos los ejercicios y evite doblar o girar la columna con carga."]),
    ("Artrosis", "EnfermedadMusculoesqueletica", "Artrosis",
     ["Fuerza", "Flexibilidad"], ["Resistencia"], ["AltoImpacto", "CargaArticular"],
     ["Natacion", "Aquagym", "BicicletaEstaticaEj"], 14, 3, "no", "no",
     ["El ejercicio no debe doler: si una articulación duele, reduzca la carga.",
      "Reducir peso es fundamental para proteger el cartílago."]),
    ("ArtritisReumatoide", "EnfermedadMusculoesqueletica", "Artritis reumatoide",
     ["Flexibilidad", "Fuerza"], ["Resistencia"], ["AltoImpacto", "CargaArticular"],
     ["Natacion", "Aquagym"], 14, 3, "no", "no",
     ["En los brotes de inflamación sustituya la fuerza por movilidad suave.",
      "Ajuste la carga de fuerza al dolor; trabaje también las manos."]),
    ("DolorLumbar", "EnfermedadMusculoesqueletica", "Dolor lumbar crónico o hernia discal",
     ["Flexibilidad"], ["Fuerza"], ["FlexionTronco", "TorsionTronco", "AltoImpacto"],
     ["Natacion", "CaminarRitmo"], 14, 3, "no", "no",
     ["Evite flexionar y girar la columna con carga; pare si el dolor se irradia a la pierna."]),
    ("Depresion", "EnfermedadNeuropsicologica", "Depresión o ansiedad",
     ["Resistencia"], ["Fuerza"], [], ["BaileAdaptado", "TaiChi", "CaminarRitmo"], 15, 4, "no", "no",
     ["Prefiera actividades en grupo y marque objetivos fáciles de alcanzar."]),
    ("DeterioroCognitivo", "EnfermedadNeuropsicologica", "Deterioro cognitivo leve",
     ["Equilibrio", "Resistencia"], ["Fuerza"], ["EquilibrioAvanzado", "RiesgoCaida"], ["TaiChi", "BaileAdaptado"], 13, 3, "no", "no",
     ["Haga los ejercicios acompañado y con instrucciones sencillas."]),
    ("InsuficienciaRenal", "EnfermedadOtra", "Insuficiencia renal crónica",
     ["Resistencia"], ["Fuerza"], ["AltaIntensidad"], ["CaminarRitmo"], 13, 3, "no", "no",
     ["Evite deshidratarse y consulte con su nefrólogo la cantidad de líquido que puede beber."]),
    ("IncontinenciaUrinaria", "EnfermedadOtra", "Incontinencia urinaria",
     ["Equilibrio"], ["Fuerza"], ["AltoImpacto"], ["Kegel"], 15, 3, "no", "no",
     ["Haga los ejercicios de suelo pélvico (Kegel) todos los días."]),
    ("HistorialCaidas", "SituacionFuncional", "Caídas en el último año",
     ["Equilibrio", "Fuerza"], ["Resistencia"], ["RiesgoCaida", "EquilibrioAvanzado", "AltoImpacto"],
     ["TaiChi", "LevantarseSilla", "BicicletaEstaticaEj"], 14, 3, "no", "no",
     ["Haga los ejercicios de equilibrio junto a una silla estable o con alguien cerca.",
      "Revise el hogar: buena iluminación, alfombras fijas y pasillos despejados."]),
    ("MovilidadReducida", "SituacionFuncional", "Movilidad reducida",
     ["Fuerza", "Equilibrio"], ["Flexibilidad"], ["EnSuelo", "MarchaProlongada", "AltoImpacto", "RiesgoCaida", "CargaArticular", "ApoyoMonopodal"],
     ["PaseoCorto", "LevantarseSilla"], 13, 3, "si", "no",
     ["Use el bastón o andador en los desplazamientos y haga los ejercicios sentado o con apoyo.",
      "Varios paseos cortos al día son mejor que uno largo; pare antes de cansarse."]),
    ("ProtesisCadera", "SituacionFuncional", "Prótesis de cadera",
     [], ["Fuerza"], ["FlexionCaderaProfunda", "RotacionCadera"], [], 15, 3, "no", "no",
     ["No cruce las piernas ni doble la cadera más de 90 grados; consulte con su traumatólogo antes de ejercitar las piernas."]),
    ("Fragilidad", "SituacionFuncional", "Fragilidad",
     ["Fuerza", "Equilibrio"], ["Resistencia"], ["AltaIntensidad", "AltoImpacto", "EquilibrioAvanzado"],
     ["LevantarseSilla", "PaseoCorto"], 12, 3, "si", "no",
     ["Progrese muy poco a poco: empiece con 5-10 minutos de aeróbico y súbalo hasta 15-30 minutos.",
      "Los ejercicios de fuerza son los más eficaces para recuperar autonomía."]),
]
for (n, cl, nom, pri, sec, contra, rec, borg, dias, interm, aer, prec) in COND:
    ind(n, cl, nombre=nom, objetivo_prioritario=R(*pri), objetivo_secundario=R(*sec), contraindica=R(*contra),
        recomienda_actividad=R(*rec), borg_maximo=borg, dias_recomendados=dias, ejercicio_intermitente=interm,
        aerobico_antes_fuerza=aer, precauciones=prec,
        deteccion=("abstraccion" if cl == "SituacionFuncional" or n == "Obesidad" else
                   "complicacion-diabetes" if n in ("RetinopatiaDiabetica", "NeuropatiaPeriferica") else "pregunta"))

for n in ("PaseoCorto", "Kegel", "RespiracionDiafragmatica"):
    g.add((EX[n], EX["uso_especifico"], Literal("si", datatype=XSD.string)))

out = sys.argv[1] if len(sys.argv) > 1 else "ontologia.ttl"
g.serialize(destination=out, format="turtle")
print("tripletas:", len(g))
