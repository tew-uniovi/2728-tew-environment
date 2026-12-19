<p align="center">
  <img src="/img/logo-epigijon.png" alt="Logo EPI Gijón" width="200"/>
</p>

# Entorno de desarrollo TEW (dev container)

Entorno reproducible para la asignatura *Tecnologías Web* (Universidad de Oviedo). Es un [dev container](https://containers.dev/): VS Code abre este repositorio dentro de un contenedor Docker que ya trae todas las herramientas instaladas, así que no hace falta instalar nada en tu máquina salvo Docker y VS Code.

Está pensado para desarrollar y desplegar **aquaapp**, el proyecto que construyes en las prácticas: un servicio de autenticación en Rust, un backend Spring Boot y un cliente TypeScript servido con un servidor HTTP propio.

## Qué incluye

| Herramienta | Versión | Para qué se usa |
|---|---|---|
| Java (Temurin) | 25 | `aquaapp-backend` y `aquaapp-webtest` |
| Maven | 3.10.0 | `mvn verify`, `mvn spring-boot:run` |
| Rust (`rustc`, `cargo`, clippy, rustfmt) | estable | `aquaapp-auth` |
| Deno | última 2.x | `aquaapp-cliente` (sustituye a Node.js, ver [MIGRACION-DENO.md](MIGRACION-DENO.md)) |
| Docker CLI + Compose | del host | `docker compose up --build` (Docker-outside-of-Docker: usa el Docker de tu máquina) |
| Git | sistema | clonado del proyecto |
| opencode | última | asistente de código en terminal (`opencode`); se instala en `post-create.sh` |

Extensiones de VS Code instaladas automáticamente: las mismas que lleva el VS Code portátil de `entornoTEW28` (Extension Pack for Java con sus componentes —Language Support, Debugger, Test Runner, Dependency Viewer, Maven y Gradle—, rust-analyzer, Even Better TOML y ESLint), más Deno, Prettier (formateador por defecto para TypeScript), GitLens, opencode y Docker.

### Puertos reenviados

| Puerto | Servicio |
|---|---|
| 80 | `aquaapp-cliente` (Deno), entrada principal: <http://localhost/aquaapp/> |
| 8080 | `aquaapp-backend` (Spring Boot) |
| 9000 | `aquaapp-auth` (Rust) |

### Cachés persistentes

Cinco volúmenes de Docker evitan volver a descargar dependencias cada vez que se reconstruye el contenedor: `tew-m2` (`~/.m2`), `tew-cargo-registry` (registro de cargo), `tew-deno-cache` (caché de Deno) y `tew-opencode-data` / `tew-opencode-config` (credenciales, sesiones y configuración de opencode).

## Cómo usarlo

1. Instala [Docker](https://www.docker.com/products/docker-desktop/) y [VS Code](https://code.visualstudio.com/) con la extensión *Dev Containers*.
2. Clona este repositorio y ábrelo en VS Code.
3. Ejecuta **Dev Containers: Reopen in Container** (paleta de comandos, `Ctrl+Shift+P`).
4. La primera vez tarda unos minutos: construye el contenedor, instala las herramientas y ejecuta `post-create.sh`, que clona aquaapp en `dir-aquaapp/` (si has definido `PROYECTO_URL`, ver [Variables de `post-create.sh`](#variables-de-post-createsh)) y muestra las versiones instaladas.

Una vez dentro, desde un terminal del contenedor:

```bash
cd dir-aquaapp

# Todo el stack con Docker
docker compose up --build            # http://localhost/aquaapp/

# O cada servicio por separado (un terminal cada uno, mismo JWT_SECRET en auth y backend)
export JWT_SECRET=secreto-compartido-de-ejemplo-para-aquaapp-2627
(cd aquaapp-auth && cargo run)
(cd aquaapp-backend && AUTH_URL=http://localhost:9000 mvn spring-boot:run)
(cd aquaapp-cliente && deno install && deno task build && deno run --allow-net --allow-read server.mjs --backend http://localhost:8080)
```

### opencode

Ejecuta `opencode` en un terminal del contenedor (desde `dir-aquaapp/` para que vea el proyecto). La primera vez, inicia sesión con tu proveedor: `opencode auth login`. Las credenciales se guardan en un volumen y no se pierden al reconstruir el contenedor ni se versionan. Su configuración (`~/.config/opencode/opencode.jsonc`) se crea mínima y puedes editarla; si quieres fijar modelo o proveedor para todo el equipo, añade un `opencode.jsonc` en la raíz del proyecto.

Las instrucciones completas de build, test y arquitectura del proyecto están en su `README.md` y `AGENTS.md`.

## Instalación local (sin dev container)

Si prefieres no usar Docker, puedes instalar las herramientas directamente en tu máquina. Tras cada paso, abre un **terminal nuevo** para que se carguen las variables de entorno.

### 1. Java 25

Usa el instalador o, alternativamente:

1. Descarga los binarios del JDK para tu sistema: <https://www.oracle.com/es/java/technologies/downloads/#java25>
2. Crea una variable `JAVA_HOME` que apunte a la raíz del directorio descomprimido, por ejemplo `C:\Program Files\Java\jdk-25.0.4.1`.
3. Añade la carpeta `bin` al `Path` (en Windows, `%JAVA_HOME%\bin`).
4. Comprueba que se reconoce: `java --version`.

### 2. Maven 3.10.0

1. Descarga los binarios: <https://maven.apache.org/download.cgi>
2. Crea una variable `MAVEN_HOME` que apunte a la raíz del directorio descomprimido, por ejemplo `C:\Program Files\Apache\apache-maven-3.10.0`.
3. Añade la carpeta `bin` al `Path` (en Windows, `%MAVEN_HOME%\bin`).
4. Comprueba que se reconoce: `mvn --version`.

### 3. Deno

Descárgalo e instálalo desde <https://docs.deno.com/runtime/getting_started/installation/> (sustituye a Node.js en esta asignatura). Comprueba la instalación con `deno --version`.

### 4. Git

Descárgalo e instálalo desde <https://git-scm.com/install>.

### 5. Rust (vía rustup)

Instálalo desde <https://rust-lang.org/tools/install/>. Comprueba con `rustc --version` y `cargo --version`.

### 6. VS Code y extensiones

Descarga VS Code desde <https://code.visualstudio.com/download> e instala estas extensiones:

- **Deno** (`denoland.vscode-deno`): soporte de TypeScript para el cliente.
- **Extension Pack for Java** (`vscjava.vscode-java-pack`), que incluye las extensiones de Java de Red Hat para poder depurar y ejecutar.
- **rust-analyzer** (`rust-lang.rust-analyzer`) para el servicio de autenticación.

Con todo instalado, los comandos para arrancar el proyecto son los mismos que en [Cómo usarlo](#cómo-usarlo).

## Estructura del repositorio

```
.devcontainer/
  devcontainer.json   Definición del entorno (imagen, features, puertos, extensiones)
  post-create.sh      Script que se ejecuta una vez al crear el contenedor
dir-aquaapp/           Tu aquaapp, clonada por post-create.sh (ignorada por git aquí)
MIGRACION-DENO.md     Análisis de la migración de Node a Deno
```

## Cómo se configura

Todo se controla desde [.devcontainer/devcontainer.json](.devcontainer/devcontainer.json):

- **`image`**: imagen base `mcr.microsoft.com/devcontainers/base:ubuntu-24.04`.
- **`features`**: herramientas instaladas encima de la imagen. Para cambiar una versión, edita su opción; por ejemplo, Java:
  ```jsonc
  "ghcr.io/devcontainers/features/java:1": { "version": "25", "mavenVersion": "3.10.0" }
  ```
- **`mounts`**: los volúmenes de caché descritos arriba.
- **`forwardPorts` / `portsAttributes`**: puertos accesibles desde tu navegador.
- **`customizations.vscode`**: extensiones y ajustes. `deno.enablePaths` limita Deno a `aquaapp-cliente` para que no interfiera con el resto del código.
- **`postCreateCommand`**: ejecuta `post-create.sh`.

Después de cambiar la configuración, ejecuta **Dev Containers: Rebuild Container**.

### Variables de `post-create.sh`

| Variable | Por defecto | Efecto |
|---|---|---|
| `PROYECTO_URL` | *(vacía)* | URL del repositorio de tu aquaapp. Si no está definida, no se clona nada y puedes hacerlo a mano. Puedes definirla como variable de entorno en tu máquina antes de abrir el contenedor. |

Si el repositorio es privado, el clonado automático falla: ejecuta `gh auth login` (o configura tus credenciales de Git) y luego `git clone <url> dir-aquaapp` a mano.

## Limitaciones conocidas

- **Tests E2E (`mvn verify -Pe2e`)**: Selenium abre Chrome con ventana y el contenedor no tiene navegador ni pantalla. Hace falta añadir Chromium y un modo headless en `DriverFactory`; hasta entonces, ejecútalos desde el host.
- **Entorno Windows de aula (`entornoTEW28`)**: es independiente de este dev container y todavía usa Node, no Deno.
- **Documentación de aquaapp**: si su README o `AGENTS.md` mencionan Node.js, ten en cuenta que este entorno usa Deno para el cliente.
- El dev container no se ha probado todavía en construcción completa; si algún feature falla al construirse, revisa las versiones en `devcontainer.json`.

## Licencia

Este proyecto de ejemplo se distribuye bajo licencia [MIT](https://opensource.org/licenses/MIT).

---

<p align="center">
  <img src="/img/logo-epigijon.png" alt="Logo EPI Gijón" width="32" style="vertical-align: middle;"/>
  &nbsp;Tecnologías Web - Grado en Ingeniería Informática de Tecnologías de la Información
</p>
