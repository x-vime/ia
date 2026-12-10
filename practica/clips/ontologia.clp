;;; ---------------------------------------------------------
;;; ontologia.clp
;;; Translated by owl2clips
;;; Translated to CLIPS from ontology ontologia.ttl
;;; :Date 10/12/2026 02:02:31

(defclass ActividadFisica "Cualquier ejercicio o actividad que puede formar parte de una sesión del programa."
    (is-a USER)
    (role concrete)
    (pattern-match reactive)
    ;;; Minutos aproximados que ocupa en la sesión (con sus series o repeticiones).
    (slot duracion_bloque
        (type INTEGER)
        (create-accessor read-write))
    ;;; Documento de expertos de donde se ha extraído.
    (slot fuente
        (type STRING)
        (create-accessor read-write))
    ;;; Gasto energético aproximado en METs (Tabla IV de la guía de riesgo cardiovascular).
    (slot met
        (type FLOAT)
        (create-accessor read-write))
    ;;; Nivel de programa a partir del cual se puede proponer la actividad.
    (slot nivel_minimo
        (type SYMBOL)
        (create-accessor read-write))
    ;;; 'si' si las repeticiones se hacen con cada brazo o pierna.
    (slot por_cada_lado
        (type STRING)
        (create-accessor read-write))
    ;;; Material imprescindible para hacer la actividad.
    (multislot requiere_material
        (type INSTANCE)
        (create-accessor read-write))
    ;;; Características de riesgo de la actividad.
    (multislot tiene_caracteristica
        (type INSTANCE)
        (create-accessor read-write))
    ;;; Capacidades físicas que mejora la actividad.
    (multislot trabaja_objetivo
        (type INSTANCE)
        (create-accessor read-write))
    ;;; Zonas del cuerpo que trabaja la actividad.
    (multislot trabaja_parte
        (type INSTANCE)
        (create-accessor read-write))
    ;;; 'si' si es una actividad terapéutica que solo se propone cuando la recomienda alguna condición de la persona.
    (slot uso_especifico
        (type STRING)
        (create-accessor read-write))
    ;;; Cómo se realiza la actividad, según las guías.
    (slot descripcion
        (type STRING)
        (create-accessor read-write))
    ;;; Nombre legible.
    (slot nombre
        (type STRING)
        (create-accessor read-write))
)

(defclass ActividadDeportiva "Deporte o actividad recreativa indicada para mayores que puede sustituir o complementar a los ejercicios (natación, golf, tai chi...)."
    (is-a ActividadFisica)
    (role concrete)
    (pattern-match reactive)
)

(defclass Ejercicio "Ejercicio físico planificado y estructurado que se describe en las guías de los expertos."
    (is-a ActividadFisica)
    (role concrete)
    (pattern-match reactive)
)

(defclass EjercicioAerobico "Ejercicio de resistencia cardiorrespiratoria que moviliza grandes grupos musculares de forma continuada."
    (is-a Ejercicio)
    (role concrete)
    (pattern-match reactive)
)

(defclass EjercicioCalentamiento "Ejercicio de movilidad articular suave que inicia la sesión (inicio suave)."
    (is-a Ejercicio)
    (role concrete)
    (pattern-match reactive)
)

(defclass EjercicioEquilibrio "Ejercicio lento para mejorar la estabilidad y prevenir caídas."
    (is-a Ejercicio)
    (role concrete)
    (pattern-match reactive)
)

(defclass EjercicioFlexibilidad "Estiramiento mantenido que aumenta la amplitud de movimiento. Se usa en la vuelta a la calma."
    (is-a Ejercicio)
    (role concrete)
    (pattern-match reactive)
)

(defclass EjercicioFuerza "Ejercicio de fortalecimiento muscular con el propio peso, pesas o banda elástica."
    (is-a Ejercicio)
    (role concrete)
    (pattern-match reactive)
)

(defclass EjercicioRespiratorio "Ejercicio de control de la respiración, útil en la vuelta a la calma y en enfermedades respiratorias."
    (is-a Ejercicio)
    (role concrete)
    (pattern-match reactive)
)

(defclass Condicion "Circunstancia de salud de la persona que modifica la recomendación de ejercicio."
    (is-a USER)
    (role concrete)
    (pattern-match reactive)
    ;;; 'si' si las guías piden hacer el trabajo aeróbico antes que el de fuerza.
    (slot aerobico_antes_fuerza
        (type STRING)
        (create-accessor read-write))
    ;;; Esfuerzo percibido máximo (escala de Borg 6-20) recomendado con esta condición.
    (slot borg_maximo
        (type INTEGER)
        (create-accessor read-write))
    ;;; Características de ejercicio que la condición desaconseja.
    (multislot contraindica
        (type INSTANCE)
        (create-accessor read-write))
    ;;; Cómo la detecta el sistema: 'pregunta' (lista de enfermedades), 'complicacion-diabetes' (pregunta condicionada) o 'abstraccion' (se deduce de otros datos).
    (slot deteccion
        (type STRING)
        (create-accessor read-write))
    ;;; Número mínimo de días semanales de actividad que aconsejan las guías para esta condición.
    (slot dias_recomendados
        (type INTEGER)
        (create-accessor read-write))
    ;;; 'si' si el ejercicio aeróbico debe fraccionarse en bloques cortos con descansos.
    (slot ejercicio_intermitente
        (type STRING)
        (create-accessor read-write))
    ;;; Objetivos que la condición hace imprescindible trabajar (peso alto en la asociación heurística).
    (multislot objetivo_prioritario
        (type INSTANCE)
        (create-accessor read-write))
    ;;; Objetivos que la condición aconseja trabajar (peso medio).
    (multislot objetivo_secundario
        (type INSTANCE)
        (create-accessor read-write))
    ;;; Precauciones que se deben comunicar a la persona.
    (multislot precauciones
        (type STRING)
        (create-accessor read-write))
    ;;; Actividades especialmente indicadas para la condición.
    (multislot recomienda_actividad
        (type INSTANCE)
        (create-accessor read-write))
    ;;; Nombre legible.
    (slot nombre
        (type STRING)
        (create-accessor read-write))
)

(defclass Enfermedad "Enfermedad crónica que afecta a la elección de los ejercicios."
    (is-a Condicion)
    (role concrete)
    (pattern-match reactive)
)

(defclass EnfermedadCardiovascular "Enfermedades del corazón y de los vasos sanguíneos."
    (is-a Enfermedad)
    (role concrete)
    (pattern-match reactive)
)

(defclass EnfermedadMetabolica "Alteraciones del metabolismo (glucosa, grasas, peso corporal)."
    (is-a Enfermedad)
    (role concrete)
    (pattern-match reactive)
)

(defclass EnfermedadMusculoesqueletica "Enfermedades de huesos, articulaciones y músculos."
    (is-a Enfermedad)
    (role concrete)
    (pattern-match reactive)
)

(defclass EnfermedadNeuropsicologica "Alteraciones del estado de ánimo o de las funciones cognitivas."
    (is-a Enfermedad)
    (role concrete)
    (pattern-match reactive)
)

(defclass EnfermedadOtra "Otras enfermedades crónicas citadas por las fuentes (renal, urinaria...)."
    (is-a Enfermedad)
    (role concrete)
    (pattern-match reactive)
)

(defclass EnfermedadRespiratoria "Enfermedades crónicas del aparato respiratorio."
    (is-a Enfermedad)
    (role concrete)
    (pattern-match reactive)
)

(defclass SituacionFuncional "Circunstancia física que no es una enfermedad pero condiciona el ejercicio (caídas previas, movilidad reducida, prótesis, fragilidad)."
    (is-a Condicion)
    (role concrete)
    (pattern-match reactive)
)

(defclass EjercicioProgramado "Ejercicio o actividad concreta dentro de una sesión, con su dosificación (series, repeticiones, minutos, intensidad)."
    (is-a USER)
    (role concrete)
    (pattern-match reactive)
    ;;; Ejercicio o actividad del catálogo.
    (slot actividad
        (type SYMBOL)
        (create-accessor read-write))
    ;;; calentamiento, principal o vuelta-calma.
    (slot fase
        (type STRING)
        (create-accessor read-write))
    ;;; Indicación de intensidad (Borg, frecuencia cardiaca o carga).
    (slot intensidad_prog
        (type STRING)
        (create-accessor read-write))
    ;;; Minutos asignados.
    (slot minutos_prog
        (type INTEGER)
        (create-accessor read-write))
    ;;; Posición dentro de la sesión.
    (slot orden_en_sesion
        (type INTEGER)
        (create-accessor read-write))
    ;;; Repeticiones o segundos por serie.
    (slot repeticiones_prog
        (type STRING)
        (create-accessor read-write))
    ;;; Series (0 si es por tiempo).
    (slot series_prog
        (type INTEGER)
        (create-accessor read-write))
)

(defclass Material "Elemento necesario para hacer un ejercicio (silla, mancuernas, colchoneta, piscina...)."
    (is-a USER)
    (role concrete)
    (pattern-match reactive)
    ;;; Nombre legible.
    (slot nombre
        (type STRING)
        (create-accessor read-write))
)

