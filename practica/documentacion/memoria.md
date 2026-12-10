---
title: "Sistema basado en el conocimiento para la recomendación de programas de ejercicio físico para personas mayores"
subtitle: "Inteligencia Artificial (FIB-UPC) · Práctica 2: SBC · Curso 2026/27, 1Q"
author: "[Nombre y apellidos 1] · [Nombre y apellidos 2] · [Nombre y apellidos 3] (grupo [XX])"
date: "13 de diciembre de 2026"
lang: es
toc: true
toc-depth: 2
toc-title: "Índice"
---

# 1. Introducción

Esta memoria describe el desarrollo de un sistema basado en el conocimiento (SBC) que genera un programa semanal de ejercicio físico para personas de 65 años o más. El programa se adapta a la edad de la persona, a su forma física y a sus enfermedades crónicas. El sistema está implementado en CLIPS 6.4, con módulos, plantillas (*deftemplates*) y objetos COOL. Su conocimiento estático está en una ontología OWL construida para Protégé.

La memoria sigue las fases de la metodología de ingeniería del conocimiento vista en clase:

1. Identificación (sección 2).
2. Conceptualización (sección 3). Incluye la entrevista a un modelo de lenguaje que hizo de experto (punto extra).
3. Formalización (sección 4). Incluye la construcción de la ontología y la metodología de resolución.
4. Implementación (sección 5).
5. Pruebas (sección 6).

Al final se incluyen las conclusiones, la declaración de uso de IA y los anexos con la documentación completa de la ontología y las salidas de los juegos de prueba.

## 1.1. Ficheros entregados

| Fichero | Contenido |
|---|---|
| `ontologia/ontologia.ttl` | Ontología en OWL/Turtle. Se abre con Protégé 5. |
| `ontologia/generar_ontologia.py` | Script que construye la ontología. Cada instancia indica la fuente de la que se ha sacado. |
| `clips/main.clp` | Módulo MAIN: plantillas compartidas, funciones auxiliares y control del flujo. |
| `clips/ontologia.clp` | Clases e instancias generadas a partir de la ontología con `owl2clips` (librería owl2else). |
| `clips/programa.clp` | Módulos PREGUNTAS, ABSTRACCION, ASOCIACION, REFINAMIENTO y SALIDA. |
| `clips/ejecutar.clp` | Carga el sistema y lo ejecuta en modo interactivo: `clips -f2 ejecutar.clp`. |
| `clips/prueba.clp` | Igual que el anterior, pero muestra las respuestas para ejecutar los juegos de prueba: `clips -f2 prueba.clp < pruebas/casoN.txt`. |
| `clips/pruebas/` | Entradas (`casoN.txt`) y salidas originales del programa (`salida_casoN.txt`) de los 10 juegos de prueba. |

# 2. Identificación

## 2.1. Descripción del problema

La actividad física regular es la intervención más eficaz para mantener la autonomía de las personas mayores. Según la guía de la SEGG, más de la mitad de los mayores de 65 años no siguen ningún plan de ejercicio. Las fuentes insisten en que la prescripción debe ser individualizada: el mismo programa que mejora la condición de una persona de 68 años sana puede ser peligroso para una persona de 85 años con insuficiencia cardiaca y caídas recientes.

El problema consiste en, a partir de una entrevista con la persona, decidir tres cosas:

- **Si puede hacer ejercicio en este momento.** Hay contraindicaciones absolutas, como una angina inestable, fiebre o una hipertensión no controlada, en las que lo correcto es no recomendar nada y derivar al médico.
- **Cómo debe ser el programa en conjunto.** Esto incluye el nivel (inicial, mejora o mantenimiento), los días por semana (de 3 a 7), la duración de las sesiones (de 30 a 90 minutos), la intensidad (escala de Borg y frecuencia cardiaca), qué capacidades priorizar (resistencia, fuerza, equilibrio o flexibilidad) y qué tipos de ejercicio evitar.
- **Qué hacer cada día.** Cada sesión tiene un calentamiento, una parte principal y una vuelta a la calma. Hay que escoger ejercicios concretos de un catálogo y dosificarlos en series, repeticiones, minutos o segundos. Además hay que respetar reglas de organización, como no trabajar la fuerza del mismo grupo muscular en días consecutivos.

El resultado es un **plan semanal explicado**: el sistema justifica sus decisiones y da las precauciones que debe tener en cuenta la persona por sus enfermedades.

## 2.2. Viabilidad de construir un SBC

Analizamos la viabilidad con los criterios habituales de idoneidad de un SBC.

- **Existe conocimiento experto y está documentado.** Los cinco documentos que acompañan al enunciado están escritos por médicos, fisioterapeutas y sociedades científicas. Contienen recomendaciones explícitas, a menudo en forma de reglas ("si tiene EPOC, no use la frecuencia cardiaca: guíese por la disnea"; "si tiene una prótesis de cadera, no cruce las piernas ni flexione más de 90º").
- **El problema no es algorítmico.** No hay una fórmula que dé el programa óptimo. Los expertos combinan criterios heurísticos: cuántas enfermedades hay y cuáles pesan más, el nivel de partida, las preferencias de la persona. A veces estos criterios entran en conflicto (la diabetes pide más días de ejercicio y la fragilidad pide sesiones cortas).
- **El espacio de soluciones es grande pero estructurado.** Con unos 140 elementos de conocimiento entre ejercicios, deportes y condiciones, el número de programas posibles es enorme. Sin embargo, todos siguen la misma estructura (semana → sesiones → fases → ejercicios). Esto encaja con una resolución por clasificación heurística seguida de construcción.
- **La tarea es acotada y tiene valor.** El sistema no diagnostica enfermedades: las recibe como dato. Tampoco sustituye al médico: cuando detecta una contraindicación, lo dice. Por eso los riesgos son controlables y el resultado tiene utilidad real, por ejemplo en un centro de mayores o en atención primaria.
- **Hay limitaciones.** El conocimiento de las fuentes es a veces vago ("intensidad moderada", "progresivamente"). Ha habido que concretarlo con valores numéricos razonables, sacados de las propias guías cuando ha sido posible y del experto simulado (sección 3.4) cuando no.

Concluimos que construir el SBC es viable y adecuado.

## 2.3. Fuentes de conocimiento

