# GestorShop Móvil — Configuración del entorno de desarrollo

Aplicación móvil multiplataforma (Flutter) del proyecto integrador
**GestorShop**, que consume la API REST en Laravel desarrollada en la
unidad anterior (inventario con `Producto`, `MovimientoInventario`,
autenticación JWT con roles administrador/bodeguero).

Este documento registra las versiones, los pasos y los comandos de
verificación necesarios para que un tercero reproduzca el entorno desde
cero.

---

## 1. Framework elegido y justificación

**Flutter (Dart)** para la capa móvil, con destino de ejecución en
**emulador Android**.

Criterios técnicos de la decisión:

| Criterio | Justificación |
|---|---|
| Base de código única | Un mismo código compila a Android e iOS, lo que reduce el esfuerzo de mantenimiento frente a desarrollar dos apps nativas. |
| Independencia del backend | La API ya está construida en Laravel y expone JSON sobre HTTP; Flutter la consume con el paquete `http` sin acoplarse a ninguna tecnología del servidor. |
| Rendimiento de la interfaz | Flutter compila a código nativo ARM y renderiza con su propio motor, sin puente JavaScript intermedio en tiempo de ejecución. |
| Herramientas de diagnóstico | `flutter doctor` verifica toda la cadena de herramientas en un solo comando, lo que hace el entorno auditable y reproducible. |
| Recarga en caliente | *Hot reload* conserva el estado de la aplicación, lo que acelera la iteración sobre las pantallas que consumen la API. |

---

## 2. Versiones instaladas

> **Completar esta tabla con la salida real de tu equipo.** Los comandos
> de la columna derecha son los que se ejecutan en el video para
> mostrarlas en pantalla.

| Componente | Versión | Comando de verificación |
|---|---|---|
| Sistema operativo | `<<< completar >>>` | `winver` (Windows) |
| Flutter SDK | `<<< completar >>>` | `flutter --version` |
| Dart SDK | `<<< completar >>>` | `dart --version` |
| Android Studio | `<<< completar >>>` | Menú *Help → About* |
| Android SDK Platform | `<<< completar >>>` | `flutter doctor -v` |
| Android SDK Command-line Tools | `<<< completar >>>` | `flutter doctor -v` |
| Java / JDK (incluido en Android Studio) | `<<< completar >>>` | `java -version` |
| VS Code | `<<< completar >>>` | `code --version` |
| Extensiones VS Code | Flutter, Dart | `code --list-extensions --show-versions` |
| Emulador (AVD) | `<<< completar >>>` | `flutter emulators` |
| PHP / Laravel (backend) | `<<< completar >>>` | `php -v` · `php artisan --version` |

---

## 3. Instalación del entorno (paso a paso)

### 3.1 Flutter SDK

1. Descargar el SDK estable desde <https://docs.flutter.dev/get-started/install/windows>.
2. Descomprimir en una ruta **sin espacios ni caracteres especiales**,
   por ejemplo `C:\src\flutter`.
3. Agregar `C:\src\flutter\bin` a la variable de entorno `Path` del usuario.
4. Abrir una terminal nueva y verificar:
   ```bash
   flutter --version
   ```

### 3.2 Android Studio y cadena de herramientas nativa

1. Instalar Android Studio.
2. En *Settings → Languages & Frameworks → Android SDK → SDK Tools*,
   marcar e instalar:
   - **Android SDK Command-line Tools (latest)**
   - **Android SDK Build-Tools**
   - **Android SDK Platform-Tools**
   - **Android Emulator**
3. Aceptar las licencias del SDK:
   ```bash
   flutter doctor --android-licenses
   ```

### 3.3 Editor

```bash
code --install-extension Dart-Code.dart-code
code --install-extension Dart-Code.flutter
```

### 3.4 Diagnóstico del framework

```bash
flutter doctor -v
```

**El video debe mostrar la salida completa de este comando, sin hallazgos
pendientes para Android.**

Hallazgos frecuentes y cómo se resolvieron:

| Hallazgo | Solución aplicada |
|---|---|
| `Android license status unknown` | `flutter doctor --android-licenses` y aceptar todas. |
| `cmdline-tools component is missing` | Instalar *Android SDK Command-line Tools (latest)* desde SDK Manager. |
| `Visual Studio not installed` | No aplica: no se compila para Windows escritorio. Se declara como fuera del alcance del proyecto. |
| `Chrome not found` | Opcional; solo afecta al destino web, que no se usa en esta entrega. |

---

## 4. Destino de ejecución y justificación

Se utiliza un **emulador Android (AVD)** creado desde el *Device Manager*
de Android Studio.

- Perfil del dispositivo: `<<< completar, p. ej. Pixel 6 >>>`
- Imagen del sistema: `<<< completar, p. ej. API 34, x86_64 >>>`
- RAM asignada: `<<< completar >>>`

Justificación: el equipo cuenta con virtualización por hardware
habilitada y RAM suficiente para ejecutar la imagen x86_64, que corre
notablemente más rápido que las imágenes ARM traducidas. Además, el
emulador expone el host de desarrollo en `10.0.2.2`, lo que permite
alcanzar el backend local sin depender de la red Wi-Fi ni de la IP
variable de la máquina.

Comandos de verificación:

```bash
flutter emulators
flutter emulators --launch <id_del_emulador>
flutter devices
```

---

## 5. Creación y ejecución del proyecto base

```bash
flutter create --org ec.edu.unach --project-name gestorshop_movil gestorshop_movil
cd gestorshop_movil
flutter run
```

### Dependencias agregadas

