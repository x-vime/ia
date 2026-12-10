;;; ===========================================================================
;;;  SBC "Programa de ejercicio para personas mayores"
;;;  programa.clp : módulos de resolución.
;;;
;;;  Metodología: CLASIFICACIÓN HEURÍSTICA + CONSTRUCCIÓN (proponer y refinar)
;;;     PREGUNTAS     -> adquisición de datos de la persona
;;;     ABSTRACCION   -> abstracción de datos (perfil cualitativo)
;;;     ASOCIACION    -> asociación heurística (objetivos, restricciones y
;;;                      parámetros del programa)
;;;     REFINAMIENTO  -> construcción y refinamiento de la solución
;;;                      (selección de ejercicios, sesiones y dosificación)
;;;     SALIDA        -> presentación y explicación del programa
;;; ===========================================================================

(defmodule PREGUNTAS (import MAIN ?ALL) (export ?ALL))
(defmodule ABSTRACCION (import MAIN ?ALL) (export ?ALL))
(defmodule ASOCIACION (import MAIN ?ALL) (export ?ALL))
(defmodule REFINAMIENTO (import MAIN ?ALL) (export ?ALL))
(defmodule SALIDA (import MAIN ?ALL) (export ?ALL))

;;; ###########################################################################
;;;  MÓDULO PREGUNTAS
;;; ###########################################################################

;;; Lectura de la respuesta. Si existe el hecho (modo-eco) la respuesta se
;;; repite en pantalla: así las ejecuciones con la entrada redirigida desde un
;;; fichero (juegos de prueba) muestran también lo que se ha contestado.
(deffunction PREGUNTAS::eco (?r)
    (if (any-factp ((?e modo-eco)) TRUE) then (printout t ?r crlf))
    ?r)

(deffunction PREGUNTAS::leer () (eco (read)))

(deffunction PREGUNTAS::leer-linea ()
    (bind ?l (readline))
    (while (eq ?l "") do (bind ?l (readline)))
    (eco ?l))

;;; Pregunta numérica con rango
(deffunction PREGUNTAS::pregunta-numero (?texto ?min ?max)
    (printout t ?texto " [" ?min "-" ?max "]: ")
    (bind ?r (leer))
    (while (or (not (numberp ?r)) (< ?r ?min) (> ?r ?max)) do
        (printout t "  Valor no válido. " ?texto " [" ?min "-" ?max "]: ")
        (bind ?r (leer)))
    ?r)

;;; Pregunta si/no; devuelve TRUE o FALSE
(deffunction PREGUNTAS::pregunta-si-no (?texto)
    (printout t ?texto " (si/no): ")
    (bind ?r (lowcase (str-cat (leer))))
    (while (not (member$ ?r (create$ "si" "s" "no" "n"))) do
        (printout t "  Responda si o no: ")
        (bind ?r (lowcase (str-cat (leer)))))
    (if (or (eq ?r "si") (eq ?r "s")) then TRUE else FALSE))

;;; Pregunta de opción única; devuelve el índice elegido
(deffunction PREGUNTAS::pregunta-opcion (?texto $?opciones)
    (printout t ?texto crlf)
    (loop-for-count (?i 1 (length$ ?opciones)) do
        (printout t "   " ?i ". " (nth$ ?i ?opciones) crlf))
    (pregunta-numero "  Opción" 1 (length$ ?opciones)))

;;; Pregunta de opción múltiple; devuelve los índices elegidos (0 = ninguna)
(deffunction PREGUNTAS::pregunta-multiple (?texto $?opciones)
    (printout t ?texto crlf)
    (printout t "   0. Ninguna" crlf)
    (loop-for-count (?i 1 (length$ ?opciones)) do
        (printout t "   " ?i ". " (nth$ ?i ?opciones) crlf))
    (printout t "  Escriba los números separados por espacios: ")
    (bind ?valida FALSE)
    (while (not ?valida) do
        (bind ?resp (explode$ (leer-linea)))
        (bind ?valida TRUE)
        (foreach ?x ?resp
            (if (or (not (integerp ?x)) (< ?x 0) (> ?x (length$ ?opciones)))
                then (bind ?valida FALSE)))
        (if (not ?valida) then (printout t "  Respuesta no válida, repita: ")))
    (bind ?res (create$))
    (foreach ?x ?resp
        (if (and (> ?x 0) (not (member$ ?x ?res))) then (bind ?res (create$ ?res ?x))))
    ?res)

;;; Orden estable de las opciones: por clase y después por nombre de instancia.
;;; Así la numeración de las preguntas no depende del orden en que el traductor
;;; OWL -> CLIPS escriba las instancias.
(deffunction PREGUNTAS::va-despues (?a ?b)
    (bind ?ca (str-cat (class ?a)))
    (bind ?cb (str-cat (class ?b)))
    (if (neq ?ca ?cb) then (> (str-compare ?ca ?cb) 0)
        else (> (str-compare (str-cat (instance-name-to-symbol (instance-name ?a)))
                             (str-cat (instance-name-to-symbol (instance-name ?b)))) 0)))

(deffunction PREGUNTAS::ordenar (?lista)
    (sort va-despues ?lista))

;;; Nombres legibles de una lista de instancias
(deffunction PREGUNTAS::nombres (?lista)
    (bind ?res (create$))
    (foreach ?i ?lista (bind ?res (create$ ?res (send ?i get-nombre))))
    ?res)

;;; Selecciona los elementos de ?lista indicados por los índices ?idx
(deffunction PREGUNTAS::seleccion (?lista ?idx)
    (bind ?res (create$))
    (foreach ?i ?idx (bind ?res (create$ ?res (instance-name (nth$ ?i ?lista)))))
    ?res)

;;; --- Identificación de la persona -------------------------------------------

(defrule PREGUNTAS::p01-datos-basicos
    (declare (salience 100))
    (not (object (is-a Persona)))
    =>
    (printout t "--- DATOS PERSONALES ---" crlf)
    (printout t "Nombre: ")
    (bind ?nombre (leer-linea))
    (bind ?edad (pregunta-numero "Edad (años)" 65 110))
    (bind ?s (pregunta-opcion "Sexo:" "hombre" "mujer"))
    (bind ?peso (pregunta-numero "Peso (kg)" 30 250))
    (bind ?altura (pregunta-numero "Altura (cm)" 120 220))
    (make-instance [persona] of Persona
        (nombre ?nombre) (edad ?edad) (sexo (nth$ ?s (create$ "hombre" "mujer")))
        (peso (float ?peso)) (altura ?altura))
    (assert (preguntado (id datos-basicos))))

;;; --- Cribado de contraindicaciones absolutas (guía 'Ejercicio físico es salud',
;;;     cap. 3, y contraindicaciones del ACSM) -----------------------------------

(defrule PREGUNTAS::p02-cribado
    (declare (salience 95))
    (preguntado (id datos-basicos))
    (not (preguntado (id cribado)))
    =>
    (printout t crlf "--- SEGURIDAD ---" crlf)
    (bind ?op (create$
        "Dolor u opresión en el pecho en reposo o angina que ha empeorado"
        "Infarto, cirugía cardiaca o embolia en el último mes"
        "Fiebre, gripe o una infección aguda"
        "Mareos, desmayos o palpitaciones en reposo en los últimos días"
        "Tensión arterial en reposo por encima de 160/100 sin controlar"))
    (bind ?r (pregunta-multiple "¿Tiene ACTUALMENTE alguna de estas situaciones?" ?op))
    (foreach ?i ?r
        (assert (contraindicacion-absoluta (motivo (nth$ ?i ?op)))))
    (assert (preguntado (id cribado))))

;;; Si hay contraindicación absoluta no se sigue: se va directamente a la salida
(defrule PREGUNTAS::cortar-por-contraindicacion
    (declare (salience 200))
    (contraindicacion-absoluta)
    =>
    (clear-focus-stack)
    (focus SALIDA))

;;; --- Enfermedades crónicas ----------------------------------------------------

(defrule PREGUNTAS::p03-enfermedades
    (declare (salience 90))
    (preguntado (id cribado))
    (not (preguntado (id enfermedades)))
    ?p <- (object (is-a Persona))
    =>
    (bind ?lista (ordenar (find-all-instances ((?c Enfermedad)) (eq ?c:deteccion "pregunta"))))
    (printout t crlf "--- ENFERMEDADES CRÓNICAS ---" crlf)
    (bind ?r (pregunta-multiple "¿Qué enfermedades le ha diagnosticado su médico?" (nombres ?lista)))
    (send ?p put-padece (seleccion ?lista ?r))
    (assert (preguntado (id enfermedades))))

;;; Pregunta condicionada: complicaciones de la diabetes (guía SEH-LELHA)
(defrule PREGUNTAS::p04-complicaciones-diabetes
    (declare (salience 85))
    (preguntado (id enfermedades))
    (not (preguntado (id complicaciones-diabetes)))
    ?p <- (object (is-a Persona) (padece $? [Diabetes2] $?))
    =>
    (bind ?lista (ordenar (find-all-instances ((?c Enfermedad)) (eq ?c:deteccion "complicacion-diabetes"))))
    (bind ?r (pregunta-multiple "La diabetes, ¿le ha producido alguna de estas complicaciones?" (nombres ?lista)))
    (send ?p put-padece (create$ (send ?p get-padece) (seleccion ?lista ?r)))
    (assert (preguntado (id complicaciones-diabetes))))