| Abreviatura | Documento | Aportación principal |
|---|---|---|
| **CM** | *Guía de ejercicio físico para mayores "Tu salud en marcha"*, SEGG / Obra Social Caja Madrid (2012) | Tipos de ejercicio, frecuencia semanal, dosis de fuerza (8-15 rep., 1 min de descanso), ejercicios ilustrados de fortalecimiento, equilibrio y flexibilidad, enfermedades crónicas → tipo de ejercicio, deportes recomendados y Tai Chi. |
| **AM** | *Ejercicio físico para todos los mayores*, Ayuntamiento de Madrid | Definición de sedentarismo, estructura de la sesión (calentamiento, parte principal y vuelta a la calma), ejercicios de movilidad articular y estiramientos, consejos generales. |
| **EFS** | *Ejercicio físico es salud* (guía de prescripción para mayores) | Niveles del programa, prescripción por condiciones (fragilidad, caídas, artrosis, osteoporosis, EPOC, depresión, deterioro cognitivo...), escala de Borg, contraindicaciones. |
| **ML** | *Ejercicios para pacientes con enfermedad cardiovascular*, Hospital Regional Universitario de Málaga | Sesión tipo para cardiópatas, calentamiento y ejercicios en colchoneta, signos de alarma. |
| **RCV** | *Guía de ejercicio físico en el paciente con riesgo cardiovascular*, SEH-LELHA | Hipertensión, diabetes, dislipemia y obesidad: frecuencia, intensidad (% FC, Borg), duración, precauciones (glucemia, isometría) y clasificación del IMC. |

A estas fuentes se añade el **experto simulado** con un modelo de lenguaje (sección 3.4), cuyas respuestas siempre se contrastaron con los documentos. También se usó el sentido común para concretar valores que las fuentes dejan abiertos.

## 2.4. Objetivos del sistema y resultados esperados

El sistema debe:

1. **Recoger** mediante preguntas los datos relevantes: datos personales, cribado de seguridad, enfermedades, situación funcional, pruebas sencillas de condición física, hábitos actuales, disponibilidad, material y preferencias.
2. **Detenerse y derivar al médico** si hay una contraindicación absoluta.
3. **Construir un perfil** abstracto de la persona: grupo de edad, IMC, fragilidad, riesgo de caídas, condición física y nivel.
4. **Decidir los parámetros** del programa: días, duración, intensidad, objetivos prioritarios y restricciones.
5. **Generar** entre 3 y 7 sesiones de entre 30 y 90 minutos, con ejercicios concretos y dosificados.
6. **Explicar** el resultado: el porqué de cada decisión, la descripción de cada ejercicio, los ejercicios descartados y su motivo, y las precauciones.

# 3. Conceptualización

## 3.1. Conceptos del dominio

Tras leer las fuentes y hacer la entrevista al experto, identificamos estos conceptos:

- **Persona mayor.** Tiene edad, sexo, peso, altura (de los que se obtiene el IMC), enfermedades, caídas en el último año, nivel de movilidad, días de actividad actual, tiempo que lleva haciendo ejercicio, esfuerzo percibido en una prueba (Borg), disponibilidad (días y minutos), material disponible y actividades preferidas.
- **Condición de salud.** Abarca las enfermedades crónicas (cardiovasculares, respiratorias, metabólicas, musculoesqueléticas, neuropsicológicas y otras) y las **situaciones funcionales**, que no son enfermedades pero cambian la prescripción igual o más: historial de caídas, movilidad reducida, prótesis de cadera y fragilidad. De cada condición el experto sabe:
  - qué capacidades conviene priorizar;
  - qué características de ejercicio hay que evitar;
  - qué actividades son especialmente recomendables;
  - el esfuerzo máximo, la frecuencia mínima y si conviene fraccionar el aeróbico;
  - las precauciones.
- **Capacidad u objetivo.** Hay cuatro: resistencia aeróbica, fuerza, equilibrio y flexibilidad (SEGG).
- **Ejercicio.** Pertenece a un tipo: calentamiento o movilidad, aeróbico, fuerza, equilibrio, flexibilidad o respiratorio. Trabaja unas partes del cuerpo, requiere un material, tiene un nivel mínimo y tiene características que pueden estar contraindicadas (impacto, suelo, cabeza baja, torsión de tronco, apoyo sobre un pie...).
- **Actividad deportiva.** Natación, Tai Chi, baile, petanca... Puede sustituir al bloque aeróbico. Tiene una duración típica e intensidad (MET).
- **Característica o restricción de un ejercicio.** Es el puente entre enfermedades y ejercicios. Una enfermedad no prohíbe "la sentadilla", sino "la carga articular"; el ejercicio declara que tiene carga articular. Este concepto intermedio surgió de la entrevista (pregunta 5, sección 3.4) y es clave en el diseño.
- **Material** (silla, banda elástica, mancuernas, piscina...) y **parte del cuerpo**, agrupadas en zonas: tren superior, tren inferior y tronco.
- **Nivel del programa.** Inicial, mejora o mantenimiento, con sus valores de referencia de días, duración, series, repeticiones, Borg, % de FC y segundos de estiramiento.
- **Programa, sesión y ejercicio programado.** Son la solución: un programa tiene sesiones; cada sesión tiene día, enfoque y ejercicios; cada ejercicio programado tiene fase, orden y dosis.

## 3.2. Problemas y subproblemas

La resolución del problema se descompone en estos subproblemas, en el orden en que los aborda el experto:

1. **Cribado de seguridad.** ¿Hay contraindicación absoluta? Si la hay, se termina con una recomendación de consulta médica.
2. **Obtención de datos.** Enfermedades (con preguntas de seguimiento: complicaciones de la diabetes, prótesis), situación funcional, pruebas funcionales (levantarse sin brazos, apoyo sobre un pie, tiempo caminando), esfuerzo percibido, hábitos, disponibilidad y preferencias.
3. **Valoración del estado de la persona (abstracción).**
   - Grupo de edad: 65-74, 75-84 y 85 o más.
   - Categoría de IMC, que puede deducir la obesidad.
   - Condiciones que se deducen y no se preguntan: historial de caídas, movilidad reducida y fragilidad.
   - Riesgo de caídas.
   - Condición física (baja, media o alta).
   - Sedentarismo.
   - Nivel del programa.
   - FC máxima.
4. **Prioridades y restricciones (asociación).** A partir del perfil y de las condiciones:
   - qué capacidades priorizar y con qué peso;
   - qué características de ejercicio quedan prohibidas;
   - los parámetros generales del programa: días, duración, intensidad, si el aeróbico va fraccionado, si el aeróbico va antes que la fuerza y si se controla por pulso o por disnea.
5. **Selección de actividades aptas.** Se descartan las que exigen más nivel, tienen una característica prohibida, requieren material del que no se dispone o son de uso específico para una enfermedad que no se tiene. Las demás se puntúan según las prioridades, las preferencias y las recomendaciones de las condiciones.
6. **Organización semanal.** Se decide qué días hay sesión y el enfoque de cada día, alternando la fuerza del tren inferior y la del superior.
7. **Construcción de cada sesión.** Se reparte el tiempo entre fases y tipos de ejercicio ("huecos"), se escoge el mejor ejercicio para cada hueco procurando variedad y se ajusta el tiempo total.
8. **Dosificación.** Series, repeticiones, segundos o minutos, e intensidad de cada ejercicio según el nivel y los parámetros.
9. **Presentación y explicación.**

## 3.3. Proceso de resolución informal

Así resumiría el experto su forma de trabajar (validado en la entrevista, pregunta 10):