En `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^1.2.0
  flutter_dotenv: ^5.1.0

flutter:
  uses-material-design: true
  assets:
    - .env
```

```bash
flutter pub get
```

### Verificación de la recarga en caliente

Con la app corriendo, modificar un texto de `lib/main.dart`, guardar y
pulsar `r` en la terminal (o guardar en VS Code). El cambio aparece en
el emulador **sin reiniciar la app y conservando el estado**. Con `R` se
fuerza el *hot restart*, que sí reinicia el estado.

---

## 6. URL base por variables de entorno

La URL de la API **no está escrita fija en el código**. Se define en un
archivo `.env` en la raíz del proyecto, cargado con `flutter_dotenv` y
leído desde `lib/config/api_config.dart`.

1. Copiar la plantilla:
   ```bash
   copy env.example .env
   ```
2. Ajustar los valores:
   ```env
   API_BASE_URL=http://10.0.2.2:8000/api
   API_DEMO_EMAIL=admin@gestorshop.test
   API_DEMO_PASSWORD=password
   ```
3. Agregar `.env` a `.gitignore` (el archivo `env.example` sí se versiona).

### Por qué `10.0.2.2` y no `localhost`

Dentro del emulador, `localhost` y `127.0.0.1` se refieren **al propio
dispositivo virtual**, no a la computadora donde corre
`php artisan serve`. El emulador de Android reserva la dirección
`10.0.2.2` como alias del *loopback* de la máquina anfitriona; por eso
esa es la dirección correcta para alcanzar el backend local.

Para que Laravel acepte esas conexiones debe escuchar en todas las
interfaces, no solo en el loopback:

```bash
php artisan serve --host=0.0.0.0 --port=8000
```

Si en cambio se usara un **dispositivo físico**, la URL sería la IP LAN
de la PC (`ipconfig` → *Dirección IPv4*), con ambos equipos en la misma
red y el puerto 8000 permitido en el firewall de Windows.

---

## 7. Autorización acotada de tráfico sin cifrar

Desde Android 9 (API 28) el tráfico HTTP en claro está bloqueado por
defecto. La excepción se limita al host de desarrollo:

**`android/app/src/main/res/xml/network_security_config.xml`**

```xml
<network-security-config>
    <base-config cleartextTrafficPermitted="false" />
    <domain-config cleartextTrafficPermitted="true">
        <domain includeSubdomains="false">10.0.2.2</domain>
    </domain-config>
</network-security-config>
```

**`android/app/src/main/AndroidManifest.xml`** — dentro de `<application>`:

```xml
<application
    android:label="gestorshop_movil"
    android:networkSecurityConfig="@xml/network_security_config"
    ... >
```

Y antes de `<application>`, el permiso de red (necesario en *release*;
en *debug* Flutter ya lo inyecta):

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

> ⚠️ **Esta autorización es exclusiva del entorno de desarrollo y debe
> eliminarse antes de cualquier distribución.** En producción el backend
> se sirve por HTTPS y `cleartextTrafficPermitted` queda en `false` para
> todos los dominios.

---

## 8. Solicitud a un endpoint del backend propio

La pantalla principal ejecuta tres pruebas contra la API de GestorShop:

| Botón | Petición | Qué demuestra |
|---|---|---|
| Probar `/ping` | `GET /api/ping` | Conectividad de red pura, sin autenticación. |
| Login JWT | `POST /api/login` | El mecanismo de autenticación del proyecto; guarda el token. |
| Listar productos | `GET /api/productos` | Endpoint protegido real, consumido con `Authorization: Bearer <token>`. |

La pantalla muestra el **código HTTP**, el **tiempo de respuesta en
milisegundos** y el **JSON recibido**, que es la evidencia visual pedida
para el video.

Si el backend aún no tiene un endpoint público de verificación, agregar
en `routes/api.php`:

```php
Route::get('/ping', fn () => response()->json([
    'ok' => true,
    'servicio' => 'GestorShop API',
    'hora' => now()->toDateTimeString(),
]));
```

### Archivos de esta app

```
lib/
├── main.dart                  Pantalla de prueba de conectividad
├── config/
│   └── api_config.dart        Lectura de la URL base desde .env
└── services/
    └── api_service.dart       Cliente HTTP: /ping, /login, /productos
android/app/src/main/res/xml/
└── network_security_config.xml
env.example                    Plantilla de variables de entorno
```

---

## 9. Reproducir el entorno desde cero

```bash
# 1. Backend (en su propia carpeta y terminal)
php artisan migrate
php artisan serve --host=0.0.0.0 --port=8000

# 2. App móvil
git clone <url-del-repositorio>
cd gestorshop_movil
copy env.example .env          # y ajustar API_BASE_URL
flutter pub get
flutter doctor -v              # sin hallazgos pendientes para Android
flutter emulators --launch <id_del_emulador>
flutter devices                # confirma que el emulador está listo
flutter run
```

---

## 10. Limitaciones del entorno

- **Solo se verifica el destino Android.** La compilación para iOS
  requiere macOS con Xcode, hardware del que no se dispone; `flutter
  doctor` reporta esa cadena como no configurada y se declara fuera del
  alcance de esta entrega.
- El emulador consume RAM y CPU de forma significativa; con el backend,
  VS Code y el emulador abiertos simultáneamente el equipo trabaja cerca
  de su límite.
- La conexión por `10.0.2.2` es exclusiva del emulador: al pasar a un
  dispositivo físico hay que cambiar `API_BASE_URL` a la IP LAN y añadir
  ese host a `network_security_config.xml`.
- El tráfico es HTTP sin cifrar, aceptable únicamente en desarrollo local.