;;; --- Situación funcional -------------------------------------------------------

(defrule PREGUNTAS::p05-situacion-funcional
    (declare (salience 80))
    (preguntado (id enfermedades))
    (not (preguntado (id funcional)))
    ?p <- (object (is-a Persona))
    =>
    (printout t crlf "--- SITUACIÓN FUNCIONAL ---" crlf)
    (send ?p put-caidas_ultimo_anyo (pregunta-numero "¿Cuántas veces se ha caído en los últimos 12 meses?" 0 50))
    (bind ?m (pregunta-opcion "¿Cómo se desplaza habitualmente?"
        "Sin ayuda, también fuera de casa"
        "Con alguna limitación (bastón, ayuda ocasional, le cuesta salir solo)"
        "Necesita andador o la ayuda de otra persona"))
    (send ?p put-movilidad (nth$ ?m (create$ "independiente" "limitada" "muy-limitada")))
    (if (pregunta-si-no "¿Lleva una prótesis de cadera?")
        then (send ?p put-padece (create$ (send ?p get-padece) [ProtesisCadera])))
    (assert (preguntado (id funcional))))

;;; --- Pruebas sencillas de condición física y escala de Borg -------------------

(defrule PREGUNTAS::p06-condicion-fisica
    (declare (salience 75))
    (preguntado (id funcional))
    (not (preguntado (id condicion)))
    ?p <- (object (is-a Persona))
    =>
    (printout t crlf "--- CONDICIÓN FÍSICA ---" crlf)
    (assert (dato (nombre levanta-sin-brazos)
                  (valor (pregunta-si-no "¿Puede levantarse de una silla sin usar los brazos?"))))
    (assert (dato (nombre apoyo-unipodal)
                  (valor (pregunta-si-no "¿Puede mantenerse 10 segundos sobre un pie sin agarrarse?"))))
    (assert (dato (nombre caminar-seguido)
                  (valor (pregunta-opcion "¿Cuánto tiempo puede caminar seguido sin parar?"
                             "Menos de 10 minutos" "Entre 10 y 30 minutos" "Más de 30 minutos"))))
    (printout t "Escala de Borg: 6-7 nada de esfuerzo, 9 muy ligero, 11 ligero, 13 algo duro," crlf)
    (printout t "                15 duro, 17 muy duro, 19-20 esfuerzo máximo." crlf)
    (send ?p put-borg_esfuerzo_test
        (pregunta-numero "¿Qué esfuerzo le supone subir dos pisos de escaleras o caminar 10 minutos deprisa?" 6 20))
    (assert (preguntado (id condicion))))

;;; --- Hábitos de actividad ------------------------------------------------------

(defrule PREGUNTAS::p07-habitos
    (declare (salience 70))
    (preguntado (id condicion))
    (not (preguntado (id habitos)))
    ?p <- (object (is-a Persona))
    =>
    (printout t crlf "--- ACTIVIDAD FÍSICA ACTUAL ---" crlf)
    (send ?p put-dias_activos
        (pregunta-numero "¿Cuántos días por semana hace al menos 30 minutos de actividad física?" 0 7))
    (bind ?t (pregunta-opcion "¿Cuánto tiempo lleva haciendo ejercicio de forma regular?"
        "Nunca o menos de un mes" "Entre 1 y 6 meses" "Más de 6 meses"))
    (send ?p put-tiempo_ejercicio (nth$ ?t (create$ "nunca" "menos-6-meses" "mas-6-meses")))
    (if (> ?t 1)
        then (assert (dato (nombre rutina-facil)
                           (valor (pregunta-si-no "¿El ejercicio que hace ahora le resulta fácil?"))))
        else (assert (dato (nombre rutina-facil) (valor FALSE))))
    (assert (preguntado (id habitos))))

;;; --- Disponibilidad, material y preferencias -----------------------------------

(defrule PREGUNTAS::p08-disponibilidad
    (declare (salience 65))
    (preguntado (id habitos))
    (not (preguntado (id disponibilidad)))
    ?p <- (object (is-a Persona))
    =>
    (printout t crlf "--- DISPONIBILIDAD Y PREFERENCIAS ---" crlf)
    (send ?p put-dias_disponibles (pregunta-numero "¿Cuántos días por semana puede dedicar al ejercicio?" 3 7))
    (send ?p put-minutos_disponibles (pregunta-numero "¿Cuántos minutos como máximo por sesión?" 30 90))
    (bind ?mat (ordenar (find-all-instances ((?m Material)) (neq (instance-name ?m) [Silla]))))
    (bind ?r (pregunta-multiple "¿De qué material dispone? (se supone que tiene una silla estable)" (nombres ?mat)))
    (send ?p put-dispone_material (create$ [Silla] (seleccion ?mat ?r)))
    (bind ?act (find-all-instances ((?a ActividadFisica))
                   (or (eq (class ?a) ActividadDeportiva)
                       (member$ (instance-name ?a) (create$ [CaminarRitmo] [BicicletaEstaticaEj])))))
    (bind ?act (ordenar ?act))
    (bind ?r (pregunta-multiple "¿Qué actividades le gustan o le gustaría practicar?" (nombres ?act)))
    (send ?p put-prefiere_actividad (seleccion ?act ?r))
    (assert (preguntado (id disponibilidad))))


;;; ###########################################################################
;;;  MÓDULO ABSTRACCION  (abstracción de datos -> perfil cualitativo)
;;; ###########################################################################

(defrule ABSTRACCION::crear-perfil
    (declare (salience 100))
    (not (perfil))
    =>
    (assert (perfil)))

;;; Grupo de edad: los perfiles cambian a medida que la edad es más avanzada
(defrule ABSTRACCION::grupo-edad
    ?f <- (perfil (grupo-edad desconocido))
    (object (is-a Persona) (edad ?e))
    =>
    (bind ?g (if (< ?e 75) then mayor-joven else (if (< ?e 85) then mayor else muy-mayor)))
    (modify ?f (grupo-edad ?g)))

;;; IMC y categoría (Consenso SEEDO 2000, guía SEH-LELHA)
(defrule ABSTRACCION::imc
    ?f <- (perfil (categoria-imc desconocido))
    ?p <- (object (is-a Persona) (peso ?kg) (altura ?cm))
    =>
    (bind ?imc (/ ?kg (* (/ ?cm 100.0) (/ ?cm 100.0))))
    (send ?p put-imc (/ (round (* ?imc 10)) 10.0))
    (bind ?cat (if (< ?imc 18.5) then bajo-peso else
               (if (< ?imc 25) then normal else
               (if (< ?imc 30) then sobrepeso else obesidad))))
    (modify ?f (categoria-imc ?cat)))

;;; Un IMC >= 30 añade la condición Obesidad aunque no se haya declarado
(defrule ABSTRACCION::deducir-obesidad
    (declare (salience 10))
    (perfil (categoria-imc obesidad))
    ?p <- (object (is-a Persona) (padece $?c) (imc ?imc))
    (test (not (member$ [Obesidad] ?c)))
    =>
    (send ?p put-padece (create$ ?c [Obesidad]))
    (assert (motivo (orden 10) (texto (str-cat "Su IMC es " ?imc ": se considera obesidad y se tiene en cuenta como una enfermedad más.")))))

;;; Caídas previas -> situación funcional HistorialCaidas
(defrule ABSTRACCION::deducir-historial-caidas
    (declare (salience 10))
    ?p <- (object (is-a Persona) (caidas_ultimo_anyo ?n&:(> ?n 0)) (padece $?c))
    (test (not (member$ [HistorialCaidas] ?c)))
    =>
    (send ?p put-padece (create$ ?c [HistorialCaidas])))

;;; Movilidad limitada -> situación funcional MovilidadReducida
(defrule ABSTRACCION::deducir-movilidad-reducida
    (declare (salience 10))
    ?p <- (object (is-a Persona) (movilidad ?m&~"independiente") (padece $?c))
    (test (not (member$ [MovilidadReducida] ?c)))
    =>
    (send ?p put-padece (create$ ?c [MovilidadReducida])))

;;; Riesgo de caídas
(defrule ABSTRACCION::riesgo-caidas-alto
    ?f <- (perfil (riesgo-caidas desconocido))
    (object (is-a Persona) (caidas_ultimo_anyo ?n) (movilidad ?m))
    (dato (nombre apoyo-unipodal) (valor ?u))
    (test (or (>= ?n 2) (eq ?m "muy-limitada") (and (= ?n 1) (not ?u))))
    =>
    (modify ?f (riesgo-caidas alto)))