> "Primero me aseguro de que la persona puede empezar: si hay dolor torácico, fiebre o una tensión disparada, no hay programa, hay consulta. Después le pregunto qué enfermedades tiene y le hago unas pruebas sencillas: si se levanta de la silla sin brazos, si aguanta sobre un pie, cuánto camina seguido y qué esfuerzo le supone subir dos pisos. Con eso la clasifico: ¿es frágil?, ¿tiene riesgo de caídas?, ¿parte de cero o ya hace ejercicio? Eso me da el nivel. Luego miro qué pide cada enfermedad: el diabético necesita frecuencia, el cardiópata intensidad controlada, la osteoporosis fuerza y equilibrio sin flexionar la columna... Y monto la semana: lunes y jueves fuerza de piernas con paseo, martes y viernes brazos y tronco, el miércoles equilibrio y una actividad que le guste. Cada sesión empieza con movilidad y acaba con estiramientos. Por último ajusto las series y repeticiones al nivel y le explico las precauciones."

Este proceso tiene dos partes bien diferenciadas:

- **Una parte de clasificación** (subproblemas 1-4). Los datos se abstraen en un perfil y el perfil se asocia heurísticamente a una "clase de solución": un tipo de programa caracterizado por nivel, prioridades, restricciones y parámetros.
- **Una parte de construcción** (subproblemas 5-8). La clase de solución se refina hasta un programa concreto, rellenando una estructura (semana → sesión → fase → ejercicio) con elementos del catálogo que cumplan las restricciones.

## 3.4. Conceptualización con un modelo de lenguaje como experto (punto extra)

Siguiendo el capítulo 7 del enunciado, usamos un modelo de lenguaje como **experto en ejercicio físico para mayores** al que se entrevista como a un experto humano. Para que sus respuestas estuvieran fundamentadas, se le dieron como contexto los cinco documentos de la práctica, y se le pidió que indicara de qué documento salía cada recomendación y que dijera cuándo hablaba desde su conocimiento general.

**Modelo utilizado:** Claude (Anthropic), modelo Claude Opus 5.5, en diciembre de 2026.

### Contexto (prompt) utilizado

> Vamos a hacer un ejercicio de roles. Vas a ayudar a un ingeniero del conocimiento a hacer la elicitación de conocimiento para construir un sistema experto basado en reglas que recomienda programas semanales de ejercicio físico (de 3 a 7 días, sesiones de 30 a 90 minutos) a personas de 65 años o más.
>
> Tú eres un médico especialista en medicina del deporte y geriatría, con muchos años de experiencia prescribiendo ejercicio a personas mayores con enfermedades crónicas (cardiovasculares, respiratorias, metabólicas, osteoarticulares, neurológicas) y a personas frágiles o con caídas. Sabes qué preguntas hacer para valorar el estado de una persona, cómo medir el esfuerzo que puede tolerar y cómo combinar las limitaciones de varias enfermedades para decidir el tipo de ejercicio, la intensidad, la frecuencia, la duración y la progresión.
>
> Tienes delante cinco documentos que debes usar como base de tus respuestas: la guía de la SEGG "Tu salud en marcha", la guía del Ayuntamiento de Madrid "Ejercicio físico para todos los mayores", la guía "Ejercicio físico es salud", los ejercicios para pacientes con enfermedad cardiovascular del Hospital Regional de Málaga y la guía de ejercicio en el paciente con riesgo cardiovascular de la SEH-LELHA. Cuando una recomendación salga de uno de ellos, dilo; si la das por tu experiencia general, indícalo también.
>
> El ingeniero te preguntará por los datos que usas, los criterios con los que decides y cómo razonas. No le propongas directamente clases, ontologías ni reglas de programación: responde como lo haría un experto humano, de forma precisa, directa y con valores concretos (umbrales, rangos, ejemplos) siempre que sea posible, porque tus respuestas se convertirán en reglas.

### Preguntas realizadas y conocimiento extraído

A continuación se listan las preguntas más relevantes, un resumen de la respuesta del experto y **qué decisión de diseño se tomó a partir de ella**. Las respuestas se contrastaron con las fuentes. Cuando el experto dio un valor que no aparecía en los documentos, se indica.

**P1. ¿Qué tiene que preguntar antes de recomendar ejercicio a una persona mayor? ¿Hay situaciones en las que no se debe empezar?**
El experto distinguió **contraindicaciones absolutas temporales** (angina inestable o dolor torácico en reposo, infarto o cirugía cardiaca reciente, infección aguda o fiebre, mareos o palpitaciones en reposo, tensión en reposo > 160/100 sin controlar; EFS y RCV) del resto de enfermedades, que solo modifican el programa.
*Decisión:* el primer bloque de preguntas es un **cribado de seguridad**. Si hay contraindicación, el sistema salta directamente a SALIDA (juego de prueba 5).

**P2. ¿Qué enfermedades afectan más a la elección de ejercicios?**
Respondió agrupando por sistemas: cardiovasculares (cardiopatía isquémica, insuficiencia cardiaca, hipertensión), metabólicas (diabetes, dislipemia, obesidad), respiratorias (EPOC, asma), osteoarticulares (artrosis, artritis, osteoporosis, lumbalgia), neuropsicológicas (depresión, deterioro cognitivo) y otras (insuficiencia renal, incontinencia). Añadió que "pesan tanto como las enfermedades" las caídas previas, la movilidad reducida, una prótesis de cadera y la fragilidad.
*Decisión:* la jerarquía `Condicion → Enfermedad (6 subclases) | SituacionFuncional` de la ontología.

**P3. ¿Cómo valora la forma física de una persona sin hacer una prueba de esfuerzo?**
Con pruebas funcionales sencillas: levantarse de una silla sin usar los brazos, mantenerse 10 s sobre un pie, minutos que camina seguido (< 10, 10-30, > 30) y esfuerzo percibido en la escala de Borg 6-20 al subir dos pisos (CM y EFS citan la escala). Añadió los días de actividad actual: menos de 3 días con 30 min equivale a sedentarismo (AM).
*Decisión:* la **puntuación de condición física de 0 a 7** (1 + 1 + 0-2 + 0-2 + 1) con cortes baja ≤ 2, media ≤ 4 y alta. Los umbrales concretos son propuesta del experto.

**P4. ¿Cómo decide si la persona empieza por un nivel u otro?**
Hay tres niveles (EFS): **inicial** (sedentario, condición baja o frágil), **mejora** (lleva un tiempo con un programa básico) y **mantenimiento** (más de 6 meses, le resulta fácil y tiene buena condición). Por prudencia, a partir de 85 años no se pasa de mejora. También dio valores de referencia: inicial con 3 días de 30-40 min, 1 serie de 8-10 repeticiones y Borg 10-12; mejora con 4 días de 45-50 min, 2 series de 10-12 y Borg 12-13; mantenimiento con 5 días de 60 min, 3 series de 10-15 y Borg 12-14.
*Decisión:* la clase `NivelPrograma` con sus tres instancias y los valores de referencia como propiedades. Las reglas de nivel están en el módulo ABSTRACCION.

