# Práctica 2 IA: SBC de programas de ejercicio para personas mayores

- `documentacion/memoria.pdf` (y `.docx` editable): la memoria completa.
- `ontologia/ontologia.ttl`: ontología OWL. Se abre con Protégé 5.
- `clips/`: código CLIPS comentado.
  - Ejecución interactiva: `clips -f2 ejecutar.clp`
  - Juegos de prueba: `clips -f2 prueba.clp < pruebas/casoN.txt`
- `clips/pruebas/salida_casoN.txt`: salidas originales de los 10 juegos de prueba.

Para regenerar la ontología y su traducción a CLIPS:

```
python3 generar_ontologia.py ontologia.ttl
owl2clips --input ontologia.ttl --format turtle --output ontologia.clp
```

Requiere `rdflib` y la librería `owl2else` de la asignatura (`pip install git+https://github.com/bejar/owl2else`), que incluye el comando `owl2clips`.