(defrule ABSTRACCION::riesgo-caidas-medio
    ?f <- (perfil (riesgo-caidas desconocido) (grupo-edad ?g&~desconocido))
    (object (is-a Persona) (caidas_ultimo_anyo ?n) (movilidad ?m))
    (dato (nombre apoyo-unipodal) (valor ?u))
    (test (not (or (>= ?n 2) (eq ?m "muy-limitada") (and (= ?n 1) (not ?u)))))
    (test (or (= ?n 1) (not ?u) (eq ?m "limitada") (eq ?g muy-mayor)))
    =>
    (modify ?f (riesgo-caidas medio)))

(defrule ABSTRACCION::riesgo-caidas-bajo
    (declare (salience -5))
    ?f <- (perfil (riesgo-caidas desconocido))
    =>
    (modify ?f (riesgo-caidas bajo)))

;;; Condición física: puntuación con las pruebas funcionales y la escala de Borg
(defrule ABSTRACCION::puntuar-condicion
    ?f <- (perfil (puntos-condicion -1))
    (object (is-a Persona) (borg_esfuerzo_test ?b) (dias_activos ?d))
    (dato (nombre levanta-sin-brazos) (valor ?l))
    (dato (nombre apoyo-unipodal) (valor ?u))
    (dato (nombre caminar-seguido) (valor ?c))
    =>
    (bind ?pts 0)
    (if ?l then (bind ?pts (+ ?pts 1)))
    (if ?u then (bind ?pts (+ ?pts 1)))
    (bind ?pts (+ ?pts (- ?c 1)))                     ; 0, 1 o 2 puntos
    (if (<= ?b 11) then (bind ?pts (+ ?pts 2))
        else (if (<= ?b 14) then (bind ?pts (+ ?pts 1))))
    (if (>= ?d 3) then (bind ?pts (+ ?pts 1)))
    (modify ?f (puntos-condicion ?pts)))

(defrule ABSTRACCION::categoria-condicion
    ?f <- (perfil (puntos-condicion ?p&~-1) (condicion-fisica desconocido))
    =>
    (modify ?f (condicion-fisica (if (<= ?p 2) then baja else (if (<= ?p 4) then media else alta)))))

;;; Sedentarismo: menos de 30 minutos al día y menos de 3 días por semana (Ay. Madrid)
(defrule ABSTRACCION::sedentarismo
    ?f <- (perfil (sedentario desconocido))
    (object (is-a Persona) (dias_activos ?d))
    =>
    (modify ?f (sedentario (if (< ?d 3) then si else no))))

;;; Fragilidad: muy mayor o con movilidad limitada y baja condición física,
;;; o con movilidad muy limitada (guía 'Ejercicio físico es salud', cap. 2)
(defrule ABSTRACCION::deducir-fragilidad
    (declare (salience 10))
    (perfil (condicion-fisica ?cf&~desconocido) (grupo-edad ?g))
    ?p <- (object (is-a Persona) (movilidad ?m) (padece $?c))
    (test (not (member$ [Fragilidad] ?c)))
    (test (or (eq ?m "muy-limitada")
              (and (eq ?cf baja) (or (eq ?g muy-mayor) (neq ?m "independiente")))))
    =>
    (send ?p put-padece (create$ ?c [Fragilidad]))
    (assert (motivo (orden 11) (texto "Por su edad, movilidad y condición física se le considera una persona frágil: el programa será más conservador."))))

;;; Nivel del programa (inicial, mejora, mantenimiento)
(defrule ABSTRACCION::nivel-inicial
    ?f <- (perfil (nivel desconocido) (condicion-fisica ?cf&~desconocido) (sedentario ?s&~desconocido))
    (object (is-a Persona) (tiempo_ejercicio ?t) (padece $?c))
    (test (or (eq ?t "nunca") (eq ?cf baja) (member$ [Fragilidad] ?c)))
    =>
    (modify ?f (nivel Inicial))
    (assert (motivo (orden 12) (texto "Nivel INICIAL: viene de un estilo de vida sedentario, tiene una condición física baja o es frágil."))))

(defrule ABSTRACCION::nivel-mantenimiento
    ?f <- (perfil (nivel desconocido) (condicion-fisica alta))
    (object (is-a Persona) (tiempo_ejercicio "mas-6-meses") (padece $?c))
    (dato (nombre rutina-facil) (valor TRUE))
    (test (not (member$ [Fragilidad] ?c)))
    =>
    (modify ?f (nivel Mantenimiento))
    (assert (motivo (orden 12) (texto "Nivel MANTENIMIENTO: hace ejercicio desde hace más de 6 meses, le resulta fácil y su condición física es alta."))))

(defrule ABSTRACCION::nivel-mejora
    (declare (salience -5))
    ?f <- (perfil (nivel desconocido) (condicion-fisica ?cf&~desconocido))
    (object (is-a Persona) (tiempo_ejercicio ?t&~"nunca"))
    (dato (nombre rutina-facil) (valor ?facil))
    =>
    (if (and (eq ?t "menos-6-meses") (not ?facil))
        then (modify ?f (nivel Inicial))
             (assert (motivo (orden 12) (texto "Nivel INICIAL: hace poco que empezó a hacer ejercicio y todavía le cuesta.")))
        else (modify ?f (nivel Mejora))
             (assert (motivo (orden 12) (texto "Nivel MEJORA: ya realiza con regularidad un programa de inicio y puede subir de nivel.")))))

;;; A partir de 85 años no se pasa del nivel de mejora
(defrule ABSTRACCION::limitar-nivel-muy-mayor
    ?f <- (perfil (nivel Mantenimiento) (grupo-edad muy-mayor))
    =>
    (modify ?f (nivel Mejora))
    (assert (motivo (orden 13) (texto "Con 85 años o más se mantiene el nivel de MEJORA por prudencia."))))

;;; Frecuencia cardiaca máxima (fórmula de Tanaka, recomendada para mayores)
(defrule ABSTRACCION::fc-maxima
    ?f <- (perfil (fc-maxima 0))
    (object (is-a Persona) (edad ?e))
    =>
    (modify ?f (fc-maxima (integer (round (- 208 (* 0.7 ?e)))))))


;;; ###########################################################################
;;;  MÓDULO ASOCIACION  (asociación heurística)
;;;  Del perfil abstracto a los objetivos prioritarios, las restricciones y
;;;  los parámetros generales del programa.
;;; ###########################################################################

;;; Todo programa para mayores incluye los cuatro tipos de ejercicio (SEGG)
(defrule ASOCIACION::objetivos-base
    (declare (salience 100))
    (object (is-a Objetivo) (name ?o))
    (not (prioridad (objetivo ?o)))
    =>
    (assert (prioridad (objetivo ?o) (peso 1))))

;;; Cada condición suma 3 puntos a sus objetivos prioritarios ...
(defrule ASOCIACION::objetivo-prioritario-condicion
    (object (is-a Persona) (padece $? ?c $?))
    (object (is-a Condicion) (name ?c) (objetivo_prioritario $? ?o $?))
    (not (aportacion (origen ?c) (objetivo ?o)))
    ?f <- (prioridad (objetivo ?o) (peso ?w))
    =>
    (modify ?f (peso (+ ?w 3)))
    (assert (aportacion (origen ?c) (objetivo ?o) (tipo prioritario))))

;;; ... y 1 punto a los secundarios
(defrule ASOCIACION::objetivo-secundario-condicion
    (object (is-a Persona) (padece $? ?c $?))
    (object (is-a Condicion) (name ?c) (objetivo_secundario $? ?o $?))
    (not (aportacion (origen ?c) (objetivo ?o)))
    ?f <- (prioridad (objetivo ?o) (peso ?w))
    =>
    (modify ?f (peso (+ ?w 1)))
    (assert (aportacion (origen ?c) (objetivo ?o) (tipo secundario))))

;;; La pérdida de masa muscular y de equilibrio aumenta con la edad
(defrule ASOCIACION::objetivos-por-edad
    (perfil (grupo-edad ?g&mayor|muy-mayor))
    (object (is-a Objetivo) (name ?o&[Fuerza]|[Equilibrio]))
    (not (aportacion (origen edad) (objetivo ?o)))
    ?f <- (prioridad (objetivo ?o) (peso ?w))
    =>
    (modify ?f (peso (+ ?w (if (eq ?g muy-mayor) then 2 else 1))))
    (assert (aportacion (origen edad) (objetivo ?o) (tipo edad))))

;;; Riesgo de caídas -> más equilibrio
(defrule ASOCIACION::equilibrio-por-riesgo-caidas
    (perfil (riesgo-caidas ?r&medio|alto))
    (not (aportacion (origen riesgo-caidas)))
    ?f <- (prioridad (objetivo [Equilibrio]) (peso ?w))
    =>
    (modify ?f (peso (+ ?w (if (eq ?r alto) then 3 else 1))))
    (assert (aportacion (origen riesgo-caidas) (objetivo [Equilibrio]) (tipo riesgo)))
    (assert (motivo (orden 20) (texto (str-cat "Riesgo de caídas " ?r ": se refuerza el trabajo de equilibrio.")))))

