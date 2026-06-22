#!/usr/bin/env python3
"""
Automatizacion de pruebas DINAMICAS de seguridad con MobSF
Proyecto Integrador Etapa 3 - Soluciones de Programacion Movil

MobSF (Mobile Security Framework) es de las herramientas mas usadas en
cursos de seguridad movil porque cubre analisis estatico Y dinamico del
mismo APK, y todo se puede automatizar por su API REST (no se necesita
estar dando clicks en la interfaz).

Requisitos previos (se hacen UNA sola vez en tu maquina, fuera de este
script, porque necesitan Docker):

    docker pull opensecurity/mobile-security-framework-mobsf
    docker run -it -p 8000:8000 opensecurity/mobile-security-framework-mobsf

Con MobSF corriendo en http://localhost:8000, copia tu API KEY (sale en
la pantalla de "API Docs" dentro de la propia interfaz de MobSF) y
pegala abajo en API_KEY, o pasala como variable de entorno MOBSF_API_KEY.

Uso:
    python3 security/dynamic_test_mobsf.py ruta/a/tu/app.apk

Que hace el script:
    1. Sube el APK a MobSF (upload)
    2. Dispara el analisis estatico  (scan)
    3. Inicia el analizador dinamico en el emulador de MobSF (dynamic/start_analysis)
    4. Al terminar las pruebas manuales dentro del emulador (login, CRUD,
       cerrar sesion), corre dynamic/stop_analysis para generar el PDF
    5. Descarga el reporte final en security/reporte_dinamico.pdf

Esto cumple con "pruebas dinamicas sobre el funcionamiento de la App"
que pide la Etapa 3, usando una sola herramienta para todo el flujo.
"""

import os
import sys
import time
import requests

MOBSF_URL = "http://localhost:8000"
API_KEY = os.environ.get("MOBSF_API_KEY", "PEGA_AQUI_TU_API_KEY")


def subir_apk(ruta_apk):
    with open(ruta_apk, "rb") as f:
        archivos = {"file": (os.path.basename(ruta_apk), f, "application/octet-stream")}
        resp = requests.post(
            f"{MOBSF_URL}/api/v1/upload",
            files=archivos,
            headers={"Authorization": API_KEY},
        )
    resp.raise_for_status()
    return resp.json()["hash"]


def analisis_estatico(hash_apk):
    resp = requests.post(
        f"{MOBSF_URL}/api/v1/scan",
        data={"hash": hash_apk},
        headers={"Authorization": API_KEY},
    )
    resp.raise_for_status()
    return resp.json()


def iniciar_dinamico(hash_apk):
    resp = requests.post(
        f"{MOBSF_URL}/api/v1/dynamic/start_analysis",
        data={"hash": hash_apk},
        headers={"Authorization": API_KEY},
    )
    resp.raise_for_status()
    print("Analisis dinamico iniciado. Usa el emulador de MobSF para:")
    print("  - Iniciar sesion en la app")
    print("  - Cambiar el estado de una habitacion (CRUD)")
    print("  - Generar un reporte de mantenimiento")
    print("  - Cerrar sesion")
    input("Cuando termines las pruebas manuales, presiona ENTER para detener el analisis...")


def detener_dinamico(hash_apk):
    resp = requests.post(
        f"{MOBSF_URL}/api/v1/dynamic/stop_analysis",
        data={"hash": hash_apk},
        headers={"Authorization": API_KEY},
    )
    resp.raise_for_status()


def descargar_reporte_pdf(hash_apk, destino):
    resp = requests.post(
        f"{MOBSF_URL}/api/v1/download_pdf",
        data={"hash": hash_apk},
        headers={"Authorization": API_KEY},
    )
    resp.raise_for_status()
    with open(destino, "wb") as f:
        f.write(resp.content)
    print(f"Reporte guardado en: {destino}")


def main():
    if len(sys.argv) != 2:
        print("Uso: python3 dynamic_test_mobsf.py ruta/a/tu/app.apk")
        sys.exit(1)

    ruta_apk = sys.argv[1]
    if API_KEY == "PEGA_AQUI_TU_API_KEY":
        print("Falta configurar tu API_KEY de MobSF (variable MOBSF_API_KEY).")
        sys.exit(1)

    print("Subiendo APK a MobSF...")
    hash_apk = subir_apk(ruta_apk)

    print("Corriendo analisis estatico dentro de MobSF...")
    analisis_estatico(hash_apk)

    print("Iniciando analisis dinamico (emulador)...")
    iniciar_dinamico(hash_apk)

    print("Deteniendo analisis dinamico y generando reporte...")
    detener_dinamico(hash_apk)
    time.sleep(3)

    destino = os.path.join(os.path.dirname(__file__), "reporte_dinamico.pdf")
    descargar_reporte_pdf(hash_apk, destino)


if __name__ == "__main__":
    main()
