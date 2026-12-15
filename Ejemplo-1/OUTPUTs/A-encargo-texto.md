# Encargo de texto (AG-A)

## Pedido literal
«Creá una página web ilustrada en la que se cuente una versión breve (3 párrafos) de El gato con botas.»

## Público
Niños y niñas de 5 a 8 años. Lenguaje simple, cálido, frases cortas.

## Extensión
3 párrafos, de 50 a 80 palabras cada uno (150 a 240 palabras en total). Con título.

## Hechos que no pueden faltar
1. Un molinero muere y deja a su hijo menor solo un gato como herencia.
2. El gato pide un par de botas y un saco, y con ellos atrapa conejos y perdices que regala al rey en nombre del «Marqués de Carabás».
3. El gato hace que el joven se bañe en el río, grita que lo están ahogando y el rey lo rescata y le da ropas finas.
4. El gato se adelanta y logra que el ogro, dueño de un castillo, se transforme en ratón; el gato se lo come.
5. El joven, como Marqués de Carabás, recibe el castillo, se casa con la princesa y el gato vive feliz.

## Entradas y salidas
- AG-C (`ag-c-redactor-cuentos`)
  - Entrada: este encargo.
  - Salida: `OUTPUTs/01-cuento-borrador.md` (título y 3 párrafos).
- AG-D (`ag-d-revisor-ortografico`)
  - Entrada: `OUTPUTs/01-cuento-borrador.md`.
  - Salida: `OUTPUTs/02-cuento-revisado.md` (texto corregido) y `OUTPUTs/02-revision-cambios.md` (tabla de cambios).
