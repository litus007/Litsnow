# Litsnow

Client de GeForce NOW per a ús personal: una versió pròpia, en català, del client
de codi obert OpenNOW. Hi ha tres peces: l'aplicació d'escriptori (Qt Quick amb un
nucli i un reproductor natius en Rust), un client web desplegable i una closca
Android que obre aquest client web a pantalla completa.

Cal un compte propi de GeForce NOW. La subscripció, la regió i el maquinari
determinen quins jocs i quines opcions d'emissió tens disponibles. El projecte no
té cap vinculació amb NVIDIA; NVIDIA i GeForce NOW són marques de NVIDIA
Corporation.

## Què hi ha al repositori

| Carpeta | Què és |
| --- | --- |
| `litsnow-qt/` | Aplicació d'escriptori: interfície QML, integració C++ i proves de Qt |
| `native/litsnow-core/` | Servei en Rust: comptes, preferències, catàleg i sessió |
| `native/litsnow-streamer/` | Reproductor natiu NVST: vídeo, àudio, entrada i FFI cap a Qt |
| `litsnow-android/` | Closca Android (WebView) que empaqueta el client web en un APK |
| `litsnow-web-backup/` | Còpia de seguretat del client web (bundle de git) i el seu hook |
| `locales/` | Catàlegs de text; el català és l'idioma per defecte |
| `docs/` | Arquitectura, protocols, guies d'acceptació i d'alliberament |
| `scripts/` | Eines del repositori (traduccions, captures, comprovacions) |

## Aplicació d'escriptori

Requisits: Qt 6.8 o superior amb Quick, Multimedia i ShaderTools, CMake 3.24+,
un compilador de C++20, SDL3, Cargo i les dependències multimèdia de la teva
plataforma. A Linux cal també `pkg-config`, `libwayland-dev` i
`wayland-protocols`, encara que compilis per a X11.

```sh
cmake -S litsnow-qt -B build/litsnow-qt -DCMAKE_BUILD_TYPE=Debug
cmake --build build/litsnow-qt
ctest --test-dir build/litsnow-qt --output-on-failure
```

Per provar l'inici de sessió i el joc cal un compte de GeForce NOW. Sense compte
pots executar les proves ràpides i les comprovacions de rendiment descrites a
`litsnow-qt/README.md`.

## Client web

El codi del client web no viu en aquest repositori, sinó en un clone de treball a
part. Per no perdre'l, la seva història completa es guarda com a bundle de git:

```cmd
git clone litsnow-web-backup\litsnow-web.bundle opennow-web
cd opennow-web
bun install
bun run build
```

El bundle inclou el `render.yaml` i el `RENDER.md` per desplegar-lo a Render com un
únic servei. El hook de `litsnow-web-backup/` regenera el bundle i el deixa
preparat al repositori després de cada commit al clone; `install-hook.cmd` el
dona d'alta i `litsnow-web-backup/README.md` explica com restaurar-lo.

## APK Android

`litsnow-android/build.cmd` compila i signa l'APK sense Gradle, amb només un JDK 17
i l'Android SDK (build-tools 34 i la plataforma 34). Accepta `JAVA_HOME` i
`ANDROID_SDK_ROOT`, i si no els troba fa servir la toolchain de
`.work\android-tools`.

```cmd
set "JAVA_HOME=C:\ruta\al\jdk-17"
set "ANDROID_SDK_ROOT=C:\ruta\a\android-sdk"
litsnow-android\build.cmd
```

El resultat és `litsnow-android\Litsnow-web.apk`. L'aplicació demana la URL del
servidor el primer cop i la recorda; per canviar-la després n'hi ha prou de
prémer enrere fins que la web ja no retrocedeixi i tornar a escriure-la. Els
passos complets són a `litsnow-android/README.md`.

## Integració contínua

`.github/workflows/` conté la integració contínua de les comprovacions natives i
d'unitats de Qt, els passos compartits a `.github/actions/` i les plantilles
d'incidències. Les proves de l'aplicació d'escriptori necessiten MSVC o Clang,
Qt 6.8.3 i SDL3; el client web i l'APK es compilen localment.

## Llicència

MIT, vegeu `LICENSE`. El codi prové d'OpenNOW (OpenCloudGaming), que també es
publica sota llicència MIT, i conserva els avisos de copyright originals. Els
avisos de tercers són a `THIRD_PARTY_NOTICES`.
