;;; ===========================================================================
;;;  SBC "Programa de ejercicio para personas mayores"
;;;  Práctica de Sistemas Basados en el Conocimiento - IA (FIB, UPC) 2026/27 1Q
;;;
;;;  main.clp : módulo MAIN, plantillas de hechos compartidas y funciones
;;;             genéricas. Se carga ANTES que la ontología (ontologia.clp)
;;;             para que las clases queden en el módulo MAIN y se exporten.
;;;
;;;  Orden de carga (ver ejecutar.clp):
;;;      main.clp -> ontologia.clp -> programa.clp -> (reset) -> (run)
;;; ===========================================================================

(defmodule MAIN (export ?ALL))

;;; ---------------------------------------------------------------------------
;;;  PLANTILLAS (hechos de control y resultados intermedios)
;;; ---------------------------------------------------------------------------

;;; Si existe, las respuestas leídas se repiten en pantalla (juegos de prueba)
(deftemplate MAIN::modo-eco)

;;; Marca de pregunta ya realizada (controla el orden del diálogo)
(deftemplate MAIN::preguntado
    (slot id (type SYMBOL)))

;;; Datos del usuario que no forman parte de la clase Persona de la ontología
(deftemplate MAIN::dato
    (slot nombre (type SYMBOL))
    (slot valor))

;;; Contraindicación absoluta detectada: el sistema no genera programa
(deftemplate MAIN::contraindicacion-absoluta
    (slot motivo (type STRING)))

;;; Perfil abstracto de la persona (resultado de la abstracción de datos)
(deftemplate MAIN::perfil
    (slot grupo-edad (type SYMBOL) (default desconocido))           ; mayor-joven | mayor | muy-mayor
    (slot categoria-imc (type SYMBOL) (default desconocido))        ; bajo-peso | normal | sobrepeso | obesidad
    (slot riesgo-caidas (type SYMBOL) (default desconocido))        ; bajo | medio | alto
    (slot puntos-condicion (type INTEGER) (default -1))
    (slot condicion-fisica (type SYMBOL) (default desconocido))     ; baja | media | alta
    (slot sedentario (type SYMBOL) (default desconocido))           ; si | no
    (slot nivel (type SYMBOL) (default desconocido))                ; nombre de instancia de NivelPrograma
    (slot fc-maxima (type INTEGER) (default 0)))

;;; Peso de cada objetivo para esta persona (asociación heurística)
(deftemplate MAIN::prioridad
    (slot objetivo (type INSTANCE-NAME))
    (slot peso (type INTEGER) (default 1)))

;;; Evita sumar dos veces la misma aportación a un objetivo
(deftemplate MAIN::aportacion
    (slot origen)
    (slot objetivo (type INSTANCE-NAME))
    (slot tipo (type SYMBOL)))

;;; Característica de ejercicio prohibida para esta persona y por qué
(deftemplate MAIN::restriccion-activa
    (slot restriccion (type INSTANCE-NAME))
    (slot origen (type STRING)))

;;; Parámetros del programa (los refina la asociación heurística)
(deftemplate MAIN::parametros
    (slot dias (type INTEGER))
    (slot duracion (type INTEGER))
    (slot borg-min (type INTEGER))
    (slot borg-max (type INTEGER))
    (slot fc-min (type INTEGER))
    (slot fc-max (type INTEGER))
    (slot usar-fc (type SYMBOL) (default si))
    (slot intermitente (type SYMBOL) (default no))
    (slot aerobico-primero (type SYMBOL) (default no))
    (slot series (type INTEGER))
    (slot rep-min (type INTEGER))
    (slot rep-max (type INTEGER))
    (slot seg-estiramiento (type INTEGER)))

;;; Marca de ajuste de parámetros ya aplicado
(deftemplate MAIN::ajuste
    (slot id)
    (slot origen))

;;; Justificación que se mostrará al usuario
(deftemplate MAIN::motivo
    (slot orden (type INTEGER) (default 50))
    (slot texto (type STRING)))

;;; Actividad del catálogo apta para la persona
(deftemplate MAIN::candidato
    (slot actividad (type INSTANCE-NAME))
    (slot tipo (type SYMBOL))          ; calentamiento aerobico fuerza equilibrio flexibilidad respiratorio deporte
    (multislot zonas (type SYMBOL))    ; superior inferior tronco global
    (slot puntuacion (type INTEGER))
    (slot usos (type INTEGER) (default 0)))

;;; Actividad descartada y causa (para explicar la solución)
(deftemplate MAIN::descartado
    (slot actividad (type INSTANCE-NAME))
    (slot causa (type STRING)))

;;; Esqueleto de una sesión de la semana
(deftemplate MAIN::sesion-plan
    (slot numero (type INTEGER))
    (slot dia (type STRING))
    (slot enfoque (type SYMBOL))       ; A | B | C
    (slot instancia (type INSTANCE-NAME))
    (slot estado (type SYMBOL) (default pendiente)))

;;; Hueco de una sesión que hay que llenar con un ejercicio (construcción)
(deftemplate MAIN::hueco
    (slot sesion (type INTEGER))
    (slot fase (type SYMBOL))          ; calentamiento principal vuelta-calma
    (slot orden (type INTEGER))
    (multislot tipos (type SYMBOL))    ; tipos de candidato aceptados, por preferencia
    (multislot zonas (type SYMBOL))    ; zonas preferidas (vacío = cualquiera)
    (slot minutos (type INTEGER)))

;;; ---------------------------------------------------------------------------
;;;  FUNCIONES GENÉRICAS
;;; ---------------------------------------------------------------------------

;;; Pertenencia de un valor a un multicampo
(deffunction MAIN::contiene (?x $?lista)
    (if (member$ ?x ?lista) then TRUE else FALSE))

;;; Máximo / mínimo de dos enteros acotados
(deffunction MAIN::acotar (?x ?min ?max)
    (max ?min (min ?max ?x)))

;;; Imprime una línea de separación
(deffunction MAIN::linea (?c ?n)
    (bind ?s "")
    (loop-for-count (?i 1 ?n) do (bind ?s (str-cat ?s ?c)))
    (printout t ?s crlf))

;;; Regla inicial: presenta el sistema y pasa el control a las preguntas
(defrule MAIN::inicio
    (declare (salience 10))
    =>
    (printout t crlf)
    (linea "=" 78)
    (printout t "  SISTEMA EXPERTO DE PROGRAMAS DE EJERCICIO FÍSICO PARA PERSONAS MAYORES" crlf)
    (printout t "  Basado en las guías de la SEGG, el Ayuntamiento de Madrid, el HRU de Málaga," crlf)
    (printout t "  la SEH-LELHA y 'Ejercicio físico es salud'." crlf)
    (linea "=" 78)
    (printout t "Responda a las preguntas escribiendo el número o el valor que se pide." crlf crlf)
    (focus PREGUNTAS ABSTRACCION ASOCIACION REFINAMIENTO SALIDA))
