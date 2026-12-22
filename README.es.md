<p align="center">
  <img src="./docs/minidesk-banner.svg" alt="MiniDesk — Panel táctil USB para escritorio" width="100%" />
</p>

<p align="center">
  <a href="./README.md">English</a> &nbsp;·&nbsp; <strong>Español</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Plataforma-Windows_10%2F11_x64-D5E6F3?style=flat-square&labelColor=23272D" alt="Windows 10/11 x64" />
  <img src="https://img.shields.io/badge/Cliente-Android_7.0%2B-D4E6DC?style=flat-square&labelColor=23272D&logo=android&logoColor=FAF8F5" alt="Android 7.0+" />
  <img src="https://img.shields.io/badge/Stack-.NET_10.0_%2B_Kotlin-DCDCF4?style=flat-square&labelColor=23272D&logo=dotnet&logoColor=FAF8F5" alt=".NET 10 + Kotlin" />
  <img src="https://img.shields.io/badge/Conexi%C3%B3n-Solo_USB_(ADB)-F5DDD1?style=flat-square&labelColor=23272D" alt="Solo USB (ADB)" />
  <img src="https://img.shields.io/badge/Licencia-MIT-F4E9CA?style=flat-square&labelColor=23272D" alt="Licencia MIT" />
</p>

<p align="center">
  <strong>MiniDesk</strong> convierte cualquier teléfono o tablet Android en un <strong>panel táctil de escritorio de baja latencia</strong> conectado exclusivamente por cable USB a tu PC Windows — rápido incluso en dispositivos modestos, visualmente moderno y 100% privado.
</p>

<p align="center">
  <img src="./docs/section-divider.svg" alt="" width="100%" />
</p>

## Características principales

| Módulo | Qué ofrece |
| :--- | :--- |
| **Interfaz Glass & Aurora** | Tarjetas traslúcidas con fondo dinámico difuminado según la carátula activa, carrusel infinito fluido y barra de pestañas auto-ocultable. |
| **Control multimedia y Spotify** | Carátula, barra de progreso interactiva, cambio rápido de salidas de audio de Windows, favoritos de Spotify, cola de reproducción y modo cíclico (*Normal / Aleatorio / Repetir*). |
| **Centro de notificaciones unificado** | Muestra en tiempo real tanto las notificaciones del teléfono Android como las de Windows (`wpndatabase.db`), con luz perimetral por aplicación y vibración háptica calibrada. |
| **Stream Deck de atajos** | Cuadrícula personalizable para abrir aplicaciones, ejecutar comandos, silenciar audio, apagar el monitor o bloquear la PC con un toque. |
| **Telemetría en vivo del PC** | Gráficas y medidores en tiempo real de CPU, GPU, RAM, red y procesos activos. |
| **Privacidad estricta por USB** | Sin servidor Wi-Fi/LAN expuesto, sin telemetría, sin comprobaciones externas ni servicios en la nube. Toda la comunicación viaja por un túnel local `adb reverse`. |
| **Panel de configuración esencial** | Interfaz web local en `http://127.0.0.1:8765/` limpia y directa, con ajustes avanzados opcionales. |

<p align="center">
  <img src="./docs/section-divider.svg" alt="" width="100%" />
</p>

## Arquitectura

```mermaid
flowchart LR
    subgraph PC["PC Windows 10 / 11 (localhost)"]
        A["MiniDeskAgent.exe (.NET 10)<br/>Bandeja del sistema + API local :8765"]
        W["Windows Media / Core Audio /<br/>Contadores PC / wpndatabase.db"]
        W --> A
    end

    subgraph USB["Túnel USB exclusivo"]
        T["adb reverse tcp:8765 -> tcp:8765"]
    end

    subgraph Android["Teléfono / Tablet Android 7.0+"]
        K["MiniDesk.apk (Kotlin + WebView)<br/>com.minidesk.panel"]
        N["NotificationListenerService +<br/>Motor háptico ERM"]
        N <--> K
    end

    A <--> T
    T <--> K
```

