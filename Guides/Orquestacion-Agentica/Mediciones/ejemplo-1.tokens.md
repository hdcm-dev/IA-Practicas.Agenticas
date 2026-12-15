| Agente | Prof. | Lanzado por | Encargo | Solic. | Entrada | Caché escr. | Caché lect. | Salida | Procesados | Herram. | Lanzam. |
|---|---|---|---|---|---|---|---|---|---|---|---|
| hilo principal | 0 |  |  | 4 | 8 | 12.641 | 127.122 | 776 | 140.547 | 3 | 2 |
| ag-d-revisor-ortografico | 2 | ag-a-orquestador-cuento | Revisar el cuento | 3 | 6 | 5.887 | 12.618 | 2.187 | 20.698 | 3 | 0 |
| ag-a-orquestador-cuento | 1 | hilo principal | AG-A cuento | 6 | 12 | 11.449 | 46.802 | 1.635 | 59.898 | 5 | 2 |
| ag-c-redactor-cuentos | 2 | ag-a-orquestador-cuento | Redactar el cuento | 3 | 6 | 7.250 | 10.778 | 1.576 | 19.610 | 2 | 0 |
| ag-e-disenador-web | 2 | ag-b-orquestador-web | Maquetar la página | 3 | 6 | 6.480 | 13.701 | 1.952 | 22.139 | 3 | 0 |
| ag-f-disenador-grafico | 2 | ag-b-orquestador-web | Ilustrar la página | 4 | 8 | 18.157 | 28.640 | 12.156 | 58.961 | 7 | 0 |
| ag-b-orquestador-web | 1 | hilo principal | AG-B web | 7 | 14 | 14.628 | 68.461 | 1.792 | 84.895 | 6 | 2 |
| **TOTAL** |  |  |  | **30** | **60** | **76.492** | **308.122** | **22.074** | **406.748** | **29** | **6** |
