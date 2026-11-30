<p align="center">
  <img src="docs/minidesk-banner.svg" alt="MiniDesk — Panel tactil USB para escritorio" width="100%" />
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Windows-10%20%7C%2011%20x64-0078D6?style=for-the-badge&logo=windows&logoColor=white" alt="Windows 10/11 x64" />
  <img src="https://img.shields.io/badge/Android-7.0%2B-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android 7.0+" />
  <img src="https://img.shields.io/badge/Conexion-Solo%20USB%20(ADB)-22D3EE?style=for-the-badge&logo=usb&logoColor=white" alt="Solo USB" />
  <img src="https://img.shields.io/badge/.NET-10.0-512BD4?style=for-the-badge&logo=dotnet&logoColor=white" alt=".NET 10" />
  <img src="https://img.shields.io/badge/Licencia-MIT-10B981?style=for-the-badge" alt="Licencia MIT" />
</p>

<p align="center">
  <strong>MiniDesk</strong> convierte cualquier telefono o tablet Android en un <strong>panel tactil de escritorio de baja latencia</strong> conectado exclusivamente por USB a tu PC con Windows.<br/>
  Disenado para ser rapido, fluido incluso en dispositivos modestos, visualmente moderno y completamente privado.
</p>

---

## Caracteristicas principales

| Modulo | Que ofrece |
| --- | --- |
| **Interfaz Glass & Aurora** | Tarjetas traslucidas con fondo dinamico difuminado segun la caratula de la cancion activa, carrusel infinito fluido y barra de pestanas auto-ocultable. |
| **Control multimedia y Spotify** | Caratula, barra de progreso interactiva, cambio rapido de salidas de audio de Windows, favoritos de Spotify, cola de reproduccion sin distracciones y boton ciclico de modo (*Normal / Aleatorio / Repetir*). |
| **Centro de notificaciones unificado** | Muestra en tiempo real tanto las notificaciones del telefono Android como las notificaciones nativas de Windows (`wpndatabase.db`), con luz perimetral coloreada por aplicacion y vibracion haptica calibrada. |
| **Stream Deck de atajos** | Cuadricula personalizable para abrir aplicaciones, ejecutar comandos, silenciar el audio, apagar el monitor o bloquear la PC con un toque. |
| **Telemetria en vivo del PC** | Graficas y medidores en tiempo real de CPU, GPU, RAM, red y lista de procesos activos. |
| **Privacidad estricta por USB** | Sin servidor Wi-Fi/LAN expuesto, sin telemetria, sin comprobaciones externas de actualizaciones y sin servicios en la nube. Toda la comunicacion viaja por un tunel local `adb reverse`. |
| **Panel de configuracion esencial** | Interfaz web local en `http://127.0.0.1:8765/` limpia y directa, con opcion de mostrar ajustes avanzados cuando los necesites. |

---

## Arquitectura

```mermaid
flowchart LR
    subgraph PC["PC Windows 10 / 11 (localhost)"]
        A["MiniDeskAgent.exe (.NET 10)<br/>Bandeja del sistema + API local :8765"]
        W["Windows Media / Core Audio /<br/>Contadores PC / wpndatabase.db"]
        W --> A
    end

    subgraph USB["Tunel USB exclusivo"]
        T["adb reverse tcp:8765 -> tcp:8765"]
    end

    subgraph Android["Telefono / Tablet Android 7.0+"]
        K["MiniDesk.apk (Kotlin + WebView)<br/>com.minidesk.panel"]
        N["NotificationListenerService +<br/>Motor haptico ERM"]
        N <--> K
    end

    A <--> T
    T <--> K
```

---

## Compatibilidad

MiniDesk esta pensado para reutilizar casi cualquier telefono o tablet Android sin importar la marca (Samsung, Xiaomi, Motorola, Pixel, OnePlus, etc.):

- **PC:** Windows 10 (19041+) o Windows 11 de 64 bits (`win-x64`).
- **Android:** Android **7.0 (API 24)** o superior con **Depuracion USB** activada y Android System WebView actualizado.
- **Cable:** Cable USB con transferencia de datos.

> **Nota de rendimiento:** El renderizado de capas Glass, las animaciones de pestanas y el efecto de caratula difuminada fueron optimizados especificamente para correr con fluidez y bajo consumo de CPU incluso en dispositivos de gama media o antiguos (probado en hardware como Samsung Galaxy A6 con Android 9).

---

## Instalacion rapida

### Opcion A: Usar binarios compilados (Releases)