<p align="center">
  <img src="./docs/section-divider.svg" alt="" width="100%" />
</p>

## Compatibilidad

MiniDesk está pensado para reutilizar casi cualquier teléfono o tablet Android sin importar la marca (Samsung, Xiaomi, Motorola, Pixel, OnePlus, etc.):

- **PC:** Windows 10 (`19041+`) o Windows 11 de 64 bits (`win-x64`).
- **Android:** Android **7.0 (API 24)** o superior con **Depuración USB** activada y Android System WebView actualizado.
- **Cable:** Cable USB con transferencia de datos.

> **Nota de rendimiento:** El renderizado de capas Glass, las transiciones de pestañas y el efecto de carátula difuminada fueron optimizados para correr con fluidez y bajo consumo de CPU incluso en dispositivos de gama media o antiguos (probado en equipos como Samsung Galaxy A6 con Android 9).

<p align="center">
  <img src="./docs/section-divider.svg" alt="" width="100%" />
</p>

## Instalación rápida

### Opción A: Binarios compilados (Releases)

1. Descarga **`MiniDeskAgent-win-x64.zip`** y **`MiniDesk.apk`** desde [Releases](https://github.com/Eduardomqz21/MiniDesk/releases).
2. Descomprime `MiniDeskAgent.exe` en una carpeta de tu PC y ejecútalo (aparecerá el icono en la bandeja del sistema).
3. Instala `MiniDesk.apk` en tu Android y activa la **Depuración USB** en *Opciones de desarrollador*.
4. Conecta el teléfono por USB, acepta *"Permitir depuración USB"* y abre **MiniDesk**.
5. Entra a `http://127.0.0.1:8765/` en tu navegador para personalizar atajos, pestañas y salidas de audio.

### Opción B: Compilar desde el código fuente

#### Requisitos de compilación
- [.NET 10 SDK](https://dotnet.microsoft.com/download)
- [JDK 17](https://adoptium.net/) (`JAVA_HOME`)
- Android SDK Platform **35** y Build Tools **35.0.0** (`ANDROID_HOME`)
- [Android Platform Tools (`adb`)](https://developer.android.com/tools/releases/platform-tools)

#### Compilar PC + Android con un solo script

```powershell
git clone https://github.com/Eduardomqz21/MiniDesk.git
cd MiniDesk
powershell -ExecutionPolicy Bypass -File .\build-minidesk.ps1
```

Esto genera:
- `dist/win-x64/MiniDeskAgent.exe` (ejecutable autocontenido para Windows x64)
- `dist/MiniDesk.apk` (paquete instalable `com.minidesk.panel`)

Si solo quieres compilar sin copiar automáticamente a `%LOCALAPPDATA%\MiniDesk\app`:

```powershell
powershell -ExecutionPolicy Bypass -File .\build-minidesk.ps1 -SkipInstall
```

Para instalar el APK por USB y habilitar la lectura de notificaciones del teléfono:

```powershell
adb install -r .\dist\MiniDesk.apk
adb shell cmd notification allow_listener com.minidesk.panel/net.oxog.phonebox.deskpanel.PhoneNotificationListener
```

<p align="center">
  <img src="./docs/section-divider.svg" alt="" width="100%" />
</p>

## Integración opcional con Spotify

El control multimedia básico (play/pausa, siguiente, anterior, carátula y barra de progreso) funciona de inmediato con cualquier reproductor de Windows sin cuentas ni claves.

Si además deseas **Favoritos**, **Cola de reproducción** y **Modo Aleatorio/Repetir** sincronizados con Spotify:

1. Entra a [Spotify for Developers Dashboard](https://developer.spotify.com/dashboard) y crea una aplicación.
2. En **Redirect URIs**, agrega exactamente:
   ```text
   http://127.0.0.1:8765/api/spotify/callback
   ```
3. Copia tu **Client ID** y pégalo en `http://127.0.0.1:8765/` dentro de **Ajustes → Controles → Spotify**.
4. Haz clic en **Conectar Spotify** y autoriza el acceso local.

> Las credenciales y tokens de Spotify se almacenan únicamente de forma local en `%APPDATA%\MiniDesk\` y nunca salen de tu equipo excepto hacia la API oficial de Spotify.

<p align="center">
  <img src="./docs/section-divider.svg" alt="" width="100%" />
</p>

## Estructura del proyecto

```text
MiniDesk/
├── agent/
│   ├── PhoneBox.Agent/                 # Agente Windows en C# / .NET 10
│   │   ├── Program.cs                  # Servidor HTTP/SSE local (solo localhost:8765)
│   │   ├── UsbLink.cs & AdbReverse.cs  # Gestión de túnel USB vía ADB
│   │   ├── WindowsNotificationMonitor.cs # Lector de notificaciones de Windows (SQLite RO)
│   │   ├── AudioControl.cs             # Control de volumen y salidas Core Audio
│   │   ├── MediaMonitor.cs             # Sesiones multimedia WinRT + Spotify
│   │   ├── settings.html               # Panel de configuración web local
│   │   ├── config.default.json         # Plantilla limpia de configuración inicial
│   │   └── minidesk.ico                # Icono vectorial multi-resolución
│   └── PhoneBox.Agent.Tests/           # Pruebas del agente
├── android/
│   └── app/src/main/
│       ├── java/.../MainActivity.kt    # WebView, puente USB, háptica y notificaciones
│       ├── res/                        # Iconos adaptativos originales de MiniDesk
│       └── assets/www/                 # UI táctil Glass (HTML, CSS, JS, widgets)
├── docs/                               # Recursos gráficos SVG del proyecto
├── tools/
│   └── make-icon.ps1                   # Generador del icono .ico de MiniDesk
├── build-minidesk.ps1                  # Script de compilación unificado (PC + APK)
└── LICENSE                             # Licencia MIT
```

<p align="center">
  <img src="./docs/section-divider.svg" alt="" width="100%" />
</p>

## Privacidad y seguridad

- **Solo localhost / USB:** El agente enlaza exclusivamente en `127.0.0.1:8765` y no abre puertos en tu red local Wi-Fi/Ethernet.
- **Cero llamadas en segundo plano innecesarias:** No consulta APIs de clima, ni servidores de telemetría, ni comprobaciones automáticas de versiones.
- **Notificaciones de Windows en modo solo lectura:** `WindowsNotificationMonitor` lee `wpndatabase.db` en modo `ReadOnly` sin modificar el estado del sistema.
- **Configuración local aislada:** Tu configuración personal y tokens viven en `%APPDATA%\MiniDesk\` fuera del repositorio.

## Créditos y licencia

MiniDesk es un proyecto derivado e independiente construido sobre la arquitectura base open-source de [PhoneBox](https://github.com/ersinkoc/phonebox) (`v0.10.1`, por Ersin KOC), adaptado con identidad propia, enfoque estricto USB-only, interfaz Glass optimizada, monitor nativo de notificaciones de Windows y mejoras de fluidez táctil.

Distribuido bajo la **Licencia MIT** — consulta [LICENSE](./LICENSE) para más detalles.

---

<p align="center">
  <sub>Mantenido por <strong>Eduardo Parra Márquez</strong> (<a href="https://github.com/Eduardomqz21">@Eduardomqz21</a>) · <a href="https://www.lalolab.dev">www.lalolab.dev</a> · <a href="https://www.linkedin.com/in/eduardo-isaias-parra-m%C3%A1rquez-532667456">LinkedIn</a> · <a href="mailto:edy21_@outlook.com">edy21_@outlook.com</a></sub>
</p>