**P5. Si una persona tiene osteoporosis, ¿qué ejercicios le prohíbe?**
El experto **no respondió con una lista de ejercicios, sino con características**: "evitar la flexión del tronco hacia delante, las torsiones con carga, el impacto y cualquier ejercicio con riesgo de caída". Lo mismo con la prótesis de cadera (flexión de más de 90º, cruzar las piernas, rotación) o la retinopatía (cabeza baja, esfuerzos isométricos, impacto).
*Decisión:* la más importante de la ontología. Se crea el concepto intermedio **`Restriccion`** (14 instancias). Las condiciones `contraindica` restricciones y los ejercicios `tiene_caracteristica` restricciones. Así añadir un ejercicio o una enfermedad no obliga a revisar todas las combinaciones.

**P6. ¿Qué tipos de ejercicio recomienda según la edad?**
Los cuatro tipos para todos (CM); con la edad, más peso para la fuerza y el equilibrio porque la pérdida muscular y el riesgo de caídas aumentan. A partir de 75 años, evitar el alto impacto (carrera, saltos).
*Decisión:* la regla `objetivos-por-edad` (+1 o +2 a fuerza y equilibrio) y la regla `restriccion-impacto-edad`.

**P7. ¿Cuáles son los ejercicios contraindicados o recomendados después de una caída?**
Priorizar el equilibrio y la fuerza de piernas, siempre con apoyo (silla), evitar el equilibrio avanzado sin sujeción hasta que haya mejorado y hacer la marcha en bloques cortos. Definió el riesgo de caídas como **alto** (2 o más caídas, o 1 caída y no se aguanta sobre un pie, o movilidad muy limitada), **medio** (1 caída, no se aguanta sobre un pie, movilidad limitada u 85 años o más) y **bajo** en otro caso. Estos criterios son de su experiencia general, coherentes con EFS.
*Decisión:* las reglas `riesgo-caidas-*`, el peso extra al equilibrio y la restricción `EquilibrioAvanzado`.

**P8. ¿Cómo influye la escala de Borg en la recomendación? ¿Y la frecuencia cardiaca?**
Borg es el método preferido en mayores, porque muchos toman fármacos que alteran el pulso (CM: betabloqueantes). Para la FC máxima recomendó la fórmula de **Tanaka (208 − 0,7·edad)**, más precisa en mayores que 220 − edad (conocimiento general del experto), con zonas del 50-60 %, 60-70 % y 65-80 % según el nivel (CM indica 60-70 %). En la EPOC **no** hay que usar la frecuencia cardiaca, sino la disnea (EFS). Algunas enfermedades limitan el Borg máximo (cardiopatía isquémica e hipertensión 13, insuficiencia cardiaca 12).
*Decisión:* las propiedades `borg_maximo` y `porcentaje_fc_*`, la regla `no-usar-fc-epoc` y la regla `borg-por-condicion`.

**P9. ¿Cuántas series y repeticiones recomienda según el nivel de esfuerzo que tolera la persona?**
De 1 a 3 series de 8-15 repeticiones, con 1 minuto de descanso, soltando el aire al hacer fuerza (CM). En frágiles, como mucho 2 series. Estiramientos de 15 a 30 s según el nivel (CM indica unos 20 s). Equilibrio: mantener la posición 10 s al empezar y 15-20 s después.
*Decisión:* las reglas de **dosificación** del módulo REFINAMIENTO.

**P10. ¿Cómo organiza la semana y la sesión?**
Las sesiones tienen calentamiento (5-10 min), parte principal y vuelta a la calma (5-10 min) (AM y ML). **Nunca se trabaja la fuerza del mismo grupo muscular en días consecutivos** (CM). Propuso alternar días de tren inferior + aeróbico, días de tren superior/tronco + aeróbico y un día de equilibrio + actividad recreativa + flexibilidad, con días no consecutivos cuando hay 3 o 4.
*Decisión:* los **enfoques de sesión A, B y C** y la plantilla de días de la semana.

**P11. ¿Qué haría con una mujer de 70 años con hipertensión y diabetes? ¿Y con un hombre de 65 años con mala forma física?**
Para la primera: aeróbico casi todos los días (la diabetes pide no pasar más de 2 días sin actividad; RCV), fuerza moderada sin isometría y sin bloquear la respiración, control de la glucosa antes y después, y alargar algo las sesiones si hay sobrepeso. Para el segundo: nivel inicial, caminar en bloques de 8-10 minutos con descansos, fuerza con su propio peso y progresión cada 4-6 semanas.
*Decisión:* las propiedades `dias_recomendados` y `ejercicio_intermitente`, las reglas `duracion-gasto-calorico` e `intermitente-condicion-baja`, y el consejo de progresión. Estas dos preguntas sirvieron para diseñar los juegos de prueba 1 y 2.

**P12. ¿Cuándo pone el aeróbico antes de la fuerza?**
En personas con EPOC o insuficiencia cardiaca, para controlar mejor la respuesta respiratoria y cardiaca con un esfuerzo continuo y suave antes de la fuerza (conocimiento general del experto; ML propone un orden similar en cardiópatas).
*Decisión:* la propiedad `aerobico_antes_fuerza` y el orden de los huecos de la sesión.

**P13. ¿Qué ejercicios sirven para personas con poca movilidad?**
Ejercicios sentado o con apoyo en la silla, nada en el suelo (cuesta levantarse), paseos cortos con ayuda en lugar de caminatas largas, y nada sobre un pie sin sujeción.
*Decisión:* la condición `MovilidadReducida`, deducida de la respuesta sobre movilidad, que contraindica `EnSuelo`, `MarchaProlongada`, `ApoyoMonopodal`, `RiesgoCaida` y `CargaArticular`, y recomienda `PaseoCorto`.

### Conocimiento descartado o modificado

- El experto propuso preguntar por la medicación (betabloqueantes). Se descartó como pregunta, porque añadía complejidad sin cambiar mucho la solución, pero se mantuvo el criterio de usar Borg como medida principal y el pulso solo como orientación.
- El experto propuso también una progresión mensual detallada. El sistema genera el programa de la semana actual e indica en las precauciones cuándo pasar al nivel siguiente.

# 4. Formalización

## 4.1. Construcción de la ontología

La ontología se construyó siguiendo la metodología **"Ontology Development 101"** (Noy y McGuinness), adaptada al caso.

**Paso 1: dominio, alcance y preguntas de competencia.** El dominio es la prescripción de ejercicio a mayores. Definimos preguntas de competencia que la ontología debe permitir responder:

- ¿Qué capacidades hay que priorizar para una persona con osteoporosis?
- ¿Qué ejercicios de fuerza del tren superior sin material puede hacer una persona con prótesis de cadera?
- ¿Cuántas series y cuántos segundos de estiramiento corresponden al nivel de mejora?
- ¿Qué actividades recomienda la guía para la artrosis?
- ¿Qué ejercicios tienen riesgo de caída?
- ¿Qué sesiones tiene el programa de una persona y qué ejercicios incluye cada una?

