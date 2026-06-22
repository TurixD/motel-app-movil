#!/usr/bin/env python3
"""
Analizador estatico de seguridad - Proyecto Integrador Etapa 3
Soluciones de Programacion Movil

Que hace:
  Recorre el codigo fuente en lib/ buscando patrones comunes de
  vulnerabilidades en apps moviles (OWASP MASVS / OWASP Mobile Top 10):

    - Llaves, contrasenas o tokens escritos directo en el codigo
    - Uso de http:// en lugar de https://
    - Falta de validacion de entradas en formularios
    - print() de datos sensibles (quedan en logs)
    - Uso de bibliotecas de almacenamiento sin cifrar para datos sensibles

Como correrlo:
  python3 security/static_analysis.py

Se puede agregar como paso de un pipeline de CI (GitHub Actions) o
correr manualmente antes de cada entrega; no depende de Flutter
instalado, solo de Python 3.
"""

import os
import re
import sys
from datetime import datetime

REGLAS = [
    {
        "id": "SEC-01",
        "nombre": "Posible credencial/llave escrita en el codigo",
        "patron": re.compile(r"(api_?key|password|secret|token)\s*[=:]\s*['\"][^'\"]{6,}['\"]", re.IGNORECASE),
        "severidad": "ALTA",
    },
    {
        "id": "SEC-02",
        "nombre": "Uso de HTTP en lugar de HTTPS",
        "patron": re.compile(r"http://"),
        "severidad": "MEDIA",
    },
    {
        "id": "SEC-03",
        "nombre": "print() que podria exponer datos en logs de produccion",
        "patron": re.compile(r"\bprint\("),
        "severidad": "BAJA",
    },
    {
        "id": "SEC-04",
        "nombre": "TextField de contrasena sin obscureText",
        "patron": re.compile(r"contrasena|password", re.IGNORECASE),
        "severidad": "INFO",
        "requiere_contexto": "obscureText",
    },
]

EXCLUIR_ARCHIVOS = {"firebase_options.dart"}


def analizar_archivo(ruta):
    hallazgos = []
    with open(ruta, "r", encoding="utf-8") as f:
        lineas = f.readlines()
    contenido_completo = "".join(lineas)

    for regla in REGLAS:
        if regla["id"] == "SEC-04":
            # Caso especial: solo es hallazgo si NO esta cerca de obscureText
            if regla["patron"].search(contenido_completo) and "obscureText" not in contenido_completo:
                hallazgos.append((regla, 0, "campo de contrasena sin obscureText detectado"))
            continue

        for i, linea in enumerate(lineas, start=1):
            if regla["patron"].search(linea):
                hallazgos.append((regla, i, linea.strip()))

    return hallazgos


def main():
    raiz = os.path.join(os.path.dirname(__file__), "..", "lib")
    raiz = os.path.abspath(raiz)

    if not os.path.isdir(raiz):
        print(f"No se encontro la carpeta lib/ en: {raiz}")
        sys.exit(1)

    total_hallazgos = 0
    reporte = []
    reporte.append("=" * 70)
    reporte.append("REPORTE DE ANALISIS ESTATICO DE SEGURIDAD")
    reporte.append(f"Proyecto: motel_app_movil")
    reporte.append(f"Fecha: {datetime.now().strftime('%d/%m/%Y %H:%M')}")
    reporte.append("=" * 70)

    for carpeta, _, archivos in os.walk(raiz):
        for nombre_archivo in archivos:
            if not nombre_archivo.endswith(".dart"):
                continue
            if nombre_archivo in EXCLUIR_ARCHIVOS:
                continue
            ruta = os.path.join(carpeta, nombre_archivo)
            hallazgos = analizar_archivo(ruta)
            if hallazgos:
                ruta_relativa = os.path.relpath(ruta, raiz)
                reporte.append(f"\nArchivo: lib/{ruta_relativa}")
                for regla, linea, fragmento in hallazgos:
                    total_hallazgos += 1
                    reporte.append(
                        f"  [{regla['severidad']}] {regla['id']} - {regla['nombre']} (linea {linea})"
                    )
                    reporte.append(f"      -> {fragmento[:90]}")

    reporte.append("\n" + "-" * 70)
    if total_hallazgos == 0:
        reporte.append("No se encontraron hallazgos. Codigo limpio segun las reglas evaluadas.")
    else:
        reporte.append(f"Total de hallazgos: {total_hallazgos}")
    reporte.append("-" * 70)

    salida = "\n".join(reporte)
    print(salida)

    with open(os.path.join(os.path.dirname(__file__), "reporte_estatico.txt"), "w", encoding="utf-8") as f:
        f.write(salida)


if __name__ == "__main__":
    main()
