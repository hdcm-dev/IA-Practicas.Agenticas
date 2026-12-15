#!/usr/bin/env python3
"""medir-tokens.py: mide los tokens de una sesión de Claude Code, agente por agente.

Lee el transcripto del hilo principal (<sesión>.jsonl) y los de sus subagentes
(<sesión>/subagents/**/agent-*.jsonl, con su .meta.json) y da, por agente:

  solicitudes   llamadas a la API (una por par message.id + requestId)
  entrada       input_tokens (entrada sin caché)
  cache_escr    cache_creation_input_tokens (entrada escrita en la caché)
  cache_lect    cache_read_input_tokens (entrada leída de la caché)
  salida        output_tokens
  procesados    entrada + cache_escr + cache_lect + salida (no depende de la caché)
  herramientas  usos de herramientas, y cuántos fueron Agent (lanzamientos)
  lanzado_por   quién lanzó al subagente (cruza el toolUseId del .meta.json con los usos de Agent)

Claude Code repite el bloque usage en cada línea de contenido de un mismo mensaje.
Por eso se cuenta una sola vez cada par (message.id, requestId): la primera vez que aparece.

Uso:
  python3 -I medir-tokens.py RUTA/<sesión>.jsonl [--md salida.md] [--json salida.json]
Sólo lee archivos.
"""
import glob
import json
import os
import sys
from collections import OrderedDict

CAMPOS = ('solicitudes', 'entrada', 'cache_escr', 'cache_lect', 'salida', 'procesados',
          'herramientas', 'lanzamientos')


def medir_archivo(ruta):
    """Suma el uso de un transcripto, deduplicando por (message.id, requestId)."""
    tot = dict.fromkeys(CAMPOS, 0)
    vistos, usos, lanzados = set(), set(), set()
    modelos = set()
    with open(ruta, encoding='utf-8', errors='ignore') as f:
        for linea in f:
            try:
                d = json.loads(linea)
            except ValueError:
                continue
            msg = d.get('message') or {}
            if d.get('type') != 'assistant' or not isinstance(msg, dict):
                continue
            for bloque in msg.get('content') or []:
                if isinstance(bloque, dict) and bloque.get('type') == 'tool_use' and bloque.get('id') not in usos:
                    usos.add(bloque.get('id'))
                    tot['herramientas'] += 1
                    if bloque.get('name') in ('Agent', 'Task'):
                        tot['lanzamientos'] += 1
                        lanzados.add(bloque.get('id'))
            u = msg.get('usage')
            if not u:
                continue
            clave = (msg.get('id'), d.get('requestId'))
            if clave in vistos:
                continue
            vistos.add(clave)
            if msg.get('model'):
                modelos.add(msg['model'])
            tot['solicitudes'] += 1
            tot['entrada'] += u.get('input_tokens', 0)
            tot['cache_escr'] += u.get('cache_creation_input_tokens', 0)
            tot['cache_lect'] += u.get('cache_read_input_tokens', 0)
            tot['salida'] += u.get('output_tokens', 0)
    tot['procesados'] = tot['entrada'] + tot['cache_escr'] + tot['cache_lect'] + tot['salida']
    return tot, sorted(modelos), lanzados


def medir_sesion(principal):
    filas, quien = [], {}
    tot, modelos, lanzados = medir_archivo(principal)
    quien.update(dict.fromkeys(lanzados, 'hilo principal'))
    filas.append(OrderedDict(agente='hilo principal', profundidad=0, descripcion='', lanzado_por='',
                             modelos=modelos, **tot))
    base = principal[:-len('.jsonl')]
    metas = []
    for ruta in sorted(glob.glob(os.path.join(base, 'subagents', '**', 'agent-*.jsonl'), recursive=True)):
        meta = {}
        ruta_meta = ruta[:-len('.jsonl')] + '.meta.json'
        if os.path.exists(ruta_meta):
            with open(ruta_meta, encoding='utf-8') as f:
                meta = json.load(f)
        tot, modelos, lanzados = medir_archivo(ruta)
        nombre = meta.get('agentType', os.path.basename(ruta))
        quien.update(dict.fromkeys(lanzados, nombre))
        metas.append(meta)
        filas.append(OrderedDict(agente=nombre, profundidad=meta.get('spawnDepth', ''),
                                 descripcion=meta.get('description', ''), lanzado_por='',
                                 modelos=modelos, **tot))
    for fila, meta in zip(filas[1:], metas):
        fila['lanzado_por'] = quien.get(meta.get('toolUseId'), '?')
    total = OrderedDict(agente='TOTAL', profundidad='', descripcion='', lanzado_por='', modelos=[])
    for c in CAMPOS:
        total[c] = sum(f[c] for f in filas)
    return filas, total


def a_markdown(filas, total):
    cab = ['Agente', 'Prof.', 'Lanzado por', 'Encargo', 'Solic.', 'Entrada', 'Caché escr.', 'Caché lect.',
           'Salida', 'Procesados', 'Herram.', 'Lanzam.']
    lineas = ['| ' + ' | '.join(cab) + ' |', '|' + '---|' * len(cab)]
    for f in filas + [total]:
        celdas = [f['agente'], str(f['profundidad']), f['lanzado_por'], f['descripcion']] + \
                 [f'{f[c]:,}'.replace(',', '.') for c in CAMPOS[:-2]] + \
                 [str(f['herramientas']), str(f['lanzamientos'])]
        if f is total:
            celdas = [f'**{c}**' if c else c for c in celdas]
        lineas.append('| ' + ' | '.join(celdas) + ' |')
    return '\n'.join(lineas) + '\n'


def main(args):
    if not args or args[0].startswith('-'):
        sys.exit(__doc__)
    principal = args[0]
    salida_md = args[args.index('--md') + 1] if '--md' in args else None
    salida_json = args[args.index('--json') + 1] if '--json' in args else None
    filas, total = medir_sesion(principal)
    md = a_markdown(filas, total)
    if salida_md:
        with open(salida_md, 'w', encoding='utf-8') as f:
            f.write(md)
    if salida_json:
        with open(salida_json, 'w', encoding='utf-8') as f:
            json.dump({'agentes': filas, 'total': total}, f, ensure_ascii=False, indent=2)
    print(md)


if __name__ == '__main__':
    main(sys.argv[1:])