;;; Baja condición física -> más resistencia aeróbica
(defrule ASOCIACION::resistencia-por-condicion-baja
    (perfil (condicion-fisica baja))
    (not (aportacion (origen condicion-baja)))
    ?f <- (prioridad (objetivo [Resistencia]) (peso ?w))
    =>
    (modify ?f (peso (+ ?w 1)))
    (assert (aportacion (origen condicion-baja) (objetivo [Resistencia]) (tipo condicion))))

;;; --- Restricciones -----------------------------------------------------------

(defrule ASOCIACION::restriccion-por-condicion
    (object (is-a Persona) (padece $? ?c $?))
    (object (is-a Condicion) (name ?c) (nombre ?nc) (contraindica $? ?r $?))
    (not (restriccion-activa (restriccion ?r)))
    =>
    (assert (restriccion-activa (restriccion ?r) (origen ?nc))))

(defrule ASOCIACION::restricciones-nivel-inicial
    (perfil (nivel Inicial))
    (object (is-a Restriccion) (name ?r&[AltaIntensidad]|[EquilibrioAvanzado]))
    (not (restriccion-activa (restriccion ?r)))
    =>
    (assert (restriccion-activa (restriccion ?r) (origen "nivel inicial"))))

(defrule ASOCIACION::restriccion-equilibrio-riesgo-alto
    (perfil (riesgo-caidas alto))
    (not (restriccion-activa (restriccion [EquilibrioAvanzado])))
    =>
    (assert (restriccion-activa (restriccion [EquilibrioAvanzado]) (origen "riesgo de caídas alto"))))

(defrule ASOCIACION::restriccion-impacto-edad
    (perfil (grupo-edad mayor|muy-mayor))
    (not (restriccion-activa (restriccion [AltoImpacto])))
    =>
    (assert (restriccion-activa (restriccion [AltoImpacto]) (origen "edad de 75 años o más"))))

;;; --- Parámetros del programa -------------------------------------------------

;;; Propuesta inicial: los valores de referencia del nivel
(defrule ASOCIACION::parametros-iniciales
    (declare (salience 50))
    (perfil (nivel ?n&~desconocido) (fc-maxima ?fc&~0))
    (object (is-a NivelPrograma) (name ?ni) (nombre ?nn))
    (test (eq (instance-name-to-symbol ?ni) ?n))
    (not (parametros))
    =>
    (assert (parametros
        (dias (send ?ni get-dias_base)) (duracion (send ?ni get-duracion_base))
        (borg-min (send ?ni get-borg_min)) (borg-max (send ?ni get-borg_max))
        (fc-min (integer (round (* ?fc (/ (send ?ni get-porcentaje_fc_min) 100.0)))))
        (fc-max (integer (round (* ?fc (/ (send ?ni get-porcentaje_fc_max) 100.0)))))
        (series (send ?ni get-series)) (rep-min (send ?ni get-repeticiones_min))
        (rep-max (send ?ni get-repeticiones_max)) (seg-estiramiento (send ?ni get-segundos_estiramiento)))))

;;; Las condiciones que piden más días de actividad suben la frecuencia
(defrule ASOCIACION::dias-por-condicion
    ?f <- (parametros (dias ?d))
    (not (ajuste (id dias-disponibles)))
    (object (is-a Persona) (padece $? ?c $?))
    (object (is-a Condicion) (name ?c) (nombre ?nc) (dias_recomendados ?dr&:(> ?dr ?d)))
    =>
    (modify ?f (dias ?dr))
    (assert (motivo (orden 30) (texto (str-cat "Se programan al menos " ?dr " días por semana por: " ?nc ".")))))

;;; Personas frágiles: sesiones cortas (guía 'Ejercicio físico es salud')
(defrule ASOCIACION::duracion-fragilidad
    ?f <- (parametros (duracion ?m&:(> ?m 30)))
    (object (is-a Persona) (padece $? [Fragilidad] $?))
    (not (ajuste (id duracion-fragil)))
    =>
    (modify ?f (duracion 30))
    (assert (ajuste (id duracion-fragil))))

;;; Muy mayores: sesiones 10 minutos más cortas
(defrule ASOCIACION::duracion-muy-mayor
    ?f <- (parametros (duracion ?m))
    (perfil (grupo-edad muy-mayor))
    (not (ajuste (id duracion-edad)))
    =>
    (modify ?f (duracion (max 30 (- ?m 10))))
    (assert (ajuste (id duracion-edad))))

;;; Obesidad o diabetes (no en nivel inicial): sesiones más largas para aumentar el gasto calórico
(defrule ASOCIACION::duracion-gasto-calorico
    ?f <- (parametros (duracion ?m))
    (perfil (nivel ~Inicial))
    (object (is-a Persona) (padece $? ?c&[Obesidad]|[Diabetes2] $?))
    (not (ajuste (id duracion-gasto)))
    =>
    (modify ?f (duracion (+ ?m 10)))
    (assert (ajuste (id duracion-gasto)))
    (assert (motivo (orden 31) (texto "Se alarga la sesión 10 minutos para aumentar el gasto calórico (obesidad o diabetes)."))))

;;; Límite de esfuerzo percibido por enfermedad (Borg)
(defrule ASOCIACION::borg-por-condicion
    ?f <- (parametros (borg-max ?bm) (borg-min ?bn))
    (object (is-a Persona) (padece $? ?c $?))
    (object (is-a Condicion) (name ?c) (nombre ?nc) (borg_maximo ?b&:(< ?b ?bm)))
    =>
    (modify ?f (borg-max ?b) (borg-min (min ?bn (- ?b 1))))
    (assert (motivo (orden 32) (texto (str-cat "El esfuerzo no debe superar " ?b " en la escala de Borg por: " ?nc ".")))))

;;; Ejercicio aeróbico en bloques cortos
(defrule ASOCIACION::intermitente-condicion
    ?f <- (parametros (intermitente no))
    (object (is-a Persona) (padece $? ?c $?))
    (object (is-a Condicion) (name ?c) (nombre ?nc) (ejercicio_intermitente "si"))
    =>
    (modify ?f (intermitente si))
    (assert (motivo (orden 33) (texto (str-cat "El aeróbico se hará en bloques cortos con descansos por: " ?nc ".")))))

(defrule ASOCIACION::intermitente-condicion-baja
    ?f <- (parametros (intermitente no))
    (perfil (condicion-fisica baja) (nivel Inicial))
    =>
    (modify ?f (intermitente si)))

;;; Orden aeróbico/fuerza en la sesión
(defrule ASOCIACION::aerobico-antes-fuerza
    ?f <- (parametros (aerobico-primero no))
    (object (is-a Persona) (padece $? ?c $?))
    (object (is-a Condicion) (name ?c) (aerobico_antes_fuerza "si"))
    =>
    (modify ?f (aerobico-primero si)))

;;; En la EPOC la frecuencia cardiaca teórica no es válida (se usa la disnea/Borg)
(defrule ASOCIACION::no-usar-fc-epoc
    ?f <- (parametros (usar-fc si))
    (object (is-a Persona) (padece $? [EPOC] $?))
    =>
    (modify ?f (usar-fc no)))

;;; Personas frágiles: 1-2 series de 8-12 repeticiones al empezar
(defrule ASOCIACION::series-fragilidad
    ?f <- (parametros (series ?s&:(> ?s 2)))
    (object (is-a Persona) (padece $? [Fragilidad] $?))
    =>
    (modify ?f (series 2)))

;;; Ajuste final a la disponibilidad de la persona (máxima prioridad: no se
;;; puede proponer un programa que la persona no pueda cumplir)
(defrule ASOCIACION::ajustar-dias-disponibles
    (declare (salience -10))
    ?f <- (parametros (dias ?d))
    (object (is-a Persona) (dias_disponibles ?dd&:(< ?dd ?d)))
    =>
    (modify ?f (dias ?dd))
    (assert (ajuste (id dias-disponibles)))
    (assert (motivo (orden 34) (texto (str-cat "Se recomendarían " ?d " días, pero se ajusta a los " ?dd " días que tiene disponibles.")))))

(defrule ASOCIACION::ajustar-duracion-disponible
    (declare (salience -10))
    ?f <- (parametros (duracion ?m))
    (object (is-a Persona) (minutos_disponibles ?md&:(< ?md ?m)))
    =>
    (modify ?f (duracion ?md)))

(defrule ASOCIACION::acotar-parametros
    (declare (salience -20))
    ?f <- (parametros (dias ?d) (duracion ?m))
    (test (or (< ?d 3) (> ?d 7) (< ?m 30) (> ?m 90)))
    =>
    (modify ?f (dias (acotar ?d 3 7)) (duracion (acotar ?m 30 90))))


;;; ###########################################################################
;;;  MÓDULO REFINAMIENTO  (construcción de la solución)
;;;   1. Filtrado de actividades aptas (candidatos) y puntuación
;;;   2. Esqueleto semanal: días y enfoque de cada sesión
;;;   3. Huecos de cada sesión (calentamiento, parte principal, vuelta a la calma)
;;;   4. Asignación de ejercicios a los huecos buscando variedad
;;;   5. Dosificación (series, repeticiones, minutos, intensidad)
;;; ###########################################################################