**Paso 2: reutilización.** No encontramos una ontología de ejercicio para mayores en español que se adaptara al problema; las de actividad física existentes son mucho más amplias. Decidimos construir una propia.

**Paso 3: términos importantes.** Se extrajeron de las fuentes y de la entrevista (sección 3.1).

**Paso 4: clases y jerarquía.** Se siguió un enfoque **combinado**:

- **De arriba abajo** para los grandes bloques: actividad física, condición, objetivo, material, persona y programa.
- **De abajo arriba** para las especializaciones. Por ejemplo, de la lista de enfermedades de las guías se agruparon las subclases de `Enfermedad` por sistema, y de los apartados de CM (resistencia, fortalecimiento, equilibrio, flexibilidad) y de AM y ML (calentamiento y respiratorios) salieron las subclases de `Ejercicio`.

Decisiones relevantes:

- `ActividadDeportiva` es hermana de `Ejercicio` y no subclase. Un deporte no se dosifica en series y repeticiones, tiene una duración de bloque y suele sustituir a todo el bloque aeróbico.
- `SituacionFuncional` es hermana de `Enfermedad` bajo `Condicion`. Las caídas o la fragilidad no son enfermedades, pero se razona con ellas igual: tienen objetivos, contraindicaciones y precauciones. Así una misma regla de asociación sirve para las dos.
- `Restriccion` es una clase con instancias y no un conjunto de propiedades booleanas en los ejercicios. Así las enfermedades pueden **referenciarla** (P5).
- Los objetivos (resistencia, fuerza, equilibrio y flexibilidad) son instancias de `Objetivo` y no subclases. Se usan como valores con peso.
- La solución (`Programa`, `Sesion`, `EjercicioProgramado`) también se modela en la ontología, de modo que el resultado del sistema es un conjunto de instancias consultables.

**Paso 5: propiedades (slots).** Para cada clase se definieron propiedades de objeto (relaciones) y de dato (atributos). Se declararon como **funcionales** las que solo tienen un valor (se traducen a `slot` en CLIPS); el resto se traducen a `multislot`. Las propiedades de dato comunes a varias clases (por ejemplo `nombre`) se declararon con un dominio que es la **unión** de esas clases, porque varios `rdfs:domain` en OWL significarían intersección.

**Paso 6: facetas.** Se definieron los rangos (`xsd:integer`, `xsd:float`, `xsd:string` y las clases destino) y los valores permitidos en el comentario de cada propiedad. Por ejemplo, la zona de una parte del cuerpo es superior, inferior, tronco, global o especifica, y el sexo es hombre o mujer.

**Paso 7: instancias.** Se crearon **142 instancias** con el conocimiento de las guías. Cada ejercicio y cada actividad lleva la propiedad `fuente`, que indica de qué documento sale.

| Clase | Nº | Ejemplos |
|---|---|---|
| EjercicioCalentamiento | 12 | Marcha suave, rotadores de hombro, movilidad de tobillos |
| EjercicioAerobico | 6 | Caminar a paso ligero, caminar en bloques, bicicleta estática, subir escaleras |
| EjercicioFuerza | 23 | Levantarse de la silla, flexiones contra la pared, remo con banda, Kegel |
| EjercicioEquilibrio | 8 | Transferencias de peso, posición tándem, apoyo sobre un pie con sujeción |
| EjercicioFlexibilidad | 12 | Estiramiento de isquiotibiales, de pectorales, de pantorrillas |
| EjercicioRespiratorio | 2 | Respiración diafragmática, respiración con elevación de brazos |
| ActividadDeportiva | 11 | Natación, aquagym, Tai Chi, baile adaptado, petanca, golf |
| Condiciones | 22 | 18 enfermedades y 4 situaciones funcionales |
| Restriccion | 14 | AltoImpacto, EnSuelo, CabezaBaja, TorsionTronco, ApoyoMonopodal... |
| Material / ParteCuerpo / Objetivo / NivelPrograma | 11 / 11 / 4 / 3 | |

**Herramientas.** La ontología está en OWL 2 (Turtle) y se puede abrir y documentar con **Protégé 5**. Para que la construcción fuera reproducible y cada instancia quedara ligada a su fuente, la ontología se genera con un script Python (`generar_ontologia.py`, con rdflib) en lugar de introducirse a mano.

Para pasarla a CLIPS se usa el comando `owl2clips` de la librería **owl2else** (versión 0.9.5) recomendada en la asignatura:

```
owl2clips --input ontologia.ttl --format turtle --output ontologia.clp
```

Esta versión respeta las propiedades funcionales (que pasan a `slot`), hereda las propiedades de las superclases en las instancias, admite dominios unión, conserva todos los valores de las propiedades multivaluadas e incluye los comentarios de la ontología como documentación de clases y slots. (La versión antigua del repositorio `bejar/owl2clips` no sirve para esta ontología: deja sin propiedades las instancias de subclases y solo guarda el primer valor de cada propiedad.)

Una consecuencia práctica es que el orden en que el traductor escribe las instancias no tiene por qué ser alfabético. Para que el sistema dé exactamente el mismo resultado sea cual sea ese orden, las opciones de las preguntas se ordenan por clase y nombre, los empates en la selección de ejercicios se resuelven por nombre y las listas de la salida se imprimen ordenadas.

## 4.2. Grafo de la jerarquía de clases

![Jerarquía de clases de la ontología](jerarquia.png){width=100%}

Las relaciones principales entre clases (propiedades de objeto) son:

- `Persona` --padece--> `Condicion`, --dispone_material--> `Material`, --prefiere_actividad--> `ActividadFisica`, --tiene_nivel--> `NivelPrograma`.
- `Condicion` --objetivo_prioritario / objetivo_secundario--> `Objetivo`, --contraindica--> `Restriccion`, --recomienda_actividad--> `ActividadFisica`.
- `ActividadFisica` --trabaja_objetivo--> `Objetivo`, --trabaja_parte--> `ParteCuerpo`, --requiere_material--> `Material`, --tiene_caracteristica--> `Restriccion`, --nivel_minimo--> `NivelPrograma`.
- `Programa` --programa_de--> `Persona`, --nivel_programa--> `NivelPrograma`, --tiene_sesion--> `Sesion` --tiene_ejercicio--> `EjercicioProgramado` --actividad--> `ActividadFisica`.

La documentación completa de clases y propiedades está en el Anexo A.

## 4.3. Metodología de resolución: clasificación heurística + construcción

Como se vio en la conceptualización (3.3), la resolución del experto tiene una fase de clasificación y otra de construcción. La formalizamos así:

**Clasificación heurística** (Clancey):

1. **Abstracción de datos.** Los datos concretos se transforman en abstracciones cualitativas:
   - *Definicional:* edad → grupo de edad; peso y altura → IMC → categoría.
   - *Cualitativa:* pruebas → puntos → condición baja, media o alta; días activos → sedentarismo.
   - *Generalización:* datos → condiciones deducidas (obesidad, historial de caídas, movilidad reducida, fragilidad).
   - Además: riesgo de caídas, nivel del programa y FC máxima.
