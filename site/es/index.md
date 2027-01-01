Canonical: https://fusebar.clothpath.com/es/

Actualizado: 2027-01-01

# FuseBar, una app gratis para la barra de menús del Mac

Más espacio para el código.

FuseBar es una app nativa y gratuita para la barra de menús de macOS que reúne en un solo anillo el estado del sistema, el cambio de apps, el sonido, Bluetooth, las fuentes de entrada y Mantener activo.

Oculta el Dock y los iconos del sistema duplicados, y accede a todo desde ese anillo.

[Descargar para macOS](https://github.com/huanglizhuo/FuseBar/releases/download/v1.7.0/FuseBar-1.7.0-macOS.zip) [Código en GitHub ↗](https://github.com/huanglizhuo/FuseBar)

Gratis · macOS 14 o posterior · chip de Apple & Intel · notarizada por Apple

Versión 1.7.0 · publicada el 31 de diciembre de 2026 · [Historial de cambios](https://fusebar.clothpath.com/changelog/)

![Panel de inicio de FuseBar con apps abiertas, búsqueda, filas de estado y control de volumen (datos de ejemplo)](https://fusebar.clothpath.com/assets/img/home-panel-es.webp)

El panel de inicio, generado por la app con datos de ejemplo.

## FuseBar en 24 segundos

[Descargar el vídeo de presentación (MP4)](https://fusebar.clothpath.com/assets/fusebar-intro.mp4)

Una animación con música y subtítulos, sin locución: la barra de menús muestra un 15 % en rojo, el panel Energía enumera las apps que más consumen, se encuentra un proceso node olvidado y se finaliza tras confirmarlo, cuatro iconos de estado se funden en un anillo, basta escribir para conectar unos AirPods y abrir Xcode, la pantalla se mantiene encendida, el Dock se oculta, ⌘1 a ⌘3 cambian de app y el anillo se convierte en el icono de la app. Los paneles se generaron a partir de FuseBar 1.7.0 con datos de ejemplo; no es la grabación de un Mac real.

## Cambia de Wi-Fi, Bluetooth y salida de sonido desde los menús laterales

Sonido, Wi-Fi, Bluetooth, Batería, Fuente de entrada y Mantener activo se abren junto al panel. Las salidas de sonido se ordenan por uso reciente (incluidos los auriculares Bluetooth desconectados) y mantienen su posición mientras el menú está abierto.

- Salida — Conecta unos auriculares Bluetooth enlazados y cambia la salida en un solo paso.
- Wi-Fi — Conéctate a redes personales; el permiso para ver los nombres de red es opcional.
- Mantener activo — Como caffeinate: sin límite, 1 o 5 horas, o hasta una hora concreta, y se detiene si el Mac se calienta demasiado. Al cerrar la tapa, el Mac entra igualmente en reposo.

[Cómo cambiar la salida de audio en un Mac](https://fusebar.clothpath.com/switch-audio-output-mac/) [Cómo evitar que un Mac entre en reposo](https://fusebar.clothpath.com/keep-mac-awake/)

![Panel principal de FuseBar junto al menú lateral de Wi-Fi (datos de ejemplo)](https://fusebar.clothpath.com/assets/img/side-wifi-es.webp)

El menú lateral se abre junto a su fila y pasa al otro lado cerca del borde de la pantalla.

## Abre apps y conecta dispositivos escribiendo

Escribe un nombre y pulsa Retorno. Un único campo de búsqueda abre las apps instaladas por nombre, iniciales o pinyin; además cambia la salida de sonido, conecta dispositivos Bluetooth, cambia de fuente de entrada y abre paneles de Ajustes del Sistema.

- Apertura rápida — Graba un atajo global que abre FuseBar con el cursor en el campo de búsqueda.
- ↵ — Ejecuta el resultado; su categoría y su acción aparecen junto al nombre.
- → ← — Abre un menú lateral de estado o vuelve atrás.
- ⌘1–9 — Cambia entre las nueve primeras apps abiertas sin cerrar el menú.

[Cómo abrir apps del Mac escribiendo](https://fusebar.clothpath.com/open-mac-apps-by-typing/)

![La búsqueda de FuseBar muestra salidas de sonido y un dispositivo Bluetooth, cada uno con su acción (datos de ejemplo)](https://fusebar.clothpath.com/assets/img/search-es.webp)

Los resultados de sonido y Bluetooth indican qué hará Retorno antes de que lo pulses.

## Oculta el Dock y ten apps y proyectos a mano

La vista de código sustituye las filas de estado por iconos compactos y accesos directos del proyecto actual: abre su carpeta, su URL de vista previa o su repositorio en las apps que ya usas.

- Apps — Hasta doce apps abiertas, las más recientes primero; clic derecho para salir.
- Proyectos — Ábrelos en Finder, VS Code, Cursor, Zed, Xcode o Terminal.
- Batería baja — Con menos del 20 % y sin corriente, el icono pasa a ser el porcentaje en rojo con un signo de exclamación; se puede desactivar en Ajustes.

[Cómo cambiar de app sin el Dock](https://fusebar.clothpath.com/switch-apps-without-dock/)

![Vista de código de FuseBar con apps abiertas, iconos de estado compactos y accesos del proyecto (datos de ejemplo)](https://fusebar.clothpath.com/assets/img/coding-es.webp)

La vista de código deja el estado en una fila y coloca al lado el proyecto actual.

## Funciones, privacidad y límites de FuseBar

Lo que hace y lo que no toca, según el comportamiento actual de la app.

**Gratis y nativa**

Creada con Swift y AppKit. Binario universal, firmado con Developer ID y notarizado por Apple.

Sin cuenta, anuncios, suscripción ni analíticas. Nunca busca actualizaciones en segundo plano.

**El anillo de la barra de menús**

El arco exterior es la batería; en el centro, Wi-Fi o sonido; debajo, cuatro puntos de volumen y un indicador del estado prioritario.

Los datos que no puede obtener quedan en blanco o como desconocidos; nunca se adivinan.

**Cinco idiomas**

La app está disponible en inglés, chino simplificado, japonés, francés y español.

Sigue los idiomas preferidos de tu Mac.

**Fuentes de entrada**

Elige cualquier fuente de entrada activada por su icono nativo. Tras el cambio, el anillo puede mostrarla un momento o dejarla visible.

Los cambios de modo dentro de un método de entrada de terceros pueden no cambiar la fuente de entrada del sistema.

**Energía**

Muestra el consumo de todo el Mac y las ocho apps que más energía de CPU usan, con sugerencias y un botón para salir de ellas.

Solo mide mientras el panel está abierto. Las cifras por app no incluyen la pantalla ni la GPU.

**Datos locales y permisos**

Las preferencias y las listas de uso reciente se quedan en los ajustes locales de tu Mac. El diagnóstico copiado omite los nombres de dispositivos, redes y proyectos.

El permiso de Bluetooth es opcional. La ubicación solo se pide para los nombres de redes Wi-Fi, nunca para las coordenadas.

**Barra de menús y Dock**

Tú ocultas los iconos del sistema duplicados en Ajustes del Sistema y activas la ocultación automática del Dock, en los paneles de ajustes que enlaza la app.

FuseBar nunca mueve ni oculta otros elementos de la barra de menús, no inyecta nada en ellos y nunca cambia los ajustes del Dock.

**Límites de red y hardware**

El estado de Wi-Fi indica la conexión, no si hay acceso a Internet.

Algunos accesorios Bluetooth LE y los dispositivos cuyo volumen solo se controla desde el propio aparato tienen limitaciones.

## Precio, requisitos y descarga de FuseBar

| Dato | FuseBar |
| --- | --- |
| Precio | 0 $, sin compras dentro de la app |
| Versión actual | 1.7.0, publicada el 31 de diciembre de 2026 |
| Descargar | [FuseBar 1.7.0 ZIP](https://github.com/huanglizhuo/FuseBar/releases/download/v1.7.0/FuseBar-1.7.0-macOS.zip) (3.4 MB) |
| Sistema | macOS 14 o posterior |
| Procesadores | Chip de Apple e Intel |
| Idiomas de la interfaz | Inglés, chino simplificado, japonés, francés y español |
| Permisos | Bluetooth y Localización, ambos opcionales |
| Distribución | GitHub Releases, firmada con Developer ID y notarizada por Apple |

Última comprobación de los datos: 2026-12-27

## ¿FuseBar, Bartender o Caffeine?

Son herramientas de distinto tipo. FuseBar no sustituye a un gestor de la barra de menús.

| Aspecto | FuseBar | Gestores de la barra de menús, como Bartender | Herramientas contra el reposo, como Caffeine |
| --- | --- | --- | --- |
| Función principal | Estado, cambio de apps y control de dispositivos en un solo panel | Gestionar qué elementos se muestran en la barra de menús | Evitar que el Mac entre en reposo, que se atenúe la pantalla o que se active el salvapantallas |
| Oculta los iconos de otras apps | No | Sí | No figura entre sus funciones |
| Mantiene el Mac activo | Sí, con Mantener activo; al cerrar la tapa, el Mac entra igualmente en reposo | No figura entre sus funciones | Sí, con límite de tiempo opcional |
| Precio | Gratis | Bartender es de pago, con prueba gratuita | Caffeine es de código abierto (licencia MIT); su web no indica ningún precio |
| Elígelo si | Quieres el estado y los controles habituales en un solo sitio | Quieres ocultar o reordenar los iconos de otras apps | Solo quieres un interruptor en la barra de menús que evite el reposo |

Fuentes: los datos de Bartender proceden de nuestra [comparativa entre FuseBar y Bartender](https://fusebar.clothpath.com/fusebar-vs-bartender/), que enlaza a su web oficial; los de Caffeine, de [caffeine-app.net](https://www.caffeine-app.net/). Comprobado el 2026-12-27

## Preguntas sobre FuseBar

### ¿Cómo evito que mi Mac entre en reposo?

Inicia una sesión contra el reposo, que mantiene la pantalla encendida y el Mac activo hasta que la detengas o se acabe el tiempo. En FuseBar, abre Mantener activo y elige sin límite, 1 o 5 horas, o una hora concreta; al cerrar la tapa, el Mac entra igualmente en reposo. [Formas de mantener activo un Mac](https://fusebar.clothpath.com/keep-mac-awake/)

### ¿Cómo cambio rápido la salida de sonido en un Mac?

Elige la salida desde un control de la barra de menús o escribe su nombre en un campo de búsqueda. FuseBar muestra primero las salidas usadas recientemente, incluidos los auriculares Bluetooth desconectados, y conecta y cambia en un solo paso. [Cómo cambiar la salida de audio en un Mac](https://fusebar.clothpath.com/switch-audio-output-mac/)

### ¿Cómo abro apps en un Mac sin el Dock?

Activa la ocultación automática del Dock y abre las apps escribiendo su nombre. El campo de búsqueda de FuseBar encuentra las apps instaladas por nombre, iniciales o pinyin, y su panel muestra hasta 12 apps abiertas. [Cómo cambiar de app sin el Dock](https://fusebar.clothpath.com/switch-apps-without-dock/)

### ¿Cómo oculto los iconos del sistema duplicados en la barra de menús del Mac?

Desactívalos tú en Ajustes del Sistema → Barra de menús, o en Centro de Control en versiones anteriores de macOS. FuseBar muestra ese estado en su anillo y su panel, pero nunca cambia el ajuste por ti. [Si quieres gestionar los iconos de otras apps](https://fusebar.clothpath.com/fusebar-vs-bartender/)

### ¿FuseBar es gratis?

Sí. FuseBar es gratis, sin cuenta, anuncios, suscripción ni compras dentro de la app. Se descarga desde GitHub Releases.

### ¿FuseBar oculta otros iconos de la barra de menús?

No. FuseBar nunca oculta, mueve ni cambia los iconos de otras apps. Puedes ocultar tú los iconos del sistema duplicados en Ajustes del Sistema.

### ¿En qué se diferencia FuseBar de Bartender?

Bartender gestiona los iconos que ya tienes en la barra de menús. FuseBar lleva el estado del sistema y los controles habituales a su propio panel y no toca los demás iconos. [Ver la comparativa](https://fusebar.clothpath.com/fusebar-vs-bartender/).

### ¿Puede FuseBar sustituir a Caffeine?

Para mantener la pantalla encendida y el Mac activo, sí: usa Mantener activo sin límite, durante 1 o 5 horas, o hasta una hora concreta. Se detiene si el Mac se calienta demasiado.

### ¿Por qué FuseBar pide permiso de ubicación?

Solo porque macOS lo exige para mostrar los nombres de las redes Wi-Fi y buscar redes. Es opcional, y FuseBar nunca pide tus coordenadas.

### ¿El Mac sigue activo con la tapa cerrada?

No. Al cerrar la tapa, el Mac entra igualmente en reposo, incluso con Mantener activo en marcha.

### ¿Qué Mac y versiones de macOS son compatibles?

macOS 14 o posterior, en Mac con chip de Apple y con Intel.

### ¿FuseBar recopila datos?

No. La app FuseBar no tiene analíticas ni servidores del desarrollador; las preferencias y las listas de uso reciente se quedan en tu Mac. [Leer la política de privacidad](https://fusebar.clothpath.com/privacy/).

### ¿FuseBar es de código abierto?

No. El código fuente es público en [GitHub](https://github.com/huanglizhuo/FuseBar) y cualquiera puede leerlo, pero el repositorio no tiene archivo de licencia, así que no concede los derechos que daría una licencia de código abierto, como reutilizar o redistribuir el código.

### ¿FuseBar está en el Mac App Store?

No. FuseBar no está disponible en el Mac App Store. Descárgalo desde [GitHub Releases](https://github.com/huanglizhuo/FuseBar/releases), donde las versiones están firmadas con Developer ID y notarizadas por Apple.

### ¿FuseBar funciona en macOS 26 Tahoe?

Sí. FuseBar se desarrolla y se prueba en macOS 26 Tahoe. La versión más antigua compatible es macOS 14.

### ¿En qué se diferencia FuseBar de Raycast o del Centro de Control?

Coinciden en algunas cosas, pero FuseBar gira en torno a un anillo en la barra de menús que muestra de un vistazo la batería, la red y el volumen, y abre un panel de estado y controles. Su campo de búsqueda abre apps y cambia de dispositivo. [Raycast](https://www.raycast.com/) es un lanzador que se puede ampliar con extensiones. El [Centro de Control](https://support.apple.com/guide/mac-help/mchl50f94f8f/mac) viene con macOS y da acceso rápido a ajustes como AirDrop, Wi-Fi y los modos de concentración.

### ¿Cómo desinstalo FuseBar?

Desactiva «Abrir al iniciar sesión» en los ajustes de FuseBar, sal con el botón de encendido del panel y mueve FuseBar de Aplicaciones a la Papelera. Para eliminar también sus ajustes guardados, elige Ir → Ir a la carpeta en el Finder, abre `~/Library/Preferences` y tira a la Papelera `com.clothpath.fusebar.plist`. Si usaste una versión anterior a la 1.7.0, tira también la carpeta de FuseBar (`com.clothpath.fusebar`) que está en `~/Library/Containers`. Los archivos y las carpetas de proyecto que hayas añadido no se tocan. Si ocultaste iconos del sistema o activaste la ocultación automática del Dock, vuelve a cambiarlo en Ajustes del Sistema.

## Instala FuseBar en tu Mac

Descarga, mueve y abre. Compilación universal, firmada y notarizada. El código fuente y el historial de versiones son públicos en GitHub.

1. Descarga — Descarga el ZIP más reciente de GitHub Releases, descomprímelo y mueve FuseBar a Aplicaciones. Sal de la versión anterior antes de sustituirla.
2. Haz clic en el anillo — Abre FuseBar y haz clic en su anillo en la barra de menús. No tiene icono en el Dock, y la guía del primer arranque explica qué hace cada parte.
3. Recupera espacio en la barra — En Ajustes del Sistema → Barra de menús, oculta tú los iconos del sistema duplicados y activa la ocultación automática del Dock si quieres recuperar toda la altura.

[Descargar la última versión](https://github.com/huanglizhuo/FuseBar/releases/download/v1.7.0/FuseBar-1.7.0-macOS.zip) [Notas de versión & sumas de comprobación ↗](https://github.com/huanglizhuo/FuseBar/releases)
