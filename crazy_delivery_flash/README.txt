# CRAZY DELIVERY - Flash / ActionScript 3.0

Este repositorio contiene un juego Flash real escrito en ActionScript 3.0.

## Compilar sin instalar programas en tu PC (GitHub Actions)

1. Crea un repositorio nuevo en GitHub.
2. Sube el contenido de este ZIP (incluida la carpeta `.github`) al repositorio.
3. Abre la pestaña **Actions** del repositorio.
4. Si GitHub pide habilitar Actions, acepta.
5. En el flujo **Build Crazy Delivery SWF**, pulsa **Run workflow**.
6. Espera a que termine. Si sale verde, abre la ejecución y busca **Artifacts**.
7. Descarga `CrazyDelivery-SWF`. Dentro estará `CrazyDelivery.swf`.
8. Abrí el SWF con Ruffle.

También se ejecuta automáticamente al subir cambios a la rama `main`.

## Controles
- A / D o flechas: moverse
- W / flecha arriba / espacio: saltar
- Enter / espacio: empezar
- Enter: continuar o reiniciar en la pantalla final

## Notas
- GitHub Actions compila en una máquina de GitHub; no instala nada en tu computadora.
- La compilación usa Apache Flex SDK 4.16.1 y sus componentes de Flash Player.
- Si el trabajo de Actions falla durante la instalación de componentes o la compilación, abre el registro del paso rojo y comparte el error para corregir el flujo.