2. **Asociación heurística.** El perfil abstracto y las condiciones se asocian a una **solución abstracta**, con tres componentes:
   - las **prioridades**: un peso para cada objetivo, obtenido sumando aportaciones (+3 por cada condición que lo tiene como prioritario, +1 como secundario, +1 o +2 por edad, +1 o +3 por riesgo de caídas, +1 a resistencia por condición baja);
   - las **restricciones activas**;
   - los **parámetros** del programa: días, duración, Borg, FC, series, repeticiones, segundos de estiramiento, aeróbico fraccionado o no, orden aeróbico/fuerza y uso de la FC.

   Los parámetros parten de los valores del nivel y se **ajustan** con las condiciones, aplicando un esquema de "proponer y ajustar" dentro de la asociación. Cuando las condiciones chocan, se aplican criterios de prudencia:
   - el Borg máximo es el mínimo de todos los indicados;
   - los días son el máximo de los recomendados;
   - la fragilidad fija las sesiones en 30 min aunque la diabetes pida alargarlas;
   - la disponibilidad de la persona se respeta siempre (es la restricción de mayor prioridad).
3. **Refinamiento.** La solución abstracta se concreta en un programa mediante **construcción** (proponer y refinar):
   - *Filtrado:* cada actividad del catálogo se descarta (con motivo) o pasa a **candidata** con una puntuación = Σ pesos de sus objetivos + 3 si es una preferencia + 2 por cada condición que la recomienda.
   - *Esqueleto:* se crean el programa y las sesiones, con los días de la semana y el enfoque A/B/C.
   - *Huecos:* en cada sesión se crean los huecos de cada fase con su tipo de ejercicio, zona y minutos. El número de huecos de fuerza y equilibrio depende de la duración, de las series y del peso del equilibrio; en sesiones cortas se reducen para que el aeróbico llegue a 10 min.
   - *Asignación:* cada hueco se llena con el candidato de mayor **valor heurístico**: puntuación − 4·veces ya usado (variedad) + 3 por coincidir con la zona del día − 3 por cada zona distinta + 6 si es de uso específico. Hay restricciones duras: no repetir en la sesión, la fuerza debe trabajar la zona del día y la duración del deporte debe caber en el hueco.
   - *Ajuste:* el bloque aeróbico más largo absorbe la diferencia de tiempo para cuadrar la duración de la sesión. Un aeróbico que no es deporte no se alarga más allá de su bloque típico: si sobran 10 min o más, se abre un segundo hueco aeróbico.
   - *Dosificación:* cada ejercicio programado recibe series, repeticiones, minutos o segundos e intensidad.

| Subproblema (3.2) | Fase de la metodología | Módulo CLIPS |
|---|---|---|
| 1. Cribado de seguridad | Adquisición de datos (con salida anticipada) | PREGUNTAS (→ SALIDA) |
| 2. Obtención de datos | Adquisición de datos | PREGUNTAS |
| 3. Valoración del estado | Abstracción de datos | ABSTRACCION |
| 4. Prioridades, restricciones y parámetros | Asociación heurística | ASOCIACION |
| 5-8. Selección, organización, sesiones y dosis | Refinamiento (construcción) | REFINAMIENTO |
| 9. Presentación y explicación | | SALIDA |

![Flujo de módulos del sistema](modulos.png){width=100%}

# 5. Implementación

## 5.1. Estructura y control

El sistema se divide en seis módulos. `MAIN` exporta sus plantillas y las clases de la ontología, y los demás las importan. La regla `MAIN::inicio` apila los módulos con `(focus PREGUNTAS ABSTRACCION ASOCIACION REFINAMIENTO SALIDA)`. Cada módulo se ejecuta hasta que no le quedan reglas activas y cede el control al siguiente. Si el cribado encuentra una contraindicación absoluta, la regla `cortar-por-contraindicacion` vacía la pila (`clear-focus-stack`) y pone el foco solo en SALIDA.

Dentro de los módulos, el orden se controla con **prioridades (*salience*)** y con **hechos de control**:

- las reglas de deducción de condiciones tienen prioridad 10 para que la fragilidad o la obesidad estén disponibles antes de fijar el nivel;
- en REFINAMIENTO, primero se tipifican y filtran las actividades (90-80), después se crean los huecos (70), se llenan (50), se cierra la sesión (40) y se dosifica (30);
- los hechos `ajuste` y `aportacion` evitan que una regla se dispare dos veces sobre la misma información, lo que provocaría bucles infinitos.

## 5.2. Objetos y plantillas

Se usan **los dos mecanismos de representación**, cada uno para lo que es más adecuado:

- **Objetos COOL** (las clases de la ontología) para el **conocimiento del dominio** (catálogo de ejercicios, condiciones, niveles...) y para las **entidades del problema y de la solución** (`Persona`, `Programa`, `Sesion`, `EjercicioProgramado`). Esto aprovecha la herencia: por ejemplo, una regla que pregunta `(is-a EnfermedadRespiratoria)` vale para el asma y la EPOC.
- **Plantillas (*deftemplates*)** para el **razonamiento intermedio**, que no forma parte del dominio:
  - `perfil` (abstracciones);
  - `prioridad` y `aportacion` (asociación con justificación);
  - `restriccion-activa` (con su origen, para la explicación);
  - `parametros`;
  - `candidato` y `descartado`;
  - `sesion-plan` y `hueco` (estructura de construcción);
  - `motivo` (justificaciones ordenadas para la salida);
  - `dato` (respuestas que no son atributos de la persona, como las pruebas funcionales).

## 5.3. Aspectos destacables del código

- **Preguntas guiadas por la ontología.** La lista de enfermedades que se pregunta, el material y las preferencias no están escritos en las reglas: se obtienen con `find-all-instances` sobre la ontología (por ejemplo, las condiciones con `deteccion = "pregunta"`). Así, añadir una enfermedad a la ontología la añade al cuestionario.
- **Validación de respuestas.** Las funciones `pregunta-numero`, `pregunta-si-no`, `pregunta-opcion` y `pregunta-multiple` repiten la pregunta hasta obtener un valor válido.
- **Filtrado por *pattern matching*.** El descarte por restricciones se expresa directamente como un patrón que une `restriccion-activa`, la característica del ejercicio y su motivo. No hace falta recorrer listas en funciones.
- **Explicación.** Cada decisión de la asociación deja un hecho `motivo` y cada descarte deja un hecho `descartado` con su causa. La salida los presenta ordenados, junto con las precauciones de cada condición que tiene la persona.

## 5.4. Desarrollo incremental (prototipos)

