# NexaOsmium for HarmonyOS NEXT

[English](README.md) | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | **Español** | [Русский](README.ru.md) | [Português](README.pt.md)

**NexaOsmium** es un proyecto comunitario de terceros para Osmium, dedicado a crear el mejor cliente de Osmium para HarmonyOS NEXT. Construido con **ArkTS** y **ArkUI**, se conecta a cuentas y servicios de señalización oficiales de Osmium. La aplicación en sí está operada y mantenida por **NexaCloud**, el núcleo lo mantiene **Osmium Team** y el proyecto participa en la **SinoFlare NorthStar Initiative**.

- Nombre de la aplicación: **NexaOsmium**
- Versión del cliente: **1.1.0**
- Versión del núcleo: **1.3.1.0**
- Versión del protocolo: **1.3.1.0**
- GitHub oficial: [github.com/NexaCloud-CN/NexaOsmium](https://github.com/NexaCloud-CN/NexaOsmium)
- Sitio web oficial: ninguno
- Operación y mantenimiento: **NexaCloud** (aplicación) · **Osmium Team** (núcleo)
- Comentarios y ayuda: **support@nexacloud.cn** o [GitHub Issues](https://github.com/NexaCloud-CN/NexaOsmium/issues)
- Licencia: **Licencia no comercial de NexaOsmium 1.0** (consulte [LICENSE](LICENSE))
- Proyecto participante en **SinoFlare NorthStar Initiative**

## Funciones

- **Guía de primer inicio**: selección de idioma (botones de opción circulares al estilo HarmonyOS, con búsqueda, 10 idiomas) → selección de formato de dispositivo (teléfono, tri-fold, PC, PC plegable, tableta). La elección se guarda y puede modificarse en Ajustes; al iniciar no se muestran animación de arranque ni página de bienvenida.
- **Adaptación al formato del dispositivo**: PC y PC plegable usan un diseño al estilo Windows (barra lateral + barra de título); tri-fold, tableta y teléfono se reorganizan de forma adaptativa según el ancho de ventana y el estado de plegado.
- **Diseño visual**: estilo editorial monocromo Ink & Paper — temas dobles carbón cálido `#111110` / papel cálido `#F1EFE9`; sin colores de acento saturados; las acciones principales son botones planos de inversión de tinta (fondo marfil con texto oscuro en tema oscuro, fondo casi negro con texto papel en tema claro), con bordes de línea fina y radios reducidos (botones 10, etiquetas 6, tarjetas 12), conservando solo colores semánticos atenuados para puntos de estado y errores; logotipo geométrico «N» y juego completo de iconos; todos los iconos usan `SymbolGlyph` (`sys.symbol.*`, mapeados en `Icons.ets`).
- **Flujos de cuenta reales**: inicio de sesión, registro, códigos de verificación por correo, recuperación de contraseña, autenticación en dos pasos (2FA), inicio con clave de acceso, gestión de claves de acceso y desafíos CAPTCHA, todos respaldados por las API oficiales de Osmium.
- **Vinculación e inicio de sesión de terceros**: inicio de sesión con Google / QQ / WeChat y vinculación o desvinculación de cuentas de terceros en «Yo»; la autorización se completa en el navegador del sistema y la aplicación consulta el resultado automáticamente. El estado de vinculación y los proveedores disponibles los devuelve el servidor en tiempo real.
- **Transmisión real**: señalización WSS, transporte UDP, medios cifrados AES-256-GCM y decodificación de vídeo nativa; descubrimiento de dispositivos, emparejamiento, historial de conexión e inicio rápido usan datos oficiales reales. La sesión ofrece un centro de control (preajustes de calidad, reenvío de audio, desconexión) y una barra inferior (control táctil, teclado, solicitar refresco de fotogramas clave, controles, desconexión).
- **Bloqueo de la aplicación**: desactivado por defecto; puede activarse en Ajustes. El PIN de 4 dígitos se guarda solo en el dispositivo y nunca se sube. Las claves se derivan con PBKDF2-SHA256 (100 000 iteraciones) y sal aleatoria, con límite de intentos fallidos, bloqueo por enfriamiento y actualización automática de hashes antiguos.
- **Detección de presión del lápiz**: «Ajustes → Controles y entrada → Presión del lápiz» ofrece un lienzo de prueba basado en eventos táctiles nativos de HarmonyOS que muestra en tiempo real la fuente de entrada (lápiz / dedo / ratón / otro), la presión normalizada y su pico, la presión sin procesar, la inclinación y las coordenadas, con grosor de trazo variable según la presión. La presión real depende del dispositivo y de un lápiz compatible; el protocolo de transmisión de Osmium aún no define un campo de presión.
- **Escaneo QR**: vista previa de cámara y reconocimiento desde la galería con HarmonyOS Scan Kit, además de entrada manual del código de dispositivo.
- **Multiidioma**: 简体中文, 繁體中文, English, 日本語, 한국어, Français, Deutsch, Español, Русский, Português — el cambio surte efecto de inmediato.

## Información de versión

| Componente | Versión |
| --- | --- |
| NexaOsmium | 1.1.0 |
| Núcleo de Osmium | 1.3.1.0 |
| Versión del protocolo | 1.3.1.0 |
| Licencia | Licencia no comercial de NexaOsmium 1.0 |

## Registro de cambios

### 1.1.0

1. Renovación de marca a NexaOsmium con nuevo logotipo, nombre de aplicación, pantalla de inicio y página de inicio de sesión.
2. Reconstrucción de la interfaz de todas las páginas y unificación del lenguaje de diseño claro / oscuro.
3. Se añadió la guía de primer inicio: selección de idioma global → selección de formato de dispositivo.
4. Interfaz adaptada al formato del dispositivo; el formato PC usa barra lateral y barra de título al estilo Windows.
5. Se optimizó la interfaz de bloqueo de la aplicación y se reforzó la seguridad (PBKDF2-SHA256, límite de intentos fallidos y bloqueo por enfriamiento).
6. Se portaron los flujos de registro, recuperación de contraseña, 2FA y claves de acceso de la versión Android de GitHub (API reales).
7. Se añadió la vinculación de cuentas de terceros y el inicio de sesión de terceros (Google / QQ / WeChat, flujos OAuth reales).
8. Componentes al estilo HarmonyOS Design: controles del sistema, divisores de línea fina, barra inferior plana de ancho completo, temas claro / oscuro y páginas secundarias unificados.
9. Se actualizó la información del proyecto y los textos multilingües.
10. Se corrigió la superposición de la navegación inferior: altura segura reservada para el área de gestos del sistema y margen inferior en las cuatro pestañas, de modo que la barra siempre es visible y no tapa el contenido.
11. Estética monocroma blanco puro / negro puro: lienzo oscuro `#000000`, claro `#FFFFFF`, tarjetas grises neutras y divisores de línea fina, con un único acento cobalto solo para botones, interruptores y enlaces; se eliminaron todos los degradados decorativos, brillos, formas difuminadas y sombras de color; la navegación inferior pasó a ser una barra plana de ancho completo.
12. La página de registro muestra un aviso claro cuando el registro está cerrado en el servidor y ofrece el inicio con Google (el servidor solo habilita Google OAuth; la API de registro por correo responde cerrado).
13. Las pestañas se cambian deslizando horizontalmente; la navegación inferior permanece fija y sincroniza el estado seleccionado en tiempo real; el contenido evita automáticamente el área de gestos del sistema.
14. Se añadió la página de detección «Presión del lápiz» (Ajustes → Controles y entrada): identifica la fuente del lápiz mediante eventos táctiles ArkUI, muestra en tiempo real el porcentaje de presión, el pico, la presión sin procesar (0–65535), la inclinación X/Y y las coordenadas, y ajusta el grosor del trazo según la presión; la entrada con dedo dibuja con normalidad e indica que no se detecta lápiz. Como el protocolo de transmisión de Osmium no tiene campo de presión, por ahora la detección y visualización son solo locales.
15. Rediseño visual e interactivo: se eliminaron la animación de arranque y la página de bienvenida; se introdujo el sistema de diseño carbón cálido / papel cálido con naranja brasa y se rediseñaron el logotipo geométrico «N» y el juego de iconos; se reconstruyeron la hoja de acciones del dispositivo («Conectar con el dispositivo» como acción principal + acciones secundarias agrupadas), la barra lateral y la barra superior; se rehicieron el HUD de sesión, el centro de control, la barra de herramientas, la barra de entrada de teclado y las pantallas de conexión / error / desconexión; se sustituyó la entrada «Captura de pantalla» no implementada por «Actualizar» (volver a pedir fotogramas clave al host); se eliminaron los interruptores de micrófono / portapapeles sin implementación de protocolo; se unificaron los acentos de los interruptores en naranja brasa; se eliminaron los azules fríos codificados en las páginas.
16. Tercer rediseño visual «Ink & Paper»: se eliminaron por completo el naranja brasa y los acentos saturados y degradados; la interfaz pasó a un diseño editorial monocromo; las acciones principales se unificaron en botones planos de inversión de tinta (texto alineado a la izquierda + flecha final; fondo marfil en tema oscuro, casi negro en tema claro); tarjetas y hojas ajustadas a radios de 10–12 con bordes de línea fina; interruptores, deslizadores, controles segmentados, botones de opción, indicadores de pasos y estados activos de la navegación pasaron a tinta neutra; los avisos de error / éxito se convirtieron en barras neutras con borde e iconos semánticos atenuados; Ajustes, Yo, Acerca de, Inicio de sesión, Registro, Recuperar contraseña, 2FA, Claves de acceso, Bloqueo, Escaneo QR, Host, Presión del lápiz y Centro de mensajes se convirtieron a monocromo; los enlaces de GitHub en «Acerca de» y en la ayuda se actualizaron a `github.com/NexaCloud-CN/NexaOsmium`.
17. Actualización de licencia y documentación: cambio de MIT a la **Licencia no comercial de NexaOsmium 1.0** (se permiten uso, modificación y redistribución no comerciales conservando los avisos; se prohíbe publicar o distribuir a través de tiendas de aplicaciones, mercados, gestores de paquetes, sitios de intercambio de software o canales similares sin autorización escrita separada de NexaCloud; la restricción adicional prevalece sobre cualquier otra cláusula en caso de conflicto). Se añadió un README multilingüe con inglés por defecto y 10 idiomas, y se actualizaron la página Acerca de y los textos de licencia multilingües de la aplicación.
18. Actualización de la información del proyecto: el repositorio oficial pasa a ser github.com/NexaCloud-CN/NexaOsmium; se aclara que NexaOsmium es un proyecto comunitario de terceros para Osmium cuyo objetivo es ser el mejor cliente de Osmium para HarmonyOS NEXT, que la aplicación está operada y mantenida por NexaCloud, el núcleo lo mantiene Osmium Team y el proyecto participa en la SinoFlare NorthStar Initiative; se eliminó la entrada del sitio web oficial y se añadió un diálogo de «Comentarios y ayuda» (correo a support@nexacloud.cn o GitHub Issues); se añadió el enlace de apoyo en Afdian solo en el README (no se muestra en la aplicación); se amplió la restricción adicional de la licencia a APK, HAP, IPA, APPX/MSIX y cualquier otro paquete de instalación, así como a sitios de intercambio de software, y se precisa que queda prohibido publicar en tiendas de aplicaciones sin autorización de NexaCloud.

## Entorno de compilación

- HarmonyOS NEXT SDK 6.0.2 (API 22) o superior
- Herramientas de compilación de línea de comandos de HarmonyOS (hvigor)
- Node.js 18+

## Compilación

```bash
hvigorw assembleHap --mode module -p product=default -p module=entry@default --no-daemon
```

El paquete sin firmar se genera en:

```text
entry/build/default/outputs/default/entry-default-unsigned.hap
```

Firme el paquete con su propio certificado de firma de HarmonyOS y su perfil antes de instalarlo en un dispositivo.

## Estructura del proyecto

```text
AppScope/                     Configuración y recursos de iconos de la aplicación
entry/src/main/ets/
  common/                     Tema, mapeo de iconos, i18n, diseño adaptable
  components/                 Componentes de interfaz compartidos y guía de primer inicio
  models/                     Modelos de datos de cuenta, dispositivo, sesión y API
  pages/                      Páginas (inicio, sesión, ajustes, acerca de, idioma, bloqueo, ...)
  services/                   API de Osmium, identidad del dispositivo, control de sesión y servicios de host
  services/proto/             Implementación del protocolo (wire, crypto, UDP, señalización)
  views/                      Vistas de las pestañas principales
entry/src/main/resources/     Iconos y recursos estáticos
docs/                         Documentación del protocolo y del host
```

## Seguridad y privacidad

- El repositorio no contiene credenciales de cuenta, tokens de acceso, claves de dispositivo, nombres de host ni códigos de dispositivo.
- El estado de inicio de sesión y las claves de emparejamiento se generan en tiempo de ejecución y se guardan solo en la zona aislada de la aplicación (HarmonyOS Preferences).
- El PIN de bloqueo se guarda solo como hash derivado con sal en el dispositivo y nunca se sube.
- El cliente solo se conecta a puntos de conexión oficiales de Osmium y no incluye telemetría ni análisis de terceros.

## Desarrollo y operación

- **NexaCloud** — operación y mantenimiento de la aplicación — [github.com/NexaCloud-CN/NexaOsmium](https://github.com/NexaCloud-CN/NexaOsmium)
- **Osmium Team** — mantenimiento del núcleo
- Proyecto participante en **SinoFlare NorthStar Initiative**

## Comentarios y ayuda

- Correo: [support@nexacloud.cn](mailto:support@nexacloud.cn)
- GitHub Issues: [github.com/NexaCloud-CN/NexaOsmium/issues](https://github.com/NexaCloud-CN/NexaOsmium/issues)
- Apoyar el proyecto: [Afdian — ifdian.net/a/singapore](https://ifdian.net/a/singapore) (solo en el README, no se muestra en la aplicación)

## Licencia

Distribuido bajo la **NexaOsmium Noncommercial License 1.0**. El texto completo en inglés está en [LICENSE](LICENSE).

- Se permiten el uso, la modificación y la redistribución no comerciales siempre que se conserven los avisos de copyright y licencia.
- **Restricción adicional — distribución en tiendas de aplicaciones, mercados, gestores de paquetes y sitios de intercambio de software**: no obstante cualquier otra disposición de esta licencia, no puede publicar, distribuir ni poner a disposición el software ni ninguna obra derivada en ninguna forma —incluidos, entre otros, APK, HAP, IPA, APPX/MSIX o cualquier otro paquete de instalación— a través de tiendas de aplicaciones, mercados de aplicaciones, gestores de paquetes, sitios de intercambio de software, portales de descarga, repositorios o canales de distribución similares. Esta prohibición incluye, entre otros:
  - Huawei AppGallery
  - Google Play Store
  - Apple App Store
  - F-Droid
  - Amazon Appstore
  - Cualquier sitio de alojamiento de paquetes APK, HAP, IPA u otros de terceros, sitio de intercambio de software, portal de descarga, repositorio o mercado (incluidos los sitios de intercambio de software gratuitos y de pago)
- Esta prohibición se aplica tanto si la distribución es gratuita como comercial. Cualquier distribución a través de dichos canales requiere autorización escrita separada de NexaCloud (el titular de los derechos). A los efectos de esta restricción adicional, el titular de los derechos es NexaCloud. Sin la autorización de NexaCloud, queda prohibido publicar este proyecto en cualquier tienda de aplicaciones.
- Prevalencia: en caso de conflicto entre esta restricción adicional y cualquier otra disposición de esta licencia, prevalece esta restricción adicional.

## Descargo de responsabilidad

NexaOsmium es un cliente comunitario para el ecosistema Osmium. Úselo solo para acceder a dispositivos y cuentas que posea o para los que tenga autorización expresa.