(defclass NivelPrograma "Nivel del programa de ejercicio según el tiempo que la persona lleva haciendo ejercicio: inicial, mejora o mantenimiento."
    (is-a USER)
    (role concrete)
    (pattern-match reactive)
    ;;; Esfuerzo percibido máximo en la parte principal (Borg 6-20).
    (slot borg_max
        (type INTEGER)
        (create-accessor read-write))
    ;;; Esfuerzo percibido mínimo en la parte principal (Borg 6-20).
    (slot borg_min
        (type INTEGER)
        (create-accessor read-write))
    ;;; Días de ejercicio por semana de referencia para el nivel.
    (slot dias_base
        (type INTEGER)
        (create-accessor read-write))
    ;;; Minutos por sesión de referencia para el nivel.
    (slot duracion_base
        (type INTEGER)
        (create-accessor read-write))
    ;;; 1 inicial, 2 mejora, 3 mantenimiento.
    (slot orden
        (type INTEGER)
        (create-accessor read-write))
    ;;; Porcentaje máximo de la frecuencia cardiaca máxima.
    (slot porcentaje_fc_max
        (type INTEGER)
        (create-accessor read-write))
    ;;; Porcentaje mínimo de la frecuencia cardiaca máxima.
    (slot porcentaje_fc_min
        (type INTEGER)
        (create-accessor read-write))
    ;;; Repeticiones máximas por serie de fuerza.
    (slot repeticiones_max
        (type INTEGER)
        (create-accessor read-write))
    ;;; Repeticiones mínimas por serie de fuerza.
    (slot repeticiones_min
        (type INTEGER)
        (create-accessor read-write))
    ;;; Segundos que se mantiene cada estiramiento.
    (slot segundos_estiramiento
        (type INTEGER)
        (create-accessor read-write))
    ;;; Series por ejercicio de fuerza.
    (slot series
        (type INTEGER)
        (create-accessor read-write))
    ;;; Nombre legible.
    (slot nombre
        (type STRING)
        (create-accessor read-write))
)

(defclass Objetivo "Capacidad física que trabaja un ejercicio: resistencia, fuerza, equilibrio o flexibilidad."
    (is-a USER)
    (role concrete)
    (pattern-match reactive)
    ;;; Para qué sirve trabajar este objetivo.
    (slot beneficio
        (type STRING)
        (create-accessor read-write))
    ;;; Nombre legible.
    (slot nombre
        (type STRING)
        (create-accessor read-write))
)

(defclass ParteCuerpo "Zona corporal que trabaja un ejercicio. Permite alternar grupos musculares entre días."
    (is-a USER)
    (role concrete)
    (pattern-match reactive)
    ;;; superior, inferior, tronco, global o especifica. Sirve para no trabajar la fuerza del mismo grupo dos días seguidos.
    (slot zona
        (type STRING)
        (create-accessor read-write))
    ;;; Nombre legible.
    (slot nombre
        (type STRING)
        (create-accessor read-write))
)

(defclass Persona "Persona mayor de 65 años para la que se genera el programa."
    (is-a USER)
    (role concrete)
    (pattern-match reactive)
    ;;; Altura en cm.
    (slot altura
        (type INTEGER)
        (create-accessor read-write))
    ;;; Esfuerzo percibido (Borg 6-20) tras subir dos pisos o caminar 10 minutos rápido.
    (slot borg_esfuerzo_test
        (type INTEGER)
        (create-accessor read-write))
    ;;; Número de caídas en los últimos 12 meses.
    (slot caidas_ultimo_anyo
        (type INTEGER)
        (create-accessor read-write))
    ;;; Días por semana con al menos 30 minutos de actividad física.
    (slot dias_activos
        (type INTEGER)
        (create-accessor read-write))
    ;;; Días por semana que puede dedicar (3-7).
    (slot dias_disponibles
        (type INTEGER)
        (create-accessor read-write))
    ;;; Material que la persona tiene a su alcance.
    (multislot dispone_material
        (type INSTANCE)
        (create-accessor read-write))
    ;;; Edad en años.
    (slot edad
        (type INTEGER)
        (create-accessor read-write))
    ;;; Índice de masa corporal calculado.
    (slot imc
        (type FLOAT)
        (create-accessor read-write))
    ;;; Minutos máximos por sesión (30-90).
    (slot minutos_disponibles
        (type INTEGER)
        (create-accessor read-write))
    ;;; independiente, limitada o muy-limitada.
    (slot movilidad
        (type STRING)
        (create-accessor read-write))
    ;;; Enfermedades y situaciones funcionales de la persona.
    (multislot padece
        (type INSTANCE)
        (create-accessor read-write))
    ;;; Peso en kg.
    (slot peso
        (type FLOAT)
        (create-accessor read-write))
    ;;; Actividades que le gustan.
    (multislot prefiere_actividad
        (type INSTANCE)
        (create-accessor read-write))
    ;;; hombre o mujer.
    (slot sexo
        (type STRING)
        (create-accessor read-write))
    ;;; Tiempo que lleva haciendo ejercicio regular: nunca, menos-6-meses o mas-6-meses.
    (slot tiempo_ejercicio
        (type STRING)
        (create-accessor read-write))
    ;;; Nivel de programa asignado por el sistema.
    (slot tiene_nivel
        (type SYMBOL)
        (create-accessor read-write))
    ;;; Nombre legible.
    (slot nombre
        (type STRING)
        (create-accessor read-write))
)

(defclass Programa "Solución del sistema: programa semanal de sesiones adaptado a la persona."
    (is-a USER)
    (role concrete)
    (pattern-match reactive)
    ;;; Esfuerzo percibido máximo en la parte principal.
    (slot borg_objetivo_max
        (type INTEGER)
        (create-accessor read-write))
    ;;; Esfuerzo percibido mínimo en la parte principal.
    (slot borg_objetivo_min
        (type INTEGER)
        (create-accessor read-write))
    ;;; Número de sesiones semanales.
    (slot dias_semana
        (type INTEGER)
        (create-accessor read-write))
    ;;; Duración objetivo de cada sesión en minutos.
    (slot duracion_sesion
        (type INTEGER)
        (create-accessor read-write))
    ;;; Frecuencia cardiaca máxima estimada (Tanaka: 208 - 0,7·edad).
    (slot fc_maxima
        (type INTEGER)
        (create-accessor read-write))
    ;;; Límite superior de la frecuencia cardiaca de entrenamiento.
    (slot fc_objetivo_max
        (type INTEGER)
        (create-accessor read-write))
    ;;; Límite inferior de la frecuencia cardiaca de entrenamiento.
    (slot fc_objetivo_min
        (type INTEGER)
        (create-accessor read-write))
    ;;; Explicaciones de las decisiones tomadas.
    (multislot justificacion
        (type STRING)
        (create-accessor read-write))
    ;;; Nivel del programa.
    (slot nivel_programa
        (type SYMBOL)
        (create-accessor read-write))
    ;;; Persona a la que va dirigido.
    (slot programa_de
        (type SYMBOL)
        (create-accessor read-write))
    ;;; Sesiones del programa semanal.
    (multislot tiene_sesion
        (type INSTANCE)
        (create-accessor read-write))
)

(defclass Restriccion "Característica de riesgo de un ejercicio que puede estar contraindicada por una condición (alto impacto, esfuerzo isométrico...)."
    (is-a USER)
    (role concrete)
    (pattern-match reactive)
    ;;; Cómo se realiza la actividad, según las guías.
    (slot descripcion
        (type STRING)
        (create-accessor read-write))
    ;;; Nombre legible.
    (slot nombre
        (type STRING)
        (create-accessor read-write))
)

(defclass Sesion "Sesión diaria del programa, con calentamiento, parte principal y vuelta a la calma."
    (is-a USER)
    (role concrete)
    (pattern-match reactive)
    ;;; Día de la semana (lunes...domingo).
    (slot dia_semana
        (type STRING)
        (create-accessor read-write))
    ;;; Minutos totales de la sesión.
    (slot duracion_total
        (type INTEGER)
        (create-accessor read-write))
    ;;; Tipo de sesión: A (fuerza tren inferior), B (fuerza tren superior y tronco) o C (equilibrio, flexibilidad y actividad).
    (slot enfoque
        (type STRING)
        (create-accessor read-write))
    ;;; Orden de la sesión en la semana.
    (slot numero_dia
        (type INTEGER)
        (create-accessor read-write))
    ;;; Ejercicios de la sesión, ordenados.
    (multislot tiene_ejercicio
        (type INSTANCE)
        (create-accessor read-write))
)