;;; Tipo de candidato según la clase de la ontología
(deffunction REFINAMIENTO::tipo-actividad (?a)
    (if (eq (instance-name ?a) [MarchaSuave]) then (return marcha-suave))
    (switch (class ?a)
        (case EjercicioCalentamiento then calentamiento)
        (case EjercicioAerobico then aerobico)
        (case EjercicioFuerza then fuerza)
        (case EjercicioEquilibrio then equilibrio)
        (case EjercicioFlexibilidad then flexibilidad)
        (case EjercicioRespiratorio then respiratorio)
        (case ActividadDeportiva then deporte)
        (default otro)))

;;; Zonas corporales que trabaja una actividad
(deffunction REFINAMIENTO::zonas-actividad (?a)
    (bind ?z (create$))
    (foreach ?p (send ?a get-trabaja_parte)
        (bind ?x (sym-cat (send ?p get-zona)))
        (if (not (member$ ?x ?z)) then (bind ?z (create$ ?z ?x))))
    ?z)

;;; 1. FILTRADO -----------------------------------------------------------------

(defrule REFINAMIENTO::descartar-por-nivel
    (declare (salience 100))
    (perfil (nivel ?n))
    (object (is-a NivelPrograma) (name ?ni) (orden ?op))
    (test (eq (instance-name-to-symbol ?ni) ?n))
    (object (is-a ActividadFisica) (name ?a) (nivel_minimo ?nm))
    (test (> (send ?nm get-orden) ?op))
    (not (descartado (actividad ?a)))
    =>
    (assert (descartado (actividad ?a) (causa (str-cat "requiere nivel " (send ?nm get-nombre))))))

(defrule REFINAMIENTO::descartar-por-restriccion
    (declare (salience 100))
    (restriccion-activa (restriccion ?r) (origen ?o))
    (object (is-a ActividadFisica) (name ?a) (tiene_caracteristica $? ?r $?))
    (not (descartado (actividad ?a)))
    =>
    (assert (descartado (actividad ?a) (causa (str-cat (lowcase (send ?r get-nombre)) " (" ?o ")")))))

(defrule REFINAMIENTO::descartar-por-material
    (declare (salience 100))
    (object (is-a Persona) (dispone_material $?mat))
    (object (is-a ActividadFisica) (name ?a) (requiere_material $? ?m&:(not (member$ ?m ?mat)) $?))
    (not (descartado (actividad ?a)))
    =>
    (assert (descartado (actividad ?a) (causa (str-cat "no dispone de " (lowcase (send ?m get-nombre)))))))

;;; Las actividades terapéuticas específicas (p. ej. Kegel) solo se proponen si
;;; alguna condición de la persona las recomienda
(defrule REFINAMIENTO::descartar-uso-especifico
    (declare (salience 100))
    (object (is-a Persona) (padece $?cond))
    (object (is-a ActividadFisica) (name ?a) (uso_especifico "si"))
    (not (descartado (actividad ?a)))
    (test (not (any-instancep ((?c Condicion))
                   (and (member$ (instance-name ?c) ?cond) (member$ ?a ?c:recomienda_actividad)))))
    =>
    (assert (descartado (actividad ?a) (causa "solo se propone para enfermedades concretas"))))

;;; Puntuación de una actividad apta:
;;;   suma de los pesos de los objetivos que trabaja
;;;   + 3 si a la persona le gusta + 2 por cada condición que la recomienda
(defrule REFINAMIENTO::crear-candidato
    (declare (salience 90))
    ?p <- (object (is-a Persona) (prefiere_actividad $?pref) (padece $?cond))
    (object (is-a ActividadFisica) (name ?a) (trabaja_objetivo $?objs))
    (not (descartado (actividad ?a)))
    (not (candidato (actividad ?a)))
    =>
    (bind ?pts 0)
    (foreach ?o ?objs
        (do-for-fact ((?pr prioridad)) (eq ?pr:objetivo ?o) (bind ?pts (+ ?pts ?pr:peso))))
    (if (member$ ?a ?pref) then (bind ?pts (+ ?pts 3)))
    (foreach ?c ?cond
        (if (member$ ?a (send ?c get-recomienda_actividad)) then (bind ?pts (+ ?pts 2))))
    (assert (candidato (actividad ?a) (tipo (tipo-actividad ?a)) (zonas (zonas-actividad ?a)) (puntuacion ?pts))))

;;; 2. ESQUELETO SEMANAL --------------------------------------------------------
;;;  Enfoques: A = fuerza del tren inferior + aeróbico
;;;            B = fuerza del tren superior y tronco + aeróbico
;;;            C = equilibrio + actividad/deporte + flexibilidad
;;;  Así nunca se trabaja la fuerza del mismo grupo muscular dos días seguidos (SEGG).

(deffunction REFINAMIENTO::dias-semana (?n)
    (switch ?n
        (case 3 then (create$ "Lunes" "Miércoles" "Viernes"))
        (case 4 then (create$ "Lunes" "Martes" "Jueves" "Sábado"))
        (case 5 then (create$ "Lunes" "Martes" "Miércoles" "Viernes" "Sábado"))
        (case 6 then (create$ "Lunes" "Martes" "Miércoles" "Jueves" "Viernes" "Sábado"))
        (default (create$ "Lunes" "Martes" "Miércoles" "Jueves" "Viernes" "Sábado" "Domingo"))))

(defrule REFINAMIENTO::crear-programa
    (declare (salience 80))
    (parametros (dias ?d) (duracion ?m) (borg-min ?bn) (borg-max ?bx) (fc-min ?fn) (fc-max ?fx))
    (perfil (nivel ?n) (fc-maxima ?fc))
    ?p <- (object (is-a Persona))
    (not (object (is-a Programa)))
    =>
    (make-instance [programa] of Programa
        (programa_de ?p) (nivel_programa (symbol-to-instance-name ?n)) (dias_semana ?d) (duracion_sesion ?m)
        (fc_maxima ?fc) (fc_objetivo_min ?fn) (fc_objetivo_max ?fx)
        (borg_objetivo_min ?bn) (borg_objetivo_max ?bx))
    (bind ?nombres (dias-semana ?d))
    (bind ?enfoques (create$ A B C A B C C))
    (loop-for-count (?i 1 ?d) do
        (bind ?s (make-instance (sym-cat sesion- ?i) of Sesion
                     (numero_dia ?i) (dia_semana (nth$ ?i ?nombres))
                     (enfoque (str-cat (nth$ ?i ?enfoques))) (duracion_total ?m)))
        (slot-insert$ [programa] tiene_sesion ?i ?s)
        (assert (sesion-plan (numero ?i) (dia (nth$ ?i ?nombres)) (enfoque (nth$ ?i ?enfoques))
                             (instancia (instance-name ?s))))))

;;; 3. HUECOS DE CADA SESIÓN ----------------------------------------------------

;;; Minutos de calentamiento y de vuelta a la calma: 5 a 10 según la duración
(deffunction REFINAMIENTO::minutos-extremos (?duracion)
    (if (< ?duracion 45) then 5 else (if (< ?duracion 60) then 8 else 10)))

;;; Calentamiento: marcha suave + ejercicios de movilidad de 1 min (como máximo 5,
;;; el resto del tiempo se dedica a la marcha)
(defrule REFINAMIENTO::huecos-calentamiento
    (declare (salience 70))
    (parametros (duracion ?m))
    (sesion-plan (numero ?s) (estado pendiente))
    (not (ajuste (id huecos-cal) (origen ?s)))
    =>
    (assert (ajuste (id huecos-cal) (origen ?s)))
    (bind ?t (minutos-extremos ?m))
    (bind ?n (min 5 (- ?t 3)))
    (assert (hueco (sesion ?s) (fase calentamiento) (orden 1) (tipos marcha-suave) (minutos (- ?t ?n))))
    (loop-for-count (?i 2 (+ ?n 1)) do
        (assert (hueco (sesion ?s) (fase calentamiento) (orden ?i) (tipos calentamiento) (minutos 1)))))

;;; Vuelta a la calma: estiramientos (y respiración si hay enfermedad respiratoria)
(defrule REFINAMIENTO::huecos-vuelta-calma
    (declare (salience 70))
    (parametros (duracion ?m))
    (sesion-plan (numero ?s) (estado pendiente))
    (not (ajuste (id huecos-vc) (origen ?s)))
    =>
    (assert (ajuste (id huecos-vc) (origen ?s)))
    (bind ?t (minutos-extremos ?m))
    (bind ?n (max 2 (div (- ?t 2) 2)))
    (assert (hueco (sesion ?s) (fase vuelta-calma) (orden 80) (tipos marcha-suave) (minutos 2)))
    (loop-for-count (?i 1 ?n) do
        (assert (hueco (sesion ?s) (fase vuelta-calma) (orden (+ 80 ?i)) (tipos flexibilidad) (minutos 2)))))

