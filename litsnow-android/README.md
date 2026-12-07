# Litsnow Android (personal)

Closca Android mínima (`cat.litsnow.web`) que carrega el client web de Litsnow a
pantalla completa dins d'un `WebView`. És per a ús personal: no es publica a cap
botiga i no inclou cap dependència d'AndroidX ni Gradle. L'APK fa uns 38 KB.

## Què fa

- Arrenca directament al client desplegat a `https://litsnow-web.onrender.com`,
  que va inclòs a l'APK: no cal configurar res el primer cop.
- **Canviar la URL**: prem el botó **⚙** de la cantonada inferior dreta, o
  enrere quan la web ja no pot retrocedir més i surt el diàleg «Servidor».
  L'adreça queda desada entre arrençaments; no cal reinstal·lar res.
- Accepta `http://` i `https://`; si no poses esquema s'hi afegeix `https://`, i
  només es desa l'origen (sense camí).
- Avisa amb un toast si el servidor no respon (el pla gratuït de Render s'adorm).
- Pantalla sempre encesa, pantalla completa immersiva, micròfon per a la veu i
  enllaços externs oberts al navegador del telèfon.

## Compilar

Cal un JDK 17 i l'Android SDK amb `build-tools;34.0.0` i `platforms;android-34`:

```cmd
set "JAVA_HOME=C:\ruta\al\jdk-17"
set "ANDROID_SDK_ROOT=C:\ruta\a\android-sdk"
build.cmd
```

Si no hi són, l'script fa servir `.work\android-tools\jdk-17.0.21.1+2` i
`.work\android-tools\sdk` (la toolchain local del projecte). El resultat és
`Litsnow-web.apk`, signat amb `litsnow-debug.keystore` (es genera si no existeix;
clau `android`). Conserva aquest keystore: si canvia, Android tracta l'APK com una
app diferent i cal desinstal·lar l'anterior abans d'instal·lar-la.

## Instal·lar al mòbil

Amb cable i depuració USB:

```cmd
platform-tools\adb.exe install -r Litsnow-web.apk
```

Sense cable: copia `Litsnow-web.apk` al telèfon (Drive, correu, USB), obre'l des
del gestor de fitxers i permet «Instal·la aplicacions desconegudes» per a aquesta
aplicació.

## Canviar la URL del servidor

1. Obre Litsnow: entra sol al client de Render.
2. Prem el botó **⚙** de la cantonada inferior dreta i surt el diàleg «Servidor».
3. Escriu l'origen, per exemple `http://192.168.1.50:3210` per a un servidor de
   la teva xarxa.
4. **Desa**: la pàgina es recarrega a l'instant i l'adreça queda desada.

També pots obrir el diàleg prement **enrere** quan la web ja no retrocedeix.

## Limitacions conegudes

- L'entrada del joc és de teclat, ratolí i comandament; en un telèfon no hi ha
  controls tàctils, així que veuràs la sessió però no podràs jugar-hi sense
  afegir-hi una capa de botons virtuals.
- `usesCleartextTraffic` està activat per poder apuntar a servidors `http://`
  propis; en producció fes servir HTTPS.
- La icona i el nom surten de `res/mipmap-*/` i `res/values/strings.xml`.