(definstances instances
    ([AbdominalesHombros] of EjercicioFuerza
         (duracion_bloque  4)
         (fuente  "Guía HRU Málaga (cardiopatía)")
         (met  3.0)
         (nivel_minimo  [Mejora])
         (por_cada_lado  "no")
         (requiere_material  [Colchoneta])
         (tiene_caracteristica  [EnSuelo] [FlexionTronco])
         (trabaja_objetivo  [Fuerza])
         (trabaja_parte  [Abdomen])
         (descripcion  "Tumbado, despegar los hombros de la colchoneta echando aire, sin tirar del cuello, y volver.")
         (nombre  "Abdominales (despegar hombros)")
    )

    ([AbdominalesOblicuos] of EjercicioFuerza
         (duracion_bloque  4)
         (fuente  "Guía HRU Málaga (cardiopatía)")
         (met  3.0)
         (nivel_minimo  [Mejora])
         (por_cada_lado  "no")
         (requiere_material  [Colchoneta])
         (tiene_caracteristica  [EnSuelo] [FlexionTronco] [TorsionTronco])
         (trabaja_objetivo  [Fuerza])
         (trabaja_parte  [Abdomen])
         (descripcion  "Tumbado con los hombros despegados, inclinarse para tocar el tobillo del mismo lado, alternando.")
         (nombre  "Abdominales oblicuos")
    )

    ([AperturasPectoral] of EjercicioFuerza
         (duracion_bloque  4)
         (fuente  "Guía HRU Málaga (cardiopatía)")
         (met  3.0)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (requiere_material  [Mancuernas])
         (trabaja_objetivo  [Fuerza])
         (trabaja_parte  [Hombros] [Pecho])
         (descripcion  "Brazos a la altura de los hombros con los codos doblados; juntar las pesas por delante y separar.")
         (nombre  "Aperturas de pectoral")
    )

    ([ArtritisReumatoide] of EnfermedadMusculoesqueletica
         (aerobico_antes_fuerza  "no")
         (borg_maximo  14)
         (contraindica  [AltoImpacto] [CargaArticular])
         (deteccion  "pregunta")
         (dias_recomendados  3)
         (ejercicio_intermitente  "no")
         (objetivo_prioritario  [Flexibilidad] [Fuerza])
         (objetivo_secundario  [Resistencia])
         (precauciones  "Ajuste la carga de fuerza al dolor; trabaje también las manos." "En los brotes de inflamación sustituya la fuerza por movilidad suave.")
         (recomienda_actividad  [Aquagym] [Natacion])
         (nombre  "Artritis reumatoide")
    )

    ([Artrosis] of EnfermedadMusculoesqueletica
         (aerobico_antes_fuerza  "no")
         (borg_maximo  14)
         (contraindica  [AltoImpacto] [CargaArticular])
         (deteccion  "pregunta")
         (dias_recomendados  3)
         (ejercicio_intermitente  "no")
         (objetivo_prioritario  [Flexibilidad] [Fuerza])
         (objetivo_secundario  [Resistencia])
         (precauciones  "El ejercicio no debe doler: si una articulación duele, reduzca la carga." "Reducir peso es fundamental para proteger el cartílago.")
         (recomienda_actividad  [Aquagym] [BicicletaEstaticaEj] [Natacion])
         (nombre  "Artrosis")
    )

    ([Asma] of EnfermedadRespiratoria
         (aerobico_antes_fuerza  "no")
         (borg_maximo  14)
         (contraindica  [AltaIntensidad])
         (deteccion  "pregunta")
         (dias_recomendados  3)
         (ejercicio_intermitente  "no")
         (objetivo_prioritario  [Resistencia])
         (objetivo_secundario  [Flexibilidad])
         (precauciones  "Haga un calentamiento largo y evite el aire frío y seco; tenga el inhalador a mano.")
         (recomienda_actividad  [Natacion] [RespiracionDiafragmatica])
         (nombre  "Asma")
    )

    ([CaminarLinea] of EjercicioEquilibrio
         (duracion_bloque  3)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  2.0)
         (nivel_minimo  [Mejora])
         (por_cada_lado  "no")
         (trabaja_objetivo  [Equilibrio])
         (trabaja_parte  [Piernas] [Tobillos])
         (descripcion  "Caminar sobre una línea juntando el talón del pie de delante con los dedos del de atrás, cerca de una pared.")
         (nombre  "Caminar en línea recta talón-punta")
    )

    ([CardiopatiaIsquemica] of EnfermedadCardiovascular
         (aerobico_antes_fuerza  "si")
         (borg_maximo  13)
         (contraindica  [AltaIntensidad] [AltoImpacto] [EsfuerzoIsometrico])
         (deteccion  "pregunta")
         (dias_recomendados  3)
         (ejercicio_intermitente  "si")
         (objetivo_prioritario  [Resistencia])
         (objetivo_secundario  [Flexibilidad] [Fuerza])
         (precauciones  "Evite la actitud competitiva y lleve siempre la medicación de rescate." "No empiece ni continúe el ejercicio si nota dolor u opresión en el pecho, palpitaciones o mareo." "No haga ejercicio en ayunas: espere 1-2 horas después de una comida ligera." "Respete la frecuencia cardiaca indicada por su cardiólogo y controle el pulso durante la sesión.")
         (recomienda_actividad  [BicicletaEstaticaEj] [CaminarIntervalos])
         (nombre  "Cardiopatía isquémica (angina estable o infarto antiguo)")
    )

    ([CiclismoExterior] of ActividadDeportiva
         (duracion_bloque  30)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  5.0)
         (nivel_minimo  [Mejora])
         (por_cada_lado  "no")
         (requiere_material  [Bicicleta])
         (tiene_caracteristica  [RiesgoCaida])
         (trabaja_objetivo  [Resistencia])
         (trabaja_parte  [Piernas])
         (descripcion  "Paseo en bicicleta a intensidad ligera-moderada, sin impacto articular.")
         (nombre  "Ciclismo")
    )

    ([CrucesBrazos] of EjercicioCalentamiento
         (duracion_bloque  1)
         (fuente  "Guía HRU Málaga (cardiopatía)")
         (met  1.5)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (trabaja_objetivo  [Flexibilidad])
         (trabaja_parte  [Brazos] [Hombros])
         (descripcion  "Cruzar los brazos delante del cuerpo y subirlos descruzándolos; bajar cruzando.")
         (nombre  "Cruces de brazos")
    )

    ([Depresion] of EnfermedadNeuropsicologica
         (aerobico_antes_fuerza  "no")
         (borg_maximo  15)
         (deteccion  "pregunta")
         (dias_recomendados  4)
         (ejercicio_intermitente  "no")
         (objetivo_prioritario  [Resistencia])
         (objetivo_secundario  [Fuerza])
         (precauciones  "Prefiera actividades en grupo y marque objetivos fáciles de alcanzar.")
         (recomienda_actividad  [BaileAdaptado] [CaminarRitmo] [TaiChi])
         (nombre  "Depresión o ansiedad")
    )

    ([DesplazamientosLastre] of EjercicioEquilibrio
         (duracion_bloque  3)
         (fuente  "Ejercicio físico es salud")
         (met  2.0)
         (nivel_minimo  [Mantenimiento])
         (por_cada_lado  "no")
         (requiere_material  [Mancuernas])
         (tiene_caracteristica  [EquilibrioAvanzado])
         (trabaja_objetivo  [Equilibrio])
         (trabaja_parte  [CuerpoCompleto] [Piernas])
         (descripcion  "Desplazarse hacia delante, atrás y a los lados llevando un peso ligero (2-4 kg).")
         (nombre  "Desplazamientos multidireccionales con peso")
    )

    ([DeterioroCognitivo] of EnfermedadNeuropsicologica
         (aerobico_antes_fuerza  "no")
         (borg_maximo  13)
         (contraindica  [EquilibrioAvanzado] [RiesgoCaida])
         (deteccion  "pregunta")
         (dias_recomendados  3)
         (ejercicio_intermitente  "no")
         (objetivo_prioritario  [Equilibrio] [Resistencia])
         (objetivo_secundario  [Fuerza])
         (precauciones  "Haga los ejercicios acompañado y con instrucciones sencillas.")
         (recomienda_actividad  [BaileAdaptado] [TaiChi])
         (nombre  "Deterioro cognitivo leve")
    )

    ([Diabetes2] of EnfermedadMetabolica
         (aerobico_antes_fuerza  "no")
         (borg_maximo  14)
         (deteccion  "pregunta")
         (dias_recomendados  4)
         (ejercicio_intermitente  "no")
         (objetivo_prioritario  [Fuerza] [Resistencia])
         (objetivo_secundario  [Flexibilidad])
         (precauciones  "El efecto del ejercicio sobre la glucosa dura 1-2 días: no deje pasar más de dos días sin actividad." "Lleve azúcar o un zumo encima y, si puede, haga ejercicio acompañado." "Mida la glucosa antes y después: no empiece con más de 250 mg/dl (con cetonas) o 300 mg/dl; si está por debajo de 100 mg/dl tome hidratos antes." "Revise y cuide los pies a diario y use calzado con buena amortiguación.")
         (recomienda_actividad  [BicicletaEstaticaEj] [CaminarRitmo])
         (nombre  "Diabetes tipo 2")
    )

    ([DiagonalCuello] of EjercicioCalentamiento
         (duracion_bloque  1)
         (fuente  "Guía HRU Málaga (cardiopatía)")
         (met  1.5)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (trabaja_objetivo  [Flexibilidad])
         (trabaja_parte  [Cuello])
         (descripcion  "Llevar la mirada arriba a la derecha y después abajo a la izquierda; repetir en sentido contrario.")
         (nombre  "Diagonal de cuello")
    )

    ([Dislipemia] of EnfermedadMetabolica
         (aerobico_antes_fuerza  "no")
         (borg_maximo  14)
         (deteccion  "pregunta")
         (dias_recomendados  4)
         (ejercicio_intermitente  "no")
         (objetivo_prioritario  [Resistencia])
         (objetivo_secundario  [Fuerza])
         (precauciones  "El ejercicio aeróbico moderado y prolongado ayuda a bajar el colesterol LDL y subir el HDL.")
         (recomienda_actividad  [BicicletaEstaticaEj] [CaminarRitmo])
         (nombre  "Colesterol alto (dislipemia)")
    )

    ([DolorLumbar] of EnfermedadMusculoesqueletica
         (aerobico_antes_fuerza  "no")
         (borg_maximo  14)
         (contraindica  [AltoImpacto] [FlexionTronco] [TorsionTronco])
         (deteccion  "pregunta")
         (dias_recomendados  3)
         (ejercicio_intermitente  "no")
         (objetivo_prioritario  [Flexibilidad])
         (objetivo_secundario  [Fuerza])
         (precauciones  "Evite flexionar y girar la columna con carga; pare si el dolor se irradia a la pierna.")
         (recomienda_actividad  [CaminarRitmo] [Natacion])
         (nombre  "Dolor lumbar crónico o hernia discal")
    )

    ([EPOC] of EnfermedadRespiratoria
         (aerobico_antes_fuerza  "si")
         (borg_maximo  14)
         (contraindica  [AltaIntensidad] [EsfuerzoIsometrico])
         (deteccion  "pregunta")
         (dias_recomendados  3)
         (ejercicio_intermitente  "si")
         (objetivo_prioritario  [Fuerza] [Resistencia])
         (objetivo_secundario  [Flexibilidad])
         (precauciones  "Lleve el inhalador de rescate; si aumenta mucho el ahogo, pare y úselo." "No haga ejercicio en catarros o descompensaciones; con calor, baje el ritmo." "No use la frecuencia cardiaca para medir la intensidad: guíese por la sensación de ahogo y la escala de Borg.")
         (recomienda_actividad  [BicicletaEstaticaEj] [CaminarIntervalos] [RespiracionDiafragmatica])
         (nombre  "Enfermedad pulmonar obstructiva crónica (EPOC)")
    )

    ([ElevacionLateralBrazos] of EjercicioFuerza
         (duracion_bloque  4)
         (fuente  "Guía HRU Málaga (cardiopatía)")
         (met  3.0)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (requiere_material  [Mancuernas])
         (trabaja_objetivo  [Fuerza])
         (trabaja_parte  [Hombros])
         (descripcion  "Con una pesa en cada mano, subir los brazos estirados hasta la altura de los hombros y bajar.")
         (nombre  "Elevación lateral de brazos (deltoides)")
    )

    ([ElevacionLateralPierna] of EjercicioFuerza
         (duracion_bloque  4)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  3.0)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "si")
         (requiere_material  [Silla])
         (tiene_caracteristica  [ApoyoMonopodal])
         (trabaja_objetivo  [Equilibrio] [Fuerza])
         (trabaja_parte  [Cadera])
         (descripcion  "Agarrado a una silla, separar la pierna estirada hacia el lado 15-20 cm y bajar despacio.")
         (nombre  "Elevación lateral de pierna")
    )

    ([ElevacionTalones] of EjercicioCalentamiento
         (duracion_bloque  1)
         (fuente  "Guía HRU Málaga (cardiopatía)")
         (met  1.5)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (trabaja_objetivo  [Flexibilidad])
         (trabaja_parte  [Piernas] [Tobillos])
         (descripcion  "De pie, con los pies alineados con la cadera, subir y bajar los talones despacio.")
         (nombre  "Elevación de talones")
    )

    ([EstiramientoCuadricepsPie] of EjercicioFlexibilidad
         (duracion_bloque  2)
         (fuente  "Guía HRU Málaga (cardiopatía)")
         (met  1.5)
         (nivel_minimo  [Mejora])
         (por_cada_lado  "si")
         (requiere_material  [Silla])
         (tiene_caracteristica  [ApoyoMonopodal])
         (trabaja_objetivo  [Flexibilidad])
         (trabaja_parte  [Piernas])
         (descripcion  "Apoyado en una silla, coger el pie y llevar el talón hacia el glúteo.")
         (nombre  "Estiramiento de cuádriceps de pie")
    )

    ([EstiramientoCuadricepsTumbado] of EjercicioFlexibilidad
         (duracion_bloque  2)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  1.5)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "si")
         (requiere_material  [Colchoneta])
         (tiene_caracteristica  [EnSuelo])
         (trabaja_objetivo  [Flexibilidad])
         (trabaja_parte  [Piernas])
         (descripcion  "Tumbado de lado, llevar el talón de la pierna de arriba al glúteo (con toalla si no se llega).")
         (nombre  "Estiramiento de cuádriceps tumbado de lado")
    )

    ([EstiramientoIsquiosBanco] of EjercicioFlexibilidad
         (duracion_bloque  2)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  1.5)
         (nivel_minimo  [Mejora])
         (por_cada_lado  "si")
         (tiene_caracteristica  [FlexionCaderaProfunda])
         (trabaja_objetivo  [Flexibilidad])
         (trabaja_parte  [Piernas])
         (descripcion  "Sentado de lado en un banco con una pierna estirada encima, inclinarse hacia delante desde la cadera.")
         (nombre  "Estiramiento de isquiotibiales en banco")
    )

    ([EstiramientoIsquiosSilla] of EjercicioFlexibilidad
         (duracion_bloque  2)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  1.5)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (requiere_material  [Silla])
         (trabaja_objetivo  [Flexibilidad])
         (trabaja_parte  [Piernas])
         (descripcion  "Detrás de una silla, agarrado al respaldo, inclinar el cuerpo flexionando las caderas con la espalda recta.")
         (nombre  "Estiramiento de isquiotibiales de pie")
    )

    ([EstiramientoLateralSentado] of EjercicioFlexibilidad
         (duracion_bloque  2)
         (fuente  "Sentido común (validado con el experto simulado)")
         (met  1.5)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "si")
         (requiere_material  [Silla])
         (trabaja_objetivo  [Flexibilidad])
         (trabaja_parte  [Espalda] [Hombros])
         (descripcion  "Sentado con la espalda recta, subir un brazo por encima de la cabeza e inclinarse suavemente hacia el lado contrario.")
         (nombre  "Estiramiento lateral sentado")
    )

    ([EstiramientoMunecas] of EjercicioFlexibilidad
         (duracion_bloque  2)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  1.5)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (trabaja_objetivo  [Flexibilidad])
         (trabaja_parte  [Brazos])
         (descripcion  "Manos juntas en posición de oración; subir los codos hasta que los antebrazos queden paralelos al suelo.")
         (nombre  "Estiramiento de muñecas")
    )

    ([EstiramientoPantorrillas] of EjercicioFlexibilidad
         (duracion_bloque  2)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  1.5)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "si")
         (trabaja_objetivo  [Flexibilidad])
         (trabaja_parte  [Piernas] [Tobillos])
         (descripcion  "Con las manos en la pared, adelantar una pierna y dejar la otra atrás con el talón apoyado.")
         (nombre  "Estiramiento de pantorrillas")
    )

    ([EstiramientoPectoral] of EjercicioFlexibilidad
         (duracion_bloque  2)
         (fuente  "Guía HRU Málaga (cardiopatía)")
         (met  1.5)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (trabaja_objetivo  [Flexibilidad])
         (trabaja_parte  [Hombros] [Pecho])
         (descripcion  "Con las manos entrelazadas en la nuca, abrir y cerrar los codos.")
         (nombre  "Estiramiento de pectorales")
    )

    ([EstiramientoTobillos] of EjercicioFlexibilidad
         (duracion_bloque  2)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  1.5)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (requiere_material  [Silla])
         (trabaja_objetivo  [Flexibilidad])
         (trabaja_parte  [Tobillos])
         (descripcion  "Sentado y reclinado, estirar las piernas y llevar los dedos de los pies hacia uno mismo y después hacia fuera.")
         (nombre  "Estiramiento de tobillos")
    )

    ([EstiramientoTricepsToalla] of EjercicioFlexibilidad
         (duracion_bloque  2)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  1.5)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "si")
         (requiere_material  [Toalla])
         (trabaja_objetivo  [Flexibilidad])
         (trabaja_parte  [Brazos] [Hombros])
         (descripcion  "Sujetar una toalla por detrás de la espalda con una mano arriba y otra abajo y acercar las manos.")
         (nombre  "Estiramiento de tríceps con toalla")
    )

    ([ExtensionCadera] of EjercicioFuerza
         (duracion_bloque  4)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  3.0)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "si")
         (requiere_material  [Silla])
         (tiene_caracteristica  [ApoyoMonopodal])
         (trabaja_objetivo  [Equilibrio] [Fuerza])
         (trabaja_parte  [Cadera])
         (descripcion  "Inclinado unos 45º sobre una mesa o silla, elevar la pierna estirada hacia atrás y bajar despacio.")
         (nombre  "Extensión de cadera")
    )

    ([ExtensionHombros] of EjercicioCalentamiento
         (duracion_bloque  1)
         (fuente  "Guía HRU Málaga (cardiopatía)")
         (met  1.5)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (trabaja_objetivo  [Flexibilidad])
         (trabaja_parte  [Hombros])
         (descripcion  "Entrelazar las manos detrás del cuerpo con los brazos extendidos y separarlas de la espalda.")
         (nombre  "Extensión de hombros")
    )

    ([ExtensionRodilla] of EjercicioFuerza
         (duracion_bloque  4)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  3.0)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "si")
         (requiere_material  [Silla])
         (trabaja_objetivo  [Fuerza])
         (trabaja_parte  [Piernas])
         (descripcion  "Sentado, extender una pierna hasta dejarla paralela al suelo, flexionar el pie hacia la cabeza y bajar despacio.")
         (nombre  "Extensión de rodilla sentado")
    )

    ([ExtensionTriceps] of EjercicioFuerza
         (duracion_bloque  4)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  3.0)
         (nivel_minimo  [Mejora])
         (por_cada_lado  "si")
         (requiere_material  [Mancuernas])
         (trabaja_objetivo  [Fuerza])
         (trabaja_parte  [Brazos])
         (descripcion  "Con la pesa sobre la cabeza, bajarla detrás de la nuca doblando el codo y volver a estirar.")
         (nombre  "Extensión de tríceps")
    )

    ([FlexionBiceps] of EjercicioFuerza
         (duracion_bloque  4)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  3.0)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (requiere_material  [Mancuernas])
         (trabaja_objetivo  [Fuerza])
         (trabaja_parte  [Brazos])
         (descripcion  "Sentado o de pie, con una pesa en cada mano, doblar los codos llevando las manos hacia los hombros.")
         (nombre  "Flexión de bíceps")
    )

    ([FlexionCaderaPie] of EjercicioFuerza
         (duracion_bloque  4)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  3.0)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "si")
         (requiere_material  [Silla])
         (tiene_caracteristica  [ApoyoMonopodal] [FlexionCaderaProfunda])
         (trabaja_objetivo  [Equilibrio] [Fuerza])
         (trabaja_parte  [Cadera])
         (descripcion  "Agarrado a una silla, elevar la rodilla hacia el pecho sin doblar la cintura.")
         (nombre  "Flexión de cadera de pie")
    )

    ([FlexionHombrosCalentamiento] of EjercicioCalentamiento
         (duracion_bloque  1)
         (fuente  "Guía HRU Málaga (cardiopatía)")
         (met  1.5)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (trabaja_objetivo  [Flexibilidad])
         (trabaja_parte  [Hombros])
         (descripcion  "Cruzar las manos sobre la cabeza y extender los codos llevando las palmas hacia el techo.")
         (nombre  "Flexión de hombros")
    )

    ([FlexionPlantar] of EjercicioFuerza
         (duracion_bloque  4)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  3.0)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (requiere_material  [Silla])
         (trabaja_objetivo  [Equilibrio] [Fuerza])
         (trabaja_parte  [Piernas] [Tobillos])
         (descripcion  "De pie, agarrado al respaldo de una silla, ponerse de puntillas, mantener 3 segundos y bajar despacio.")
         (nombre  "Flexión plantar (ponerse de puntillas)")
    )

    ([FlexionPlantarSinApoyo] of EjercicioEquilibrio
         (duracion_bloque  3)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  2.0)
         (nivel_minimo  [Mejora])
         (por_cada_lado  "no")
         (requiere_material  [Silla])
         (tiene_caracteristica  [EquilibrioAvanzado])
         (trabaja_objetivo  [Equilibrio])
         (trabaja_parte  [Tobillos])
         (descripcion  "Ponerse de puntillas sin agarrarse (con la silla cerca por seguridad).")
         (nombre  "Flexión plantar sin sujeción")
    )

    ([FlexionRodilla] of EjercicioFuerza
         (duracion_bloque  4)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  3.0)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "si")
         (requiere_material  [Silla])
         (tiene_caracteristica  [ApoyoMonopodal])
         (trabaja_objetivo  [Equilibrio] [Fuerza])
         (trabaja_parte  [Piernas])
         (descripcion  "Agarrado a una silla, doblar la rodilla llevando el talón hacia el glúteo sin mover el muslo.")
         (nombre  "Flexión de rodilla de pie")
    )

    ([FlexionesPared] of EjercicioFuerza
         (duracion_bloque  4)
         (fuente  "Sentido común (validado con el experto simulado)")
         (met  3.0)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (trabaja_objetivo  [Fuerza])
         (trabaja_parte  [Brazos] [Pecho])
         (descripcion  "De pie frente a la pared, apoyar las manos a la altura del pecho y doblar los codos acercando el cuerpo.")
         (nombre  "Flexiones contra la pared")
    )

    ([FondosSilla] of EjercicioFuerza
         (duracion_bloque  4)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  3.0)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (requiere_material  [Silla])
         (trabaja_objetivo  [Fuerza])
         (trabaja_parte  [Brazos] [Hombros])
         (descripcion  "Sentado en una silla con brazos, agarrarse a ellos y empujar hasta despegar el cuerpo del asiento; mantener 1 s y bajar despacio inspirando.")
         (nombre  "Empuje desde los brazos de la silla")
    )

    ([FootingSuave] of ActividadDeportiva
         (duracion_bloque  25)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  7.0)
         (nivel_minimo  [Mantenimiento])
         (por_cada_lado  "no")
         (tiene_caracteristica  [AltaIntensidad] [AltoImpacto])
         (trabaja_objetivo  [Resistencia])
         (trabaja_parte  [Piernas])
         (descripcion  "Carrera suave; requiere entrenamiento previo, buen calzado y terreno adecuado.")
         (nombre  "Footing suave")
    )

    ([Fragilidad] of SituacionFuncional
         (aerobico_antes_fuerza  "no")
         (borg_maximo  12)
         (contraindica  [AltaIntensidad] [AltoImpacto] [EquilibrioAvanzado])
         (deteccion  "abstraccion")
         (dias_recomendados  3)
         (ejercicio_intermitente  "si")
         (objetivo_prioritario  [Equilibrio] [Fuerza])
         (objetivo_secundario  [Resistencia])
         (precauciones  "Los ejercicios de fuerza son los más eficaces para recuperar autonomía." "Progrese muy poco a poco: empiece con 5-10 minutos de aeróbico y súbalo hasta 15-30 minutos.")
         (recomienda_actividad  [LevantarseSilla] [PaseoCorto])
         (nombre  "Fragilidad")
    )

    ([GirosCintura] of EjercicioCalentamiento
         (duracion_bloque  1)
         (fuente  "Guía HRU Málaga (cardiopatía)")
         (met  1.5)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (tiene_caracteristica  [TorsionTronco])
         (trabaja_objetivo  [Flexibilidad])
         (trabaja_parte  [Cadera] [Espalda])
         (descripcion  "Con las manos en la cintura, hacer círculos amplios con la cadera alternando el sentido.")
         (nombre  "Giros de cintura")
    )

    ([Golf] of ActividadDeportiva
         (duracion_bloque  40)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  4.5)
         (nivel_minimo  [Mejora])
         (por_cada_lado  "no")
         (requiere_material  [PalosGolf])
         (tiene_caracteristica  [MarchaProlongada] [TorsionTronco])
         (trabaja_objetivo  [Flexibilidad] [Resistencia])
         (trabaja_parte  [CuerpoCompleto])
         (descripcion  "Deporte adecuado si hay buena movilidad de hombros y cadera; caminar entre hoyos añade trabajo aeróbico.")
         (nombre  "Golf")
    )

    ([Hipertension] of EnfermedadCardiovascular
         (aerobico_antes_fuerza  "no")
         (borg_maximo  13)
         (contraindica  [AltaIntensidad] [CabezaBaja] [EsfuerzoIsometrico])
         (deteccion  "pregunta")
         (dias_recomendados  4)
         (ejercicio_intermitente  "no")
         (objetivo_prioritario  [Resistencia])
         (objetivo_secundario  [Flexibilidad] [Fuerza])
         (precauciones  "Alargue la vuelta a la calma si toma fármacos vasodilatadores." "No contenga la respiración al hacer fuerza (evite la maniobra de Valsalva): suelte el aire al hacer el esfuerzo." "No haga ejercicio si la tensión en reposo supera 160/100 mmHg." "Si toma betabloqueantes la frecuencia cardiaca no sube: guíese por la escala de Borg.")
         (recomienda_actividad  [BicicletaEstaticaEj] [CaminarRitmo] [Natacion])
         (nombre  "Hipertensión arterial controlada")
    )

    ([HistorialCaidas] of SituacionFuncional
         (aerobico_antes_fuerza  "no")
         (borg_maximo  14)
         (contraindica  [AltoImpacto] [EquilibrioAvanzado] [RiesgoCaida])
         (deteccion  "abstraccion")
         (dias_recomendados  3)
         (ejercicio_intermitente  "no")
         (objetivo_prioritario  [Equilibrio] [Fuerza])
         (objetivo_secundario  [Resistencia])
         (precauciones  "Haga los ejercicios de equilibrio junto a una silla estable o con alguien cerca." "Revise el hogar: buena iluminación, alfombras fijas y pasillos despejados.")
         (recomienda_actividad  [BicicletaEstaticaEj] [LevantarseSilla] [TaiChi])
         (nombre  "Caídas en el último año")
    )

    ([IncontinenciaUrinaria] of EnfermedadOtra
         (aerobico_antes_fuerza  "no")
         (borg_maximo  15)
         (contraindica  [AltoImpacto])
         (deteccion  "pregunta")
         (dias_recomendados  3)
         (ejercicio_intermitente  "no")
         (objetivo_prioritario  [Equilibrio])
         (objetivo_secundario  [Fuerza])
         (precauciones  "Haga los ejercicios de suelo pélvico (Kegel) todos los días.")
         (recomienda_actividad  [Kegel])
         (nombre  "Incontinencia urinaria")
    )

    ([IncorporacionSemiechado] of EjercicioFuerza
         (duracion_bloque  4)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  3.0)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (requiere_material  [Silla])
         (tiene_caracteristica  [FlexionTronco])
         (trabaja_objetivo  [Fuerza])
         (trabaja_parte  [Abdomen])
         (descripcion  "Sentado al borde de la silla con un cojín en el respaldo, recostarse y levantar la parte superior del cuerpo sin ayudarse de las manos, con la espalda recta.")
         (nombre  "Incorporación desde semi-echado")
    )

    ([InsuficienciaCardiaca] of EnfermedadCardiovascular
         (aerobico_antes_fuerza  "si")
         (borg_maximo  12)
         (contraindica  [AltaIntensidad] [AltoImpacto] [CabezaBaja] [EsfuerzoIsometrico])
         (deteccion  "pregunta")
         (dias_recomendados  3)
         (ejercicio_intermitente  "si")
         (objetivo_prioritario  [Resistencia])
         (objetivo_secundario  [Fuerza])
         (precauciones  "La frecuencia cardiaca en reposo debería ser menor de 70 latidos por minuto." "No haga ejercicio si ha ganado más de 2 kg en 1-3 días o si nota más ahogo en reposo.")
         (recomienda_actividad  [BicicletaEstaticaEj] [CaminarIntervalos])
         (nombre  "Insuficiencia cardiaca estable")
    )

    ([InsuficienciaRenal] of EnfermedadOtra
         (aerobico_antes_fuerza  "no")
         (borg_maximo  13)
         (contraindica  [AltaIntensidad])
         (deteccion  "pregunta")
         (dias_recomendados  3)
         (ejercicio_intermitente  "no")
         (objetivo_prioritario  [Resistencia])
         (objetivo_secundario  [Fuerza])
         (precauciones  "Evite deshidratarse y consulte con su nefrólogo la cantidad de líquido que puede beber.")
         (recomienda_actividad  [CaminarRitmo])
         (nombre  "Insuficiencia renal crónica")
    )

    ([LateralizacionCuello] of EjercicioCalentamiento
         (duracion_bloque  1)
         (fuente  "Guía HRU Málaga (cardiopatía)")
         (met  1.5)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (trabaja_objetivo  [Flexibilidad])
         (trabaja_parte  [Cuello])
         (descripcion  "Con los hombros relajados, acercar la oreja al hombro, volver al centro y repetir al otro lado.")
         (nombre  "Lateralización de cuello")
    )

    ([LateralizacionTronco] of EjercicioCalentamiento
         (duracion_bloque  1)
         (fuente  "Guía HRU Málaga (cardiopatía)")
         (met  1.5)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "si")
         (trabaja_objetivo  [Flexibilidad])
         (trabaja_parte  [Espalda])
         (descripcion  "Inclinar el tronco a un lado cogiendo aire y volver al centro echándolo.")
         (nombre  "Lateralización de tronco")
    )

    ([LevantarseSillaRapido] of EjercicioFuerza
         (duracion_bloque  4)
         (fuente  "Ejercicio físico es salud")
         (met  3.0)
         (nivel_minimo  [Mantenimiento])
         (por_cada_lado  "no")
         (requiere_material  [Silla])
         (trabaja_objetivo  [Fuerza])
         (trabaja_parte  [Cadera] [Piernas])
         (descripcion  "Levantarse de la silla lo más rápido posible con control y sentarse despacio.")
         (nombre  "Levantarse de la silla con rapidez (potencia)")
    )

    ([LevantarseSinManos] of EjercicioEquilibrio
         (duracion_bloque  3)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  2.0)
         (nivel_minimo  [Mejora])
         (por_cada_lado  "no")
         (requiere_material  [Silla])
         (trabaja_objetivo  [Equilibrio] [Fuerza])
         (trabaja_parte  [Cadera] [Piernas])
         (descripcion  "Levantarse y sentarse en una silla con los brazos cruzados sobre el pecho.")
         (nombre  "Levantarse de la silla sin usar las manos")
    )

    ([MarchaDirecciones] of EjercicioAerobico
         (duracion_bloque  10)
         (fuente  "Ejercicio físico es salud")
         (met  3.0)
         (nivel_minimo  [Mejora])
         (por_cada_lado  "no")
         (trabaja_objetivo  [Equilibrio] [Resistencia])
         (trabaja_parte  [Piernas])
         (descripcion  "Bloques de marcha hacia delante, de lado y hacia atrás cambiando el ritmo, en un espacio sin obstáculos.")
         (nombre  "Caminar en distintas direcciones y ritmos")
    )

    ([MarchaSuave] of EjercicioCalentamiento
         (duracion_bloque  3)
         (fuente  "Guía riesgo cardiovascular SEH-LELHA")
         (met  2.0)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (trabaja_objetivo  [Flexibilidad])
         (trabaja_parte  [CuerpoCompleto] [Piernas])
         (descripcion  "Caminar despacio o marcar el paso en el sitio aumentando poco a poco el ritmo.")
         (nombre  "Marcha suave en el sitio o paseo lento")
    )

    ([MovilidadReducida] of SituacionFuncional
         (aerobico_antes_fuerza  "no")
         (borg_maximo  13)
         (contraindica  [AltoImpacto] [ApoyoMonopodal] [CargaArticular] [EnSuelo] [MarchaProlongada] [RiesgoCaida])
         (deteccion  "abstraccion")
         (dias_recomendados  3)
         (ejercicio_intermitente  "si")
         (objetivo_prioritario  [Equilibrio] [Fuerza])
         (objetivo_secundario  [Flexibilidad])
         (precauciones  "Use el bastón o andador en los desplazamientos y haga los ejercicios sentado o con apoyo." "Varios paseos cortos al día son mejor que uno largo; pare antes de cansarse.")
         (recomienda_actividad  [LevantarseSilla] [PaseoCorto])
         (nombre  "Movilidad reducida")
    )

    ([MovilidadTobillos] of EjercicioCalentamiento
         (duracion_bloque  1)
         (fuente  "Guía HRU Málaga (cardiopatía)")
         (met  1.0)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (requiere_material  [Silla])
         (trabaja_objetivo  [Flexibilidad])
         (trabaja_parte  [Tobillos])
         (descripcion  "Sentado, flexionar y extender los tobillos y hacer círculos con los pies.")
         (nombre  "Movilidad de tobillos sentado")
    )

    ([NeuropatiaPeriferica] of EnfermedadMetabolica
         (aerobico_antes_fuerza  "no")
         (borg_maximo  14)
         (contraindica  [AltoImpacto] [MarchaProlongada])
         (deteccion  "complicacion-diabetes")
         (dias_recomendados  3)
         (ejercicio_intermitente  "no")
         (objetivo_prioritario  [Equilibrio])
         (precauciones  "Evite carreras y saltos; revise los pies después de cada sesión.")
         (recomienda_actividad  [Aquagym] [BicicletaEstaticaEj] [Natacion])
         (nombre  "Neuropatía periférica (pérdida de sensibilidad en los pies)")
    )

    ([Obesidad] of EnfermedadMetabolica
         (aerobico_antes_fuerza  "no")
         (borg_maximo  14)
         (contraindica  [AltoImpacto] [CargaArticular])
         (deteccion  "abstraccion")
         (dias_recomendados  5)
         (ejercicio_intermitente  "si")
         (objetivo_prioritario  [Resistencia])
         (objetivo_secundario  [Fuerza])
         (precauciones  "Al principio haga el aeróbico en bloques cortos y aumente antes la duración que la intensidad." "Combine el ejercicio con una dieta adecuada: es la forma más eficaz de perder peso.")
         (recomienda_actividad  [Aquagym] [BicicletaEstaticaEj] [CaminarRitmo] [Natacion])
         (nombre  "Obesidad (IMC ≥ 30)")
    )

    ([Osteoporosis] of EnfermedadMusculoesqueletica
         (aerobico_antes_fuerza  "no")
         (borg_maximo  14)
         (contraindica  [AltoImpacto] [FlexionTronco] [RiesgoCaida] [TorsionTronco])
         (deteccion  "pregunta")
         (dias_recomendados  3)
         (ejercicio_intermitente  "no")
         (objetivo_prioritario  [Equilibrio] [Fuerza])
         (objetivo_secundario  [Resistencia])
         (precauciones  "Mantenga la espalda recta en todos los ejercicios y evite doblar o girar la columna con carga.")
         (recomienda_actividad  [CaminarRitmo] [TaiChi])
         (nombre  "Osteoporosis")
    )

    ([PataCojaApoyo] of EjercicioEquilibrio
         (duracion_bloque  3)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  2.0)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "si")
         (requiere_material  [Silla])
         (tiene_caracteristica  [ApoyoMonopodal])
         (trabaja_objetivo  [Equilibrio])
         (trabaja_parte  [Piernas] [Tobillos])
         (descripcion  "Agarrado a una silla, mantenerse sobre una pierna y después sobre la otra.")
         (nombre  "Apoyo sobre un pie con sujeción")
    )

    ([PataCojaSinApoyo] of EjercicioEquilibrio
         (duracion_bloque  3)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  2.0)
         (nivel_minimo  [Mantenimiento])
         (por_cada_lado  "si")
         (tiene_caracteristica  [ApoyoMonopodal] [EquilibrioAvanzado])
         (trabaja_objetivo  [Equilibrio])
         (trabaja_parte  [Piernas] [Tobillos])
         (descripcion  "Mantenerse sobre una pierna sin agarrarse; como progresión, con los ojos cerrados y alguien cerca.")
         (nombre  "Apoyo sobre un pie sin sujeción")
    )

    ([PedaleoTumbado] of EjercicioFuerza
         (duracion_bloque  4)
         (fuente  "Guía HRU Málaga (cardiopatía)")
         (met  3.0)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (requiere_material  [Colchoneta])
         (tiene_caracteristica  [EnSuelo])
         (trabaja_objetivo  [Fuerza])
         (trabaja_parte  [Abdomen] [Piernas])
         (descripcion  "Tumbado, flexionar y extender las piernas de forma alterna y coordinada sin contener la respiración.")
         (nombre  "Flexo-extensión alterna de piernas tumbado")
    )

    ([PesasTobillo] of Material
         (nombre  "Pesas de tobillo")
    )

    ([Petanca] of ActividadDeportiva
         (duracion_bloque  25)
         (fuente  "Ayuntamiento de Madrid")
         (met  2.5)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (trabaja_objetivo  [Equilibrio])
         (trabaja_parte  [Brazos] [CuerpoCompleto])
         (descripcion  "Deporte suave y social adecuado para mayores con limitaciones leves.")
         (nombre  "Petanca")
    )

    ([PosicionSemitandem] of EjercicioEquilibrio
         (duracion_bloque  3)
         (fuente  "Ejercicio físico es salud")
         (met  2.0)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (requiere_material  [Silla])
         (trabaja_objetivo  [Equilibrio])
         (trabaja_parte  [Piernas] [Tobillos])
         (descripcion  "Con apoyo en la silla, colocar un pie delante del otro (medio pie o talón con punta) y mantener la posición.")
         (nombre  "Posición tándem y semitándem")
    )

    ([ProtesisCadera] of SituacionFuncional
         (aerobico_antes_fuerza  "no")
         (borg_maximo  15)
         (contraindica  [FlexionCaderaProfunda] [RotacionCadera])
         (deteccion  "abstraccion")
         (dias_recomendados  3)
         (ejercicio_intermitente  "no")
         (objetivo_secundario  [Fuerza])
         (precauciones  "No cruce las piernas ni doble la cadera más de 90 grados; consulte con su traumatólogo antes de ejercitar las piernas.")
         (nombre  "Prótesis de cadera")
    )

    ([Puente] of EjercicioFuerza
         (duracion_bloque  4)
         (fuente  "Guía HRU Málaga (cardiopatía)")
         (met  3.0)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (requiere_material  [Colchoneta])
         (tiene_caracteristica  [EnSuelo])
         (trabaja_objetivo  [Fuerza])
         (trabaja_parte  [Cadera] [Espalda])
         (descripcion  "Tumbado boca arriba con las rodillas dobladas, subir la cadera separando los glúteos del suelo y bajar.")
         (nombre  "Puente de glúteos")
    )

    ([RemoBanda] of EjercicioFuerza
         (duracion_bloque  4)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  3.0)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (requiere_material  [BandaElastica] [Silla])
         (trabaja_objetivo  [Fuerza])
         (trabaja_parte  [Brazos] [Espalda])
         (descripcion  "Sentado, con la banda sujeta delante, tirar de ella llevando los codos atrás y juntando las escápulas.")
         (nombre  "Remo con banda elástica")
    )

    ([RespiracionBrazos] of EjercicioRespiratorio
         (duracion_bloque  2)
         (fuente  "Guía HRU Málaga (cardiopatía)")
         (met  1.5)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (trabaja_objetivo  [Flexibilidad] [Resistencia])
         (trabaja_parte  [Hombros] [Pecho])
         (descripcion  "Subir los brazos cogiendo aire y bajarlos soltándolo despacio, coordinando el movimiento con la respiración.")
         (nombre  "Respiración con elevación de brazos")
    )

    ([RetinopatiaDiabetica] of EnfermedadMetabolica
         (aerobico_antes_fuerza  "no")
         (borg_maximo  13)
         (contraindica  [AltaIntensidad] [AltoImpacto] [CabezaBaja] [EsfuerzoIsometrico])
         (deteccion  "complicacion-diabetes")
         (dias_recomendados  3)
         (ejercicio_intermitente  "no")
         (precauciones  "Evite movimientos bruscos de cabeza, saltos y esfuerzos que suban mucho la tensión; consulte con su oftalmólogo.")
         (nombre  "Retinopatía diabética")
    )

    ([RotacionDobleCadera] of EjercicioFlexibilidad
         (duracion_bloque  2)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  1.5)
         (nivel_minimo  [Mejora])
         (por_cada_lado  "no")
         (requiere_material  [Colchoneta])
         (tiene_caracteristica  [EnSuelo] [RotacionCadera])
         (trabaja_objetivo  [Flexibilidad])
         (trabaja_parte  [Cadera] [Espalda])
         (descripcion  "Boca arriba con las rodillas dobladas y juntas, dejarlas caer hacia un lado y después al otro.")
         (nombre  "Rotación doble de cadera")
    )

    ([RotacionHombrosSuelo] of EjercicioFlexibilidad
         (duracion_bloque  2)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  1.5)
         (nivel_minimo  [Mejora])
         (por_cada_lado  "no")
         (requiere_material  [Colchoneta])
         (tiene_caracteristica  [EnSuelo])
         (trabaja_objetivo  [Flexibilidad])
         (trabaja_parte  [Hombros])
         (descripcion  "Tumbado con los codos doblados en ángulo recto, girar los brazos hacia la cabeza y hacia la cadera.")
         (nombre  "Rotación de hombros tumbado")
    )

    ([RotacionesCadera] of EjercicioCalentamiento
         (duracion_bloque  1)
         (fuente  "Guía HRU Málaga (cardiopatía)")
         (met  2.0)
         (nivel_minimo  [Mejora])
         (por_cada_lado  "no")
         (tiene_caracteristica  [FlexionCaderaProfunda] [FlexionTronco])
         (trabaja_objetivo  [Flexibilidad])
         (trabaja_parte  [Cadera] [Espalda])
         (descripcion  "Tocar con una mano el tobillo contrario, alternando ambos lados.")
         (nombre  "Rotaciones de cadera")
    )

    ([RotadoresHombro] of EjercicioCalentamiento
         (duracion_bloque  1)
         (fuente  "Guía HRU Málaga (cardiopatía)")
         (met  1.5)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "si")
         (trabaja_objetivo  [Flexibilidad])
         (trabaja_parte  [Hombros])
         (descripcion  "Un brazo por arriba y otro por abajo para unir las manos a la espalda (con una toalla o pica si no se llega).")
         (nombre  "Rotadores de hombro")
    )

    ([Senderismo] of ActividadDeportiva
         (duracion_bloque  40)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  5.0)
         (nivel_minimo  [Mantenimiento])
         (por_cada_lado  "no")
         (tiene_caracteristica  [MarchaProlongada] [RiesgoCaida])
         (trabaja_objetivo  [Fuerza] [Resistencia])
         (trabaja_parte  [Piernas])
         (descripcion  "Caminar por el campo a ritmo moderado y en grupo.")
         (nombre  "Senderismo")
    )

    ([SentadillaParcial] of EjercicioFuerza
         (duracion_bloque  4)
         (fuente  "Guía HRU Málaga (cardiopatía)")
         (met  3.0)
         (nivel_minimo  [Mejora])
         (por_cada_lado  "no")
         (tiene_caracteristica  [CargaArticular])
         (trabaja_objetivo  [Fuerza])
         (trabaja_parte  [Cadera] [Piernas])
         (descripcion  "De pie con las piernas a la anchura de la cadera, flexionar como para sentarse y volver a subir.")
         (nombre  "Sentadilla parcial")
    )

    ([SubirEscaleras] of EjercicioAerobico
         (duracion_bloque  10)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  4.5)
         (nivel_minimo  [Mejora])
         (por_cada_lado  "no")
         (requiere_material  [Escaleras])
         (tiene_caracteristica  [CargaArticular])
         (trabaja_objetivo  [Fuerza] [Resistencia])
         (trabaja_parte  [Piernas])
         (descripcion  "Subir y bajar un tramo de escaleras con moderación, agarrado a la barandilla.")
         (nombre  "Subir y bajar escaleras")
    )

    ([TenisDobles] of ActividadDeportiva
         (duracion_bloque  40)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  5.0)
         (nivel_minimo  [Mantenimiento])
         (por_cada_lado  "no")
         (tiene_caracteristica  [AltaIntensidad] [AltoImpacto])
         (trabaja_objetivo  [Resistencia])
         (trabaja_parte  [CuerpoCompleto])
         (descripcion  "Tenis por parejas controlando la intensidad del juego.")
         (nombre  "Tenis (dobles)")
    )

    ([TransferenciaPeso] of EjercicioEquilibrio
         (duracion_bloque  3)
         (fuente  "Ejercicio físico es salud")
         (met  2.0)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (requiere_material  [Silla])
         (trabaja_objetivo  [Equilibrio])
         (trabaja_parte  [Piernas])
         (descripcion  "De pie junto a una silla, pasar el peso del cuerpo de una pierna a otra despacio.")
         (nombre  "Transferencias de peso")
    )

    ([TrapeciosCandelabro] of EjercicioFuerza
         (duracion_bloque  4)
         (fuente  "Guía HRU Málaga (cardiopatía)")
         (met  3.0)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (requiere_material  [Mancuernas])
         (trabaja_objetivo  [Fuerza])
         (trabaja_parte  [Espalda] [Hombros])
         (descripcion  "Con los brazos en candelabro, juntarlos por delante de la cara y llevarlos atrás sin pasar la línea de los hombros.")
         (nombre  "Brazos en candelabro (trapecios)")
    )

    ([YogaSuave] of ActividadDeportiva
         (duracion_bloque  30)
         (fuente  "Ejercicio físico es salud")
         (met  2.5)
         (nivel_minimo  [Mejora])
         (por_cada_lado  "no")
         (requiere_material  [Colchoneta])
         (tiene_caracteristica  [CabezaBaja] [EnSuelo])
         (trabaja_objetivo  [Equilibrio] [Flexibilidad] [Fuerza])
         (trabaja_parte  [CuerpoCompleto])
         (descripcion  "Posturas y estiramientos guiados con control de la respiración.")
         (nombre  "Yoga o pilates suave")
    )

    ([BandaElastica] of Material
         (nombre  "Banda elástica")
    )

    ([Bicicleta] of Material
         (nombre  "Bicicleta de exterior")
    )

    ([BicicletaEstatica] of Material
         (nombre  "Bicicleta estática")
    )

    ([Escaleras] of Material
         (nombre  "Escaleras")
    )

    ([Kegel] of EjercicioFuerza
         (duracion_bloque  4)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  3.0)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (trabaja_objetivo  [Fuerza])
         (trabaja_parte  [SueloPelvico])
         (uso_especifico  "si")
         (descripcion  "Contraer los músculos del suelo pélvico 5 segundos y relajarlos otros 5, sentado o tumbado.")
         (nombre  "Ejercicios de suelo pélvico (Kegel)")
    )

    ([PalosGolf] of Material
         (nombre  "Equipo y campo de golf")
    )

    ([SueloPelvico] of ParteCuerpo
         (zona  "especifica")
         (nombre  "Suelo pélvico")
    )

    ([Toalla] of Material
         (nombre  "Toalla")
    )

    ([BaileAdaptado] of ActividadDeportiva
         (duracion_bloque  25)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  4.5)
         (nivel_minimo  [Mejora])
         (por_cada_lado  "no")
         (trabaja_objetivo  [Equilibrio] [Resistencia])
         (trabaja_parte  [CuerpoCompleto])
         (descripcion  "Moverse al compás de música de ritmo moderado; mejora coordinación, memoria y capacidad cardiovascular.")
         (nombre  "Baile o aeróbic adaptado")
    )

    ([Cuello] of ParteCuerpo
         (zona  "superior")
         (nombre  "Cuello")
    )

    ([PaseoCorto] of EjercicioAerobico
         (duracion_bloque  10)
         (fuente  "Ayuntamiento de Madrid")
         (met  2.0)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (trabaja_objetivo  [Equilibrio] [Resistencia])
         (trabaja_parte  [Piernas])
         (uso_especifico  "si")
         (descripcion  "Varios paseos cortos al día con bastón, andador o acompañante, sin llegar a cansarse.")
         (nombre  "Paseos cortos con ayuda")
    )

    ([Piscina] of Material
         (nombre  "Acceso a piscina")
    )

    ([RespiracionDiafragmatica] of EjercicioRespiratorio
         (duracion_bloque  2)
         (fuente  "Sentido común (validado con el experto simulado)")
         (met  1.0)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (requiere_material  [Silla])
         (trabaja_objetivo  [Resistencia])
         (trabaja_parte  [Abdomen])
         (uso_especifico  "si")
         (descripcion  "Sentado, coger aire por la nariz hinchando el abdomen y soltarlo despacio por la boca con los labios fruncidos.")
         (nombre  "Respiración diafragmática")
    )

    ([RotacionCadera] of Restriccion
         (descripcion  "Cruzar las piernas o rotar la cadera hacia dentro.")
         (nombre  "Rotación o cruce de cadera")
    )

    ([CaminarIntervalos] of EjercicioAerobico
         (duracion_bloque  20)
         (fuente  "Ejercicio físico es salud")
         (met  3.0)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (trabaja_objetivo  [Resistencia])
         (trabaja_parte  [Piernas])
         (descripcion  "Caminar a ritmo moderado en 2-3 bloques de 8-10 minutos con 2-3 minutos de descanso entre ellos.")
         (nombre  "Caminar en bloques de 8-10 minutos")
    )

    ([LevantarseSilla] of EjercicioFuerza
         (duracion_bloque  4)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  3.0)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (requiere_material  [Silla])
         (trabaja_objetivo  [Equilibrio] [Fuerza])
         (trabaja_parte  [Cadera] [Piernas])
         (descripcion  "Sentado en una silla sin brazos, levantarse despacio usando las manos si hace falta y volver a sentarse.")
         (nombre  "Levantarse y sentarse de una silla")
    )

    ([Aquagym] of ActividadDeportiva
         (duracion_bloque  30)
         (fuente  "Guía riesgo cardiovascular SEH-LELHA")
         (met  4.0)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (requiere_material  [Piscina])
         (trabaja_objetivo  [Flexibilidad] [Resistencia])
         (trabaja_parte  [CuerpoCompleto])
         (descripcion  "Ejercicios aeróbicos guiados dentro del agua, con menor impacto articular.")
         (nombre  "Aquagym")
    )

    ([CabezaBaja] of Restriccion
         (descripcion  "Posturas con la cabeza por debajo del corazón.")
         (nombre  "Cabeza baja")
    )

    ([FlexionCaderaProfunda] of Restriccion
         (descripcion  "Doblar la cadera más de 90 grados.")
         (nombre  "Flexión profunda de cadera")
    )

    ([Pecho] of ParteCuerpo
         (zona  "superior")
         (nombre  "Pecho")
    )

    ([TaiChi] of ActividadDeportiva
         (duracion_bloque  25)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  3.0)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (trabaja_objetivo  [Equilibrio] [Flexibilidad] [Resistencia])
         (trabaja_parte  [CuerpoCompleto])
         (descripcion  "Gimnasia suave que combina resistencia y equilibrio; eficaz para reducir las caídas.")
         (nombre  "Tai chi")
    )

    ([Abdomen] of ParteCuerpo
         (zona  "tronco")
         (nombre  "Abdomen")
    )

    ([EsfuerzoIsometrico] of Restriccion
         (descripcion  "Contracción mantenida o con apnea (maniobra de Valsalva) que eleva la tensión arterial.")
         (nombre  "Esfuerzo isométrico")
    )

    ([MarchaProlongada] of Restriccion
         (descripcion  "Caminar de forma autónoma más de 20 minutos seguidos.")
         (nombre  "Marcha prolongada")
    )

    ([TorsionTronco] of Restriccion
         (descripcion  "Rotación amplia o brusca de la columna.")
         (nombre  "Torsión de tronco")
    )

    ([CargaArticular] of Restriccion
         (descripcion  "Carga elevada sobre rodillas y caderas (escaleras, sentadillas).")
         (nombre  "Carga articular")
    )

    ([EquilibrioAvanzado] of Restriccion
         (descripcion  "Ejercicio de equilibrio sin sujeción o con los ojos cerrados.")
         (nombre  "Equilibrio avanzado")
    )

    ([FlexionTronco] of Restriccion
         (descripcion  "Flexión anterior de la columna con carga (abdominales).")
         (nombre  "Flexión de tronco")
    )

    ([Mancuernas] of Material
         (nombre  "Mancuernas o botellas de agua/arena")
    )

    ([Mantenimiento] of NivelPrograma
         (borg_max  14)
         (borg_min  12)
         (dias_base  5)
         (duracion_base  60)
         (orden  3)
         (porcentaje_fc_max  80)
         (porcentaje_fc_min  65)
         (repeticiones_max  15)
         (repeticiones_min  10)
         (segundos_estiramiento  30)
         (series  3)
         (nombre  "Mantenimiento")
    )

    ([RiesgoCaida] of Restriccion
         (descripcion  "Actividad con riesgo propio de caída (bicicleta de exterior, terreno irregular).")
         (nombre  "Riesgo de caída")
    )

    ([Natacion] of ActividadDeportiva
         (duracion_bloque  30)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  4.5)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (requiere_material  [Piscina])
         (trabaja_objetivo  [Flexibilidad] [Fuerza] [Resistencia])
         (trabaja_parte  [CuerpoCompleto])
         (descripcion  "Nadar a ritmo suave. El agua descarga las articulaciones; muy indicada en artrosis.")
         (nombre  "Natación suave")
    )

    ([ApoyoMonopodal] of Restriccion
         (descripcion  "Mantenerse sobre una sola pierna, aunque sea con apoyo de las manos.")
         (nombre  "Apoyo sobre una pierna")
    )

    ([CaminarRitmo] of EjercicioAerobico
         (duracion_bloque  20)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  3.5)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (tiene_caracteristica  [MarchaProlongada])
         (trabaja_objetivo  [Resistencia])
         (trabaja_parte  [CuerpoCompleto] [Piernas])
         (descripcion  "Caminar con la espalda recta y la cabeza alineada a un ritmo que permita hablar. Actividad aeróbica más accesible y de menor riesgo.")
         (nombre  "Caminar a paso ligero")
    )

    ([Colchoneta] of Material
         (nombre  "Colchoneta")
    )

    ([Espalda] of ParteCuerpo
         (zona  "tronco")
         (nombre  "Espalda")
    )

    ([Brazos] of ParteCuerpo
         (zona  "superior")
         (nombre  "Brazos")
    )

    ([EnSuelo] of Restriccion
         (descripcion  "Obliga a tumbarse y levantarse del suelo.")
         (nombre  "En el suelo")
    )

    ([AltaIntensidad] of Restriccion
         (descripcion  "Esfuerzo vigoroso (más de 6 METs) o actitud competitiva.")
         (nombre  "Alta intensidad")
    )

    ([BicicletaEstaticaEj] of EjercicioAerobico
         (duracion_bloque  15)
         (fuente  "Guía Caja Madrid / SEGG")
         (met  3.5)
         (nivel_minimo  [Inicial])
         (por_cada_lado  "no")
         (requiere_material  [BicicletaEstatica])
         (trabaja_objetivo  [Resistencia])
         (trabaja_parte  [Piernas])
         (descripcion  "Pedalear a ritmo propio con resistencia baja. Alternativa sin impacto y sin riesgo de caída.")
         (nombre  "Bicicleta estática")
    )

    ([Tobillos] of ParteCuerpo
         (zona  "inferior")
         (nombre  "Tobillos y pies")
    )

    ([Cadera] of ParteCuerpo
         (zona  "inferior")
         (nombre  "Cadera y glúteos")
    )

    ([CuerpoCompleto] of ParteCuerpo
         (zona  "global")
         (nombre  "Cuerpo completo")
    )

    ([Hombros] of ParteCuerpo
         (zona  "superior")
         (nombre  "Hombros")
    )

    ([AltoImpacto] of Restriccion
         (descripcion  "Carrera, saltos o golpes repetidos sobre las articulaciones.")
         (nombre  "Alto impacto")
    )

    ([Mejora] of NivelPrograma
         (borg_max  13)
         (borg_min  12)
         (dias_base  4)
         (duracion_base  50)
         (orden  2)
         (porcentaje_fc_max  70)
         (porcentaje_fc_min  60)
         (repeticiones_max  12)
         (repeticiones_min  10)
         (segundos_estiramiento  20)
         (series  2)
         (nombre  "Mejora")
    )

    ([Silla] of Material
         (nombre  "Silla o mesa estable")
    )

    ([Equilibrio] of Objetivo
         (beneficio  "Mejora la estabilidad y la marcha; reduce las caídas y las fracturas.")
         (nombre  "Equilibrio")
    )

    ([Piernas] of ParteCuerpo
         (zona  "inferior")
         (nombre  "Piernas")
    )

    ([Resistencia] of Objetivo
         (beneficio  "Mejora la función cardiovascular y respiratoria, baja la tensión arterial, la glucosa y el colesterol.")
         (nombre  "Resistencia")
    )

    ([Flexibilidad] of Objetivo
         (beneficio  "Mantiene la amplitud de movimiento necesaria para las actividades de la vida diaria.")
         (nombre  "Flexibilidad")
    )

    ([Fuerza] of Objetivo
         (beneficio  "Frena la pérdida de masa muscular, mantiene la autonomía, previene osteoporosis y caídas.")
         (nombre  "Fuerza")
    )

    ([Inicial] of NivelPrograma
         (borg_max  12)
         (borg_min  10)
         (dias_base  3)
         (duracion_base  35)
         (orden  1)
         (porcentaje_fc_max  60)
         (porcentaje_fc_min  50)
         (repeticiones_max  10)
         (repeticiones_min  8)
         (segundos_estiramiento  15)
         (series  1)
         (nombre  "Inicial")
    )

)