(defrule REFINAMIENTO::hueco-respiratorio
    (declare (salience 69))
    (object (is-a Persona) (padece $? ?c $?))
    (object (is-a EnfermedadRespiratoria) (name ?c))
    (sesion-plan (numero ?s) (estado pendiente))
    (not (ajuste (id huecos-resp) (origen ?s)))
    =>
    (assert (ajuste (id huecos-resp) (origen ?s)))
    (assert (hueco (sesion ?s) (fase vuelta-calma) (orden 90) (tipos respiratorio) (minutos 2))))

;;; Parte principal de las sesiones A y B: fuerza (zona del día) + aeróbico
;;; (+ equilibrio si ese objetivo tiene peso alto)
(defrule REFINAMIENTO::huecos-principal-AB
    (declare (salience 70))
    (parametros (duracion ?m) (series ?se) (aerobico-primero ?ap))
    (prioridad (objetivo [Equilibrio]) (peso ?we))
    (sesion-plan (numero ?s) (enfoque ?e&A|B) (estado pendiente))
    (not (ajuste (id huecos-pAB) (origen ?s)))
    =>
    (assert (ajuste (id huecos-pAB) (origen ?s)))
    (bind ?p (- ?m (* 2 (minutos-extremos ?m))))
    (bind ?min-f (+ 2 ?se))                                   ; minutos por ejercicio de fuerza
    (bind ?nf (acotar (div (* ?p 0.4) ?min-f) 3 6))
    (bind ?ne (if (>= ?we 6) then 2 else (if (>= ?we 3) then 1 else 0)))
    ;; en sesiones cortas se reduce fuerza (mín. 2) y luego equilibrio (mín. 1)
    ;; para que el bloque aeróbico llegue a los 10 min recomendados
    (while (and (> ?nf 2) (< (- ?p (* ?nf ?min-f) (* ?ne 3)) 10)) do (bind ?nf (- ?nf 1)))
    (while (and (> ?ne 1) (< (- ?p (* ?nf ?min-f) (* ?ne 3)) 10)) do (bind ?ne (- ?ne 1)))
    (bind ?aer (max 10 (- ?p (* ?nf ?min-f) (* ?ne 3))))
    (bind ?zonas (if (eq ?e A) then (create$ inferior) else (create$ superior tronco)))
    (bind ?base-f (if (eq ?ap si) then 30 else 10))
    (bind ?base-a (if (eq ?ap si) then 10 else 40))
    (loop-for-count (?i 1 ?nf) do
        (assert (hueco (sesion ?s) (fase principal) (orden (+ ?base-f ?i)) (tipos fuerza) (zonas ?zonas) (minutos ?min-f))))
    (loop-for-count (?i 1 ?ne) do
        (assert (hueco (sesion ?s) (fase principal) (orden (+ 50 ?i)) (tipos equilibrio) (minutos 3))))
    (assert (hueco (sesion ?s) (fase principal) (orden ?base-a) (tipos aerobico deporte) (minutos ?aer))))

;;; Parte principal de la sesión C: equilibrio + actividad o deporte + flexibilidad extra
(defrule REFINAMIENTO::huecos-principal-C
    (declare (salience 70))
    (parametros (duracion ?m))
    (prioridad (objetivo [Equilibrio]) (peso ?we))
    (sesion-plan (numero ?s) (enfoque C) (estado pendiente))
    (not (ajuste (id huecos-pC) (origen ?s)))
    =>
    (assert (ajuste (id huecos-pC) (origen ?s)))
    (bind ?p (- ?m (* 2 (minutos-extremos ?m))))
    (bind ?ne (acotar (+ 2 (div ?we 3)) 2 5))
    (bind ?nfx (if (>= ?p 30) then 2 else 1))
    (while (and (> ?ne 2) (< (- ?p (* ?ne 3) (* ?nfx 2)) 10)) do (bind ?ne (- ?ne 1)))
    (bind ?act (max 10 (- ?p (* ?ne 3) (* ?nfx 2))))
    (loop-for-count (?i 1 ?ne) do
        (assert (hueco (sesion ?s) (fase principal) (orden (+ 10 ?i)) (tipos equilibrio) (minutos 3))))
    (assert (hueco (sesion ?s) (fase principal) (orden 40) (tipos deporte aerobico) (minutos ?act)))
    (loop-for-count (?i 1 ?nfx) do
        (assert (hueco (sesion ?s) (fase principal) (orden (+ 60 ?i)) (tipos flexibilidad) (minutos 2)))))

;;; 4. ASIGNACIÓN DE EJERCICIOS -------------------------------------------------

;;; ¿La actividad ya está en la sesión?
(deffunction REFINAMIENTO::en-sesion (?a ?sesion)
    (foreach ?e (send ?sesion get-tiene_ejercicio)
        (if (eq (send ?e get-actividad) ?a) then (return TRUE)))
    FALSE)

;;; Valor heurístico de un candidato para un hueco:
;;;   puntuación - 4 x veces ya usado (variedad entre sesiones)
;;;   + 3 si trabaja la zona del día; las actividades largas solo caben si
;;;   su duración es razonable para el hueco.
(deffunction REFINAMIENTO::valor-candidato (?c ?tipos ?zonas ?minutos)
    (bind ?v (- (fact-slot-value ?c puntuacion) (* 4 (fact-slot-value ?c usos))))
    (foreach ?z ?zonas
        (if (member$ ?z (fact-slot-value ?c zonas)) then (bind ?v (+ ?v 3))))
    ;; - 3 si además trabaja una zona que no es la del día (p. ej. el puente de
    ;;   glúteos en el día de tronco)
    (if (> (length$ ?zonas) 0) then
        (foreach ?z (fact-slot-value ?c zonas)
            (if (and (neq ?z global) (neq ?z especifica) (not (member$ ?z ?zonas)))
                then (bind ?v (- ?v 3)))))
    ;; + 6 a los ejercicios de uso específico (zona "especifica", p. ej. Kegel):
    ;;   solo llegan aquí si una enfermedad del usuario los recomienda
    (if (member$ especifica (fact-slot-value ?c zonas)) then (bind ?v (+ ?v 6)))
    ;; preferencia por el primer tipo aceptado del hueco
    (if (eq (fact-slot-value ?c tipo) (nth$ 1 ?tipos)) then (bind ?v (+ ?v 1)))
    ?v)

;;; ¿Respeta la zona muscular del día? (regla de no trabajar el mismo grupo
;;; muscular en días consecutivos). Los ejercicios de uso específico (zona
;;; "especifica", p. ej. suelo pélvico) caben en cualquier día.
(deffunction REFINAMIENTO::zona-compatible (?c ?zonas)
    (if (or (neq (fact-slot-value ?c tipo) fuerza) (= (length$ ?zonas) 0)
            (member$ especifica (fact-slot-value ?c zonas)))
        then (return TRUE))
    (foreach ?z ?zonas
        (if (member$ ?z (fact-slot-value ?c zonas)) then (return TRUE)))
    FALSE)

(deffunction REFINAMIENTO::mejor-candidato (?tipos ?zonas ?minutos ?sesion)
    (bind ?mejor FALSE)
    (bind ?vm -1000)
    (do-for-all-facts ((?c candidato)) (member$ ?c:tipo ?tipos)
        (if (and (or (eq ?c:tipo marcha-suave) (not (en-sesion ?c:actividad ?sesion)))
                 (zona-compatible ?c ?zonas)
                 (or (neq ?c:tipo deporte) (<= (send ?c:actividad get-duracion_bloque) (+ ?minutos 10))))
            then (bind ?v (valor-candidato ?c ?tipos ?zonas ?minutos))
                 ;; a igual valor se escoge por nombre, para que el resultado no
                 ;; dependa del orden de creación de los hechos
                 (if (or (> ?v ?vm)
                         (and (= ?v ?vm) (neq ?mejor FALSE)
                              (< (str-compare (str-cat (fact-slot-value ?c actividad))
                                              (str-cat (fact-slot-value ?mejor actividad))) 0)))
                     then (bind ?vm ?v) (bind ?mejor ?c))))
    ?mejor)