1. Descarga **`MiniDeskAgent-win-x64.zip`** y **`MiniDesk.apk`** desde la seccion de [Releases](https://github.com/Eduardomqz21/MiniDesk/releases).
2. Descomprime `MiniDeskAgent.exe` en una carpeta de tu PC y ejecutalo (aparecera el icono de MiniDesk en la bandeja del sistema).
3. Instala `MiniDesk.apk` en tu Android y activa la **Depuracion USB** en *Opciones de desarrollador*.
4. Conecta el telefono por USB, acepta el dialogo *"Permitir depuracion USB"* y abre **MiniDesk** en el telefono.
5. Abre `http://127.0.0.1:8765/` en tu navegador para personalizar atajos, pestanas y salidas de audio.

### Opcion B: Compilar desde el codigo fuente

#### Requisitos de compilacion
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

Si solo quieres compilar sin copiar automaticamente a `%LOCALAPPDATA%\MiniDesk\app`, ejecuta:

```powershell
powershell -ExecutionPolicy Bypass -File .\build-minidesk.ps1 -SkipInstall
```

Para instalar el APK por USB y habilitar la lectura de notificaciones del telefono:

```powershell
adb install -r .\dist\MiniDesk.apk
adb shell cmd notification allow_listener com.minidesk.panel/net.oxog.phonebox.deskpanel.PhoneNotificationListener
```

---

## Integracion opcional con Spotify

El control multimedia basico (play/pausa, siguiente, anterior, caratula y barra de progreso) funciona de inmediato con cualquier reproductor de Windows sin cuentas ni claves.

Si ademas deseas **Favoritos**, **Fila de reproduccion** y **Modo Aleatorio/Repetir** sincronizados directamente con Spotify:

1. Entra a [Spotify for Developers Dashboard](https://developer.spotify.com/dashboard) y crea una nueva aplicacion.
2. En **Redirect URIs**, agrega exactamente:
   ```text
   http://127.0.0.1:8765/api/spotify/callback
   ```
3. Copia tu **Client ID** y pegalo en `http://127.0.0.1:8765/` dentro de **Ajustes -> Controles -> Spotify**.
4. Haz clic en **Conectar Spotify** y autoriza el acceso local.

> Las credenciales y tokens de Spotify se almacenan unicamente de forma local en `%APPDATA%\MiniDesk\` y nunca salen de tu equipo excepto hacia la API oficial de Spotify.

---

## Estructura del proyecto

```text
MiniDesk/
├── agent/
│   ├── PhoneBox.Agent/               # Agente Windows en C# / .NET 10
│   │   ├── Program.cs                # Servidor HTTP/SSE local (solo localhost:8765)
│   │   ├── UsbLink.cs & AdbReverse.cs# Gestion de tunel USB via ADB
│   │   ├── WindowsNotificationMonitor.cs # Lector de notificaciones de Windows (SQLite RO)
│   │   ├── AudioControl.cs           # Control de volumen y salidas Core Audio
│   │   ├── MediaMonitor.cs           # Sesiones multimedia WinRT + Spotify
│   │   ├── settings.html             # Panel de configuracion web (Modo esencial)
│   │   ├── config.default.json       # Plantilla limpia de configuracion inicial
│   │   └── minidesk.ico              # Icono vectorial multi-resolucion
│   └── PhoneBox.Agent.Tests/         # Pruebas del agente
├── android/
│   └── app/src/main/
│       ├── java/.../MainActivity.kt  # WebView, puente USB, haptica y notificaciones
│       ├── res/                      # Iconos adaptativos originales de MiniDesk
│       └── assets/www/               # UI tactil Glass (HTML, CSS, JS, widgets)
├── docs/                             # Recursos graficos SVG del proyecto
├── tools/
│   └── make-icon.ps1                 # Generador del icono .ico de MiniDesk
├── build-minidesk.ps1                # Script de compilacion unificado (PC + APK)
└── LICENSE                           # Licencia MIT
```

---

## Privacidad y seguridad

- **Solo localhost / USB:** El agente enlaza exclusivamente en `127.0.0.1:8765` y no abre puertos en tu red local Wi-Fi/Ethernet.
- **Cero llamadas en segundo plano innecesarias:** No consulta APIs de clima, ni servidores de telemetria, ni comprobaciones automaticas de versiones.
- **Notificaciones de Windows en modo solo lectura:** `WindowsNotificationMonitor` lee `wpndatabase.db` en modo `ReadOnly` sin modificar el estado del sistema.
- **Configuracion local aislada:** Tu configuracion personal y tokens viven en `%APPDATA%\MiniDesk\` fuera del repositorio.

---

## Creditos y licencia

MiniDesk es un proyecto derivado e independiente construido sobre la arquitectura base open-source de [PhoneBox](https://github.com/ersinkoc/phonebox) (v0.10.1, por Ersin KOC), adaptado con identidad propia, enfoque estricto USB-only, interfaz Glass optimizada, monitor nativo de notificaciones de Windows y mejoras de fluidez tactil.

Distribuido bajo la licencia **MIT**. Consulta [LICENSE](LICENSE) para mas detalles.