1. **Prototipo 1.** Preguntas básicas (edad, enfermedades, días), nivel fijo según si era sedentario y una sesión con ejercicios escogidos sin restricciones. Sirvió para validar la carga de la ontología traducida y el flujo entre módulos.
2. **Prototipo 2.** Abstracción completa (condición física, riesgo de caídas, fragilidad), restricciones y descarte por nivel, material y característica. Se detectó que comprobar las características con funciones dentro de `test` daba activaciones con datos aún no calculados, y se reescribió con *pattern matching* puro.
3. **Prototipo 3.** Plantilla semanal A/B/C, huecos por fase y selección por valor heurístico con penalización por uso. Se corrigió un bucle infinito (huecos recreados tras llenarse) con hechos de control.
4. **Prototipo 4 (final).** Dosificación, explicación, precauciones y afinado con los juegos de prueba 1-8:
   - el calentamiento se limitó a 5 ejercicios de movilidad;
   - la fuerza se obligó a respetar la zona del día;
   - los ejercicios de uso específico (Kegel, paseos cortos con ayuda, respiratorios) se restringieron a quien los necesita;
   - las sesiones cortas se ajustan exactamente a su duración;
   - los aeróbicos que no son deportes no se alargan más allá de su bloque;
   - se diferenciaron las dosis del equilibrio estático, del dinámico y del de repeticiones;
   - se añadieron dos ejercicios de tren superior y tronco con silla de la guía CM, para personas sin material.
   - el resultado se hizo independiente del orden de las instancias, para poder usar el `owl2clips` de la asignatura (sección 4.1).

# 6. Pruebas

## 6.1. Elección de los juegos de prueba

Los juegos de prueba se eligieron para **cubrir las ramas de razonamiento** del sistema, combinando:

- los tres grupos de edad;
- los tres niveles;
- los tres riesgos de caídas;
- personas sanas y personas con varias enfermedades de distintos sistemas;
- situaciones funcionales deducidas;
- conflictos entre recomendaciones;
- falta de material;
- preferencias que pueden cumplirse o no;
- la salida anticipada por contraindicación;
- los extremos de disponibilidad (de 3 a 7 días y de 30 a 90 minutos).

Los **casos 1-8 se usaron durante el desarrollo** (sobre todo en el prototipo 4). Los **casos 9 y 10 se diseñaron al final y no se usaron para desarrollar**: se ejecutaron una sola vez con la versión final y se documenta su salida tal cual, para comprobar que el sistema generaliza.

Las salidas completas originales están en `clips/pruebas/salida_casoN.txt` y la parte de programa de cada una en el Anexo B. Cada salida reproduce las respuestas dadas (modo eco), el perfil, la justificación, las sesiones, el catálogo de ejercicios, los ejercicios descartados y las precauciones.

| Caso | Persona | Situación que se prueba | Nivel | Programa |
|---|---|---|---|---|
| 1 | Carmen, 72, mujer | HTA + diabetes; IMC 31,2 → obesidad deducida; sedentaria | Inicial | 5 días × 35 min |
| 2 | José, 68, hombre | Sano y en forma; preferencias deportivas y mucho material | Mantenimiento | 5 × 60 |
| 3 | Pilar, 81, mujer | Osteoporosis + artrosis, 2 caídas, movilidad limitada → frágil | Inicial | 3 × 30 |
| 4 | Antonio, 76, hombre | Cardiopatía isquémica + EPOC | Mejora | 4 × 50 |
| 5 | Luis, 70, hombre | Angina que ha empeorado y fiebre → contraindicación absoluta | — | Sin programa |
| 6 | Rosa, 88, mujer | Deterioro cognitivo + incontinencia, andador, prótesis de cadera | Inicial | 3 × 30 |
| 7 | Manuel, 66, hombre | Diabetes con neuropatía y retinopatía + lumbalgia; prefiere footing y tenis | Mejora | 4 × 60 |
| 8 | Elena, 86, mujer | Depresión + artritis reumatoide; muy en forma | Mantenimiento → Mejora | 4 × 40 |
| 9* | Teresa, 69, mujer | Asma + colesterol + depresión; 7 días y 45 min; quiere piscina | Mantenimiento | 5 × 45 |
| 10* | Ramón, 79, hombre | Insuficiencia cardiaca + insuficiencia renal + HTA, obesidad, sedentario; ofrece 6 días × 90 min | Inicial | 5 × 30 |

\* Casos no utilizados durante el desarrollo.

## 6.2. Resultados y explicación

**Caso 1 (Carmen).**
- *Abstracción.* El IMC 31,2 genera la condición Obesidad, aunque no la había declarado. Su condición física es baja (1/7) y es sedentaria, así que el nivel es Inicial.
- *Asociación.* Las tres condiciones (HTA, diabetes y obesidad) tienen como objetivo prioritario la resistencia, por lo que su peso es 11 frente a 6 de la fuerza. La obesidad y la diabetes piden al menos 5 días de actividad, y por eso se programan 5 días aunque el nivel inicial propone 3. La sesión no se alarga 10 minutos porque esa regla excluye el nivel inicial. Por la HTA se evitan el esfuerzo isométrico y la cabeza baja.
- *Programa.* El aeróbico (caminar) va en 2 bloques de 6 minutos, porque la condición baja con nivel inicial activa el aeróbico fraccionado. La fuerza alterna los días de tren inferior (lunes y viernes) y los de superior y tronco (martes y sábado). Las precauciones incluyen el control de la glucosa (RCV).

**Caso 2 (José).**
- *Abstracción.* Sin enfermedades, con condición alta y más de 6 meses de ejercicio fácil, el nivel es Mantenimiento: 5 × 60 min, 3 series de 10-15 y Borg 12-14 con un pulso de 104-128 lpm (65-80 % de la FC máxima de Tanaka, 160 lpm).
- *Asociación.* Todos los pesos de los objetivos valen 1.
- *Programa.* El catálogo es el más amplio de todos los casos. Sus preferencias natación y golf aparecen gracias al +3 por preferencia; el ciclismo se descarta porque no tiene bicicleta de exterior, y la salida lo explica. La penalización por uso hace que el bloque de actividad cambie cada día (natación, caminar + escaleras, golf, Tai Chi, yoga). Las actividades de baja intensidad (yoga, Tai Chi) se controlan con "ritmo cómodo" y no con pulso. El martes, caminar en distintas direcciones se limita a su bloque típico de 10 minutos y el resto del tiempo se completa con subir escaleras.

**Caso 3 (Pilar).**
- *Abstracción.* Dos caídas y movilidad limitada implican riesgo de caídas alto. Con condición baja se deduce la Fragilidad.
- *Asociación.* La fuerza y el equilibrio pesan 17 cada uno. Hay 10 restricciones; por ejemplo, la flexión y la torsión de tronco por la osteoporosis, y el suelo y la marcha prolongada por la movilidad reducida.
- *Programa.* Las sesiones de 30 minutos están cuadradas exactamente:
  - 5 minutos de calentamiento;
  - 2 ejercicios de fuerza con 1 serie;
  - un paseo corto con ayuda de 10 minutos (actividad de uso específico que recomienda la movilidad reducida);
  - 1-2 ejercicios de equilibrio con apoyo;
  - 5 minutos de vuelta a la calma.
- El día de tren superior usa ejercicios sin material (empuje desde la silla, flexiones contra la pared). La lista de descartes explica, por ejemplo, que la incorporación desde semi-echado se descarta por la osteoporosis.