;;; Se llenan los huecos en orden (sesión, posición) para que el contador de
;;; usos reparta los ejercicios entre las sesiones
(defrule REFINAMIENTO::llenar-hueco
    (declare (salience 50))
    ?h <- (hueco (sesion ?s) (fase ?f) (orden ?o) (tipos $?ts) (zonas $?zs) (minutos ?min))
    (not (hueco (sesion ?s2&:(< ?s2 ?s))))
    (not (hueco (sesion ?s) (orden ?o2&:(< ?o2 ?o))))
    (sesion-plan (numero ?s) (instancia ?si))
    =>
    (bind ?c (mejor-candidato ?ts ?zs ?min ?si))
    (retract ?h)
    (if (neq ?c FALSE) then
        (bind ?a (fact-slot-value ?c actividad))
        ;; un ejercicio aeróbico (no deporte) no se alarga más allá de su bloque
        ;; habitual: si sobran 10 min o más se abre otro hueco aeróbico a continuación
        (if (and (eq (class ?a) EjercicioAerobico)
                 (>= (- ?min (send ?a get-duracion_bloque)) 10))
            then (assert (hueco (sesion ?s) (fase ?f) (orden (+ ?o 1)) (tipos $?ts) (zonas $?zs)
                                (minutos (- ?min (send ?a get-duracion_bloque)))))
                 (bind ?min (send ?a get-duracion_bloque)))
        (modify ?c (usos (+ 1 (fact-slot-value ?c usos))))
        (bind ?ep (make-instance (sym-cat ep- ?s - ?o) of EjercicioProgramado
                      (actividad ?a) (fase (str-cat ?f)) (orden_en_sesion ?o) (minutos_prog ?min)))
        (slot-insert$ ?si tiene_ejercicio (+ 1 (length$ (send ?si get-tiene_ejercicio))) ?ep)))

;;; Si una sesión se queda sin un hueco de fuerza o equilibrio (por falta de
;;; candidatos), sus minutos pasan al bloque aeróbico de la misma sesión
(defrule REFINAMIENTO::sesion-completa
    (declare (salience 40))
    ?sp <- (sesion-plan (numero ?s) (instancia ?si) (estado pendiente))
    (not (hueco (sesion ?s)))
    (parametros (duracion ?m))
    =>
    (bind ?usados 0)
    (bind ?aer FALSE)
    (foreach ?e (send ?si get-tiene_ejercicio)
        (bind ?usados (+ ?usados (send ?e get-minutos_prog)))
        (if (and (eq (send ?e get-fase) "principal")
                 (member$ (class (send ?e get-actividad)) (create$ EjercicioAerobico ActividadDeportiva))
                 (or (eq ?aer FALSE) (> (send ?e get-minutos_prog) (send ?aer get-minutos_prog))))
            then (bind ?aer ?e)))
    ;; el bloque aeróbico más largo absorbe la diferencia (en más o en menos, mínimo 10 min)
    (if (and (neq ?aer FALSE) (neq ?usados ?m))
        then (send ?aer put-minutos_prog (max 10 (+ (send ?aer get-minutos_prog) (- ?m ?usados)))))
    (modify ?sp (estado construida)))

;;; 5. DOSIFICACIÓN (refinamiento de cada ejercicio programado) -------------------

(defrule REFINAMIENTO::dosificar-calentamiento
    (declare (salience 30))
    ?e <- (object (is-a EjercicioProgramado) (fase ?f&"calentamiento"|"vuelta-calma") (intensidad_prog "") (actividad ?a))
    (test (or (eq ?f "calentamiento") (eq ?a [MarchaSuave])))
    =>
    (if (eq ?a [MarchaSuave])
        then (send ?e put-repeticiones_prog (str-cat (send ?e get-minutos_prog)
                 (if (eq ?f "calentamiento") then " min aumentando el ritmo poco a poco" else " min bajando el ritmo poco a poco")))
        else (send ?e put-series_prog 1)
             (send ?e put-repeticiones_prog (if (eq (send ?a get-por_cada_lado) "si") then "5-8 por lado" else "6-10")))
    (send ?e put-intensidad_prog "muy suave (Borg 8-10)"))

(defrule REFINAMIENTO::dosificar-aerobico
    (declare (salience 30))
    ?e <- (object (is-a EjercicioProgramado) (fase "principal") (intensidad_prog "") (actividad ?a))
    (test (member$ (class ?a) (create$ EjercicioAerobico ActividadDeportiva)))
    (parametros (borg-min ?bn) (borg-max ?bx) (fc-min ?fn) (fc-max ?fx) (usar-fc ?u) (intermitente ?it))
    =>
    (bind ?min (send ?e get-minutos_prog))
    (if (and (eq ?it si) (>= ?min 14) (neq (class ?a) ActividadDeportiva))
        then (bind ?b (if (>= ?min 27) then 3 else 2))
             (send ?e put-repeticiones_prog (str-cat ?b " bloques de " (div (- ?min (* 2 (- ?b 1))) ?b) " min con 2 min de descanso"))
        else (send ?e put-repeticiones_prog (str-cat ?min " min seguidos")))
    ;; las actividades de baja intensidad (< 3,5 MET: yoga, tai chi, petanca) no
    ;; se controlan por pulso sino por sensación de esfuerzo
    (send ?e put-intensidad_prog
        (if (and (eq (class ?a) ActividadDeportiva) (< (send ?a get-met) 3.5))
            then (str-cat "ritmo cómodo y controlado, Borg <= " ?bx)
            else (str-cat "Borg " ?bn "-" ?bx (if (eq ?u si) then (str-cat ", pulso " ?fn "-" ?fx " lpm") else ", según disnea")))))

(defrule REFINAMIENTO::dosificar-fuerza
    (declare (salience 30))
    ?e <- (object (is-a EjercicioProgramado) (intensidad_prog "") (actividad ?a))
    (test (eq (class ?a) EjercicioFuerza))
    (parametros (series ?s) (rep-min ?r1) (rep-max ?r2) (borg-max ?bx))
    =>
    (send ?e put-series_prog ?s)
    (send ?e put-repeticiones_prog (str-cat ?r1 "-" ?r2 (if (eq (send ?a get-por_cada_lado) "si") then " por lado" else "")))
    ;; el suelo pélvico se dosifica por contracciones mantenidas (guía Caja Madrid)
    (if (member$ [SueloPelvico] (send ?a get-trabaja_parte))
        then (send ?e put-repeticiones_prog "10 contracciones de 5 s con 5 s de relajación")
             (send ?e put-intensidad_prog "sin apretar glúteos ni abdomen y sin contener la respiración")
        else
    (send ?e put-intensidad_prog
        (str-cat (if (member$ [Mancuernas] (send ?a get-requiere_material)) then "peso ligero (0,5-1 kg al inicio), " else "")
                 "Borg <= " ?bx ", 1 min de descanso, soltar el aire al hacer fuerza"))))

;;; Tres formas de dosificar el equilibrio: posturas mantenidas (por defecto),
;;; desplazamientos (caminar en línea, con lastre) y ejercicios de repetición
;;; que también trabajan la fuerza (levantarse sin manos)
(defrule REFINAMIENTO::dosificar-equilibrio
    (declare (salience 30))
    ?e <- (object (is-a EjercicioProgramado) (intensidad_prog "") (actividad ?a))
    (test (eq (class ?a) EjercicioEquilibrio))
    (perfil (nivel ?n))
    (parametros (rep-min ?r1) (rep-max ?r2))
    =>
    (send ?e put-series_prog (if (eq ?n Inicial) then 2 else 3))
    (send ?e put-repeticiones_prog
        (if (member$ [Fuerza] (send ?a get-trabaja_objetivo)) then (str-cat ?r1 "-" ?r2 " repeticiones")
         else (if (member$ ?a (create$ [CaminarLinea] [DesplazamientosLastre])) then "recorrido de 5-10 pasos, ida y vuelta"
         else (if (eq ?n Inicial) then "mantener 10 s" else "mantener 15-20 s"))))
    (send ?e put-intensidad_prog (if (eq ?n Inicial) then "con apoyo en la silla" else "reduciendo el apoyo poco a poco")))

(defrule REFINAMIENTO::dosificar-flexibilidad
    (declare (salience 30))
    ?e <- (object (is-a EjercicioProgramado) (intensidad_prog "") (actividad ?a))
    (test (eq (class ?a) EjercicioFlexibilidad))
    (parametros (seg-estiramiento ?sg))
    =>
    (send ?e put-series_prog 3)
    (send ?e put-repeticiones_prog (str-cat "mantener " ?sg " s" (if (eq (send ?a get-por_cada_lado) "si") then " por lado" else "")))
    (send ?e put-intensidad_prog "tensión suave, sin dolor ni rebotes"))

(defrule REFINAMIENTO::dosificar-respiratorio
    (declare (salience 30))
    ?e <- (object (is-a EjercicioProgramado) (intensidad_prog "") (actividad ?a))
    (test (eq (class ?a) EjercicioRespiratorio))
    =>
    (send ?e put-series_prog 1)
    (send ?e put-repeticiones_prog "8-10 respiraciones lentas")
    (send ?e put-intensidad_prog "relajado"))


;;; ###########################################################################
;;;  MÓDULO SALIDA  (presentación y explicación)
;;; ###########################################################################

(defrule SALIDA::contraindicacion
    (declare (salience 100))
    (contraindicacion-absoluta)
    =>
    (printout t crlf)
    (linea "!" 78)
    (printout t "  NO SE PUEDE RECOMENDAR UN PROGRAMA DE EJERCICIO EN ESTE MOMENTO" crlf)
    (linea "!" 78)
    (printout t "Ha indicado estas situaciones, que son contraindicaciones para empezar a hacer ejercicio:" crlf)
    (do-for-all-facts ((?c contraindicacion-absoluta)) TRUE
        (printout t "  - " ?c:motivo crlf))
    (printout t crlf "Consulte con su médico. Cuando la situación esté controlada o resuelta," crlf)
    (printout t "vuelva a utilizar el sistema para obtener su programa de ejercicios." crlf)
    (halt))

(deffunction SALIDA::objetivo-texto (?o)
    (bind ?w 0)
    (do-for-fact ((?p prioridad)) (eq ?p:objetivo ?o) (bind ?w ?p:peso))
    (str-cat (send ?o get-nombre) " (" ?w ")"))

(defrule SALIDA::resumen-persona
    (declare (salience 90))
    ?p <- (object (is-a Persona) (nombre ?n) (edad ?e) (imc ?imc) (padece $?c))
    (perfil (grupo-edad ?g) (categoria-imc ?ci) (riesgo-caidas ?rc) (condicion-fisica ?cf)
            (puntos-condicion ?pc) (sedentario ?sd) (nivel ?ni) (fc-maxima ?fc))
    =>
    (printout t crlf)
    (linea "=" 78)
    (printout t "  PROGRAMA DE EJERCICIO PARA " ?n crlf)
    (linea "=" 78)
    (printout t "PERFIL (abstracción de los datos)" crlf)
    (printout t "  Edad: " ?e " años (" ?g ")   IMC: " ?imc " (" ?ci ")" crlf)
    (printout t "  Condición física: " ?cf " (" ?pc "/7 puntos)   Sedentario: " ?sd "   Riesgo de caídas: " ?rc crlf)
    (printout t "  Condiciones consideradas:" crlf)
    (if (= (length$ ?c) 0) then (printout t "    - ninguna" crlf))
    (foreach ?x ?c (printout t "    - " (send ?x get-nombre) crlf))
    (printout t "  Nivel del programa: " (upcase ?ni) "   FC máxima estimada (Tanaka): " ?fc " lpm" crlf))

;;; Las listas se imprimen en orden alfabético para que la salida no dependa
;;; del orden en que se crearon los hechos
(deffunction SALIDA::cadena-mayor (?a ?b) (> (str-compare ?a ?b) 0))

(defrule SALIDA::resumen-diagnostico
    (declare (salience 85))
    (parametros (dias ?d) (duracion ?m) (borg-min ?bn) (borg-max ?bx) (fc-min ?fn) (fc-max ?fx)
                (usar-fc ?u) (intermitente ?it) (aerobico-primero ?ap))
    =>
    (printout t crlf "OBJETIVOS (peso según la asociación heurística): "
        (objetivo-texto [Resistencia]) ", " (objetivo-texto [Fuerza]) ", "
        (objetivo-texto [Equilibrio]) ", " (objetivo-texto [Flexibilidad]) crlf)
    (printout t "CARACTERÍSTICAS DE EJERCICIO QUE SE EVITAN:" crlf)
    (if (not (any-factp ((?r restriccion-activa)) TRUE)) then (printout t "  - ninguna" crlf))
    (bind ?lineas (create$))
    (do-for-all-facts ((?r restriccion-activa)) TRUE
        (bind ?lineas (create$ ?lineas (str-cat (send ?r:restriccion get-nombre) " (" ?r:origen ")"))))
    (foreach ?l (sort cadena-mayor ?lineas) (printout t "  - " ?l crlf))
    (printout t crlf "PARÁMETROS: " ?d " sesiones por semana de " ?m " minutos. Intensidad: Borg " ?bn "-" ?bx)
    (if (eq ?u si) then (printout t ", pulso " ?fn "-" ?fx " lpm"))
    (printout t "." crlf)
    (if (eq ?it si) then (printout t "  El trabajo aeróbico se divide en bloques cortos con descansos." crlf))
    (if (eq ?ap si) then (printout t "  En las sesiones de fuerza se hace primero el aeróbico y después la fuerza." crlf)))

(defrule SALIDA::justificacion
    (declare (salience 80))
    =>
    (printout t crlf "POR QUÉ:" crlf)
    (bind ?textos (create$))
    (do-for-all-facts ((?m motivo)) TRUE (bind ?textos (create$ ?textos ?m:orden)))
    (bind ?ordenes (sort > ?textos))
    (bind ?impresos (create$))
    (foreach ?o ?ordenes
        (do-for-all-facts ((?m motivo)) (and (= ?m:orden ?o) (not (member$ ?m:texto ?impresos)))
            (printout t "  - " ?m:texto crlf)
            (bind ?impresos (create$ ?impresos ?m:texto)))))

(deffunction SALIDA::nombre-fase (?f)
    (switch ?f
        (case "calentamiento" then "Calentamiento")
        (case "principal" then "Parte principal")
        (default "Vuelta a la calma")))

(deffunction SALIDA::nombre-enfoque (?e)
    (switch ?e
        (case "A" then "fuerza del tren inferior + resistencia")
        (case "B" then "fuerza del tren superior y tronco + resistencia")
        (default "equilibrio + actividad + flexibilidad")))

;;; Ordena los ejercicios de una sesión por su posición
(deffunction SALIDA::ordenar-ejercicios (?lista)
    (bind ?res (create$))
    (bind ?pend ?lista)
    (while (> (length$ ?pend) 0) do
        (bind ?mejor (nth$ 1 ?pend))
        (foreach ?e ?pend
            (if (< (send ?e get-orden_en_sesion) (send ?mejor get-orden_en_sesion)) then (bind ?mejor ?e)))
        (bind ?res (create$ ?res ?mejor))
        (bind ?pend (delete-member$ ?pend ?mejor)))
    ?res)

(deftemplate SALIDA::impresa (slot numero))

(defrule SALIDA::imprimir-sesion
    (declare (salience 70))
    (object (is-a Programa) (tiene_sesion $? ?s $?))
    (object (is-a Sesion) (name ?s) (numero_dia ?n) (dia_semana ?d) (enfoque ?e) (tiene_ejercicio $?ej))
    (not (impresa (numero ?n)))
    (not (and (object (is-a Sesion) (numero_dia ?n2&:(< ?n2 ?n)))
              (not (impresa (numero ?n2)))))
    =>
    (assert (impresa (numero ?n)))
    (bind ?total 0)
    (foreach ?x ?ej (bind ?total (+ ?total (send ?x get-minutos_prog))))
    (printout t crlf)
    (linea "-" 78)
    (printout t "SESIÓN " ?n " - " ?d " - " (nombre-enfoque ?e) " (" ?total " min)" crlf)
    (linea "-" 78)
    (bind ?fase "")
    (foreach ?x (ordenar-ejercicios ?ej)
        (if (neq ?fase (send ?x get-fase))
            then (bind ?fase (send ?x get-fase))
                 (printout t "  " (nombre-fase ?fase) ":" crlf))
        (bind ?a (send ?x get-actividad))
        (printout t "    * " (send ?a get-nombre) " -- ")
        (if (> (send ?x get-series_prog) 1)
            then (printout t (send ?x get-series_prog) " series x "))
        (printout t (send ?x get-repeticiones_prog) " [" (send ?x get-intensidad_prog) "]" crlf)))

(defrule SALIDA::catalogo
    (declare (salience 60))
    =>
    (printout t crlf)
    (linea "=" 78)
    (printout t "CÓMO SE HACEN LOS EJERCICIOS DEL PROGRAMA" crlf)
    (linea "=" 78)
    (bind ?vistos (create$))
    (do-for-all-instances ((?e EjercicioProgramado)) TRUE
        (if (not (member$ ?e:actividad ?vistos)) then (bind ?vistos (create$ ?vistos ?e:actividad))))
    (foreach ?a ?vistos
        (printout t "- " (send ?a get-nombre) ": " (send ?a get-descripcion) crlf)))

(defrule SALIDA::precauciones
    (declare (salience 50))
    (object (is-a Persona) (padece $?c))
    =>
    (printout t crlf "PRECAUCIONES" crlf)
    (foreach ?x ?c
        (foreach ?t (send ?x get-precauciones)
            (printout t "  - " ?t crlf)))
    (printout t "  - El ejercicio nunca debe doler. Pare si nota dolor en el pecho, mareo, falta de aire" crlf)
    (printout t "    excesiva o palpitaciones, y consulte a su médico." crlf)
    (printout t "  - Beba agua antes, durante y después; use ropa cómoda y calzado que sujete bien el pie." crlf)
    (printout t "  - Cuando haga todo el programa con facilidad durante 4-6 semanas, pase al nivel siguiente." crlf)
    (linea "=" 78))

(defrule SALIDA::descartes
    (declare (salience 55))
    (exists (descartado))
    =>
    (printout t crlf "ACTIVIDADES DEL CATÁLOGO DESCARTADAS PARA USTED (y motivo):" crlf)
    (bind ?lineas (create$))
    (do-for-all-facts ((?d descartado)) TRUE
        (bind ?lineas (create$ ?lineas (str-cat (send ?d:actividad get-nombre) ": " ?d:causa))))
    (foreach ?l (sort cadena-mayor ?lineas) (printout t "  - " ?l crlf)))