**Caso 4 (Antonio).**
- *Asociación.* La EPOC hace que la intensidad se controle **por disnea y Borg, sin pulso** (Borg 12-13, limitado también por la cardiopatía). Además añade los ejercicios respiratorios al final de cada sesión, pone el aeróbico antes de la fuerza y lo fracciona (bicicleta estática en 2 bloques de 7 minutos).
- *Programa.* Las precauciones combinan las de la cardiopatía (medicación de rescate, signos de alarma) y las de la EPOC (inhalador).

**Caso 5 (Luis).** El cribado detecta dos contraindicaciones absolutas. El sistema no hace más preguntas: muestra los motivos y recomienda consultar al médico. Este caso prueba la salida anticipada.

**Caso 6 (Rosa).**
- *Abstracción.* Tiene 88 años, andador (movilidad muy limitada) y una prótesis de cadera. El riesgo de caídas es alto y se deduce la fragilidad.
- *Asociación.* El equilibrio pesa 21. La prótesis prohíbe la flexión profunda y la rotación de la cadera, y la movilidad reducida prohíbe el suelo y el apoyo sobre un pie.
- *Programa.* La incontinencia hace aparecer los **ejercicios de Kegel**, dosificados en contracciones de 5 s y no en repeticiones de fuerza. Para el deterioro cognitivo, las precauciones aconsejan hacer los ejercicios acompañada y con instrucciones sencillas.

**Caso 7 (Manuel).**
- *Abstracción.* Es joven (66) y está en forma. La diabetes con complicaciones (preguntas de seguimiento) añade la neuropatía y la retinopatía.
- *Asociación.* Se acumulan 7 restricciones. Por eso se **descartan sus tres preferencias**, y la salida lo explica: el footing y el tenis por alta intensidad (retinopatía) y caminar a paso ligero por marcha prolongada (neuropatía). El yoga se descarta por cabeza baja y el golf por torsión de tronco (lumbalgia). La diabetes alarga la sesión 10 minutos (nivel Mejora).
- *Programa.* El sistema recurre a Tai Chi, baile y caminar en bloques, que sí son compatibles.

**Caso 8 (Elena).** Por su condición física correspondería Mantenimiento, pero **con 85 años o más se limita a Mejora**. Además, el grupo de edad muy mayor resta 10 minutos a la sesión (de 50 a 40 min). La artritis añade la restricción de carga articular. Dos de sus tres preferencias (Tai Chi y baile) ocupan todos los bloques de actividad; el aquagym no aparece porque su duración no cabe en bloques de 14-16 minutos, la misma limitación que se observa en el caso 9.

**Caso 9 (Teresa, no usado en el desarrollo).**
- *Programa.* Nivel Mantenimiento con 45 minutos, porque es su disponibilidad máxima y se respeta por encima del nivel. Ofrece 7 días, pero se programan 5, los del nivel. El asma añade los respiratorios y la restricción de alta intensidad.
- *Observación:* la natación solo aparece el día C y el aquagym no aparece. Su duración típica (45 min) no cabe en los bloques aeróbicos de 12 minutos de los días A y B, porque un deporte solo se admite si su duración no supera el hueco en más de 10 minutos. El resultado es correcto según el conocimiento programado, pero muestra una limitación: el sistema no reorganiza la sesión para dar más tiempo a una actividad preferida (sección 7.2).

**Caso 10 (Ramón, no usado en el desarrollo).**
- *Abstracción.* Es sedentario con condición baja (0/7) y movilidad limitada, así que se deduce la fragilidad. El IMC 30,4 da obesidad.
- *Asociación.* Aunque ofrece 6 días de 90 minutos, la fragilidad fija las sesiones en 30 minutos y la obesidad pide 5 días. Es un ejemplo de resolución de conflictos: la duración la decide la prudencia y los días la condición metabólica. La insuficiencia cardiaca pone el aeróbico antes de la fuerza. La HTA prohíbe la isometría y la cabeza baja.
- *Programa.* La bicicleta estática, que es su preferencia y de la que dispone, aparece el martes y el viernes; el resto de días hace paseos cortos con ayuda, recomendados por su movilidad reducida.

En los 10 casos la duración de cada sesión coincide exactamente con la duración decidida, y ningún ejercicio programado tiene una característica prohibida (se comprueba en la lista de descartes de cada salida).

# 7. Conclusiones

## 7.1. Resultado

Hemos construido un SBC que, a partir de una entrevista de unas 20 preguntas, genera un programa semanal individualizado y justificado. Lo más importante del diseño es:

- La ontología separa el conocimiento (qué pide cada condición, qué características tiene cada ejercicio) del razonamiento (cómo se combinan). El concepto intermedio de **restricción** permite añadir ejercicios y enfermedades sin reescribir reglas.
- La resolución sigue de forma explícita la **clasificación heurística**, con un refinamiento constructivo que respeta las reglas de organización de las guías.
- Cada decisión queda **explicada** en la salida.

## 7.2. Limitaciones y trabajo futuro

- **Progresión.** El sistema genera la semana actual. Una ampliación natural sería generar la progresión de 12 semanas que proponen las guías.
- **Preferencias.** No se reorganiza la sesión para dar más tiempo a una actividad preferida que no cabe en un hueco (caso 9).
- **Pesos y umbrales.** Los pesos de la asociación (+3, +1...) y los umbrales de la puntuación de condición física son una aproximación razonable acordada con el experto simulado. Deberían validarse con profesionales reales.
- **Datos no considerados.** No se tienen en cuenta la medicación ni las preferencias horarias.

# 8. Declaración de uso de herramientas de IA generativa

- **Herramienta:** Claude (Anthropic), modelo Claude Opus 5.5, en el entorno Claude Code, diciembre de 2026.
- **Finalidad y partes:**
  1. Como **experto simulado** en la fase de conceptualización (sección 3.4), según lo propuesto en el enunciado.
  2. Como **asistente** en la redacción del código (script de la ontología y reglas CLIPS), la ejecución de los juegos de prueba y la redacción de esta memoria.
- **Revisión:** los autores han revisado el contenido de la ontología contra las fuentes, han comprobado la ejecución de todos los juegos de prueba en CLIPS 6.4 y han revisado y editado la memoria. *[Completar con la revisión realizada por el grupo.]*
- **Responsabilidad:** los autores asumen la plena responsabilidad del contenido de este trabajo.

# Anexo A. Documentación de la ontología

## A.1. Clases

{{TABLA_CLASES}}

## A.2. Propiedades

{{TABLA_PROPIEDADES}}

## A.3. Conocimiento asociado a las condiciones

{{TABLA_CONDICIONES}}

# Anexo B. Salidas de los juegos de prueba

Se reproduce, para cada caso, la entrada (respuestas en el orden en que se piden) y la parte de la salida original desde el programa hasta el final, excepto el catálogo de descripciones, que se puede consultar en los ficheros completos `salida_casoN.txt`.

{{SALIDAS}}
