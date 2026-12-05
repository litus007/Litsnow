# El mòbil com a mando virtual per a Lits now

Pregunta: pot l'aplicació (Android) fer de mando virtual per a l'aplicació d'escriptori,
per tenir mandos virtuals amb què jugar als jocs de GeForce NOW?

**Resposta curta: sí, és viable i encaixa bé a l'arquitectura actual, però no és un
«mando Bluetooth»: és un dispositiu d'entrada propi d'Lits now.** A sota hi ha el perquè
tècnic, les tres maneres de fer-ho i el que recomano.

## 1. Per què és viable

Lits now ja té exactament la peça que cal: `ControllerInput` descobreix mandos amb **SDL3**,
en llegeix l'estat i l'envia al reproductor natiu, que serialitza un **esdeveniment de
mando de 38 bytes** i el transporta pel canal d'entrada parcialment fiable de NVST
(vegeu `docs/native-gamepad-input.md`). El protocol admet **quatre caselles de mando**
(`0` a `3`) i un bitmap de mandos connectats.

Conseqüència: si som capaços de fer aparèixer un mando més davant de `ControllerInput`,
la resta del camí —codificació, transport, servidor, joc— ja funciona i no s'ha de tocar.
El problema es redueix a *injectar un mando virtual al PC* i *transportar l'estat del
telèfon fins aquí*.

A més, GeForce NOW no distingeix un mando virtual d'un de físic: només rep l'esdeveniment
de 38 bytes. No cal cap acord amb NVIDIA ni cap API especial.

## 2. Tres arquitectures possibles

### Opció A — Controlador de kernel virtual (ViGEmBus / vgamepad)

L'app d'escriptori crea un mando Xbox 360 virtual amb ViGEmBus i el telèfon envia l'estat
per la xarxa local.

- **Avantatges:** el mando virtual és visible per a *qualsevol* joc del PC, no només per a
  Lits now; ecosistema madur.
- **Inconvenients:** controlador de kernel de tercers (instal·lació, signatura, permisos
  d'administrador), només Windows, i un mando global pot interferir amb altres
  aplicacions. Afegeix una dependència pesada a un client que avui no en té cap.

### Opció B — Mando virtual SDL dins del procés (recomanada)

SDL 3 permet crear un mando virtual dins del mateix procés
(`SDL_AttachVirtualJoystick`). Lits now ja enllaça SDL3 per als mandos físics, així que el
mando del telèfon apareixeria a `ControllerInput` com un mando més, amb el seu nom
(«Telèfon de la Marta»), la seva bateria i la seva casella.

- **Avantatges:** cap controlador de tercers, cap permís d'administrador, multiplataforma
  (Windows, Linux, macOS amb el mateix codi), aïllat dins d'Lits now, i reutilitza
  íntegrament el camí d'entrada existent. El mando és invisible per a la resta del sistema,
  que és exactament el que volem.
- **Inconvenients:** només serveix per a Lits now. Si algun dia es vol un mando virtual
  global, caldrà l'opció A a Windows i una altra solució a Linux (uinput).

### Opció C — Enviar l'estat directament al streamer

Saltar-se SDL i construir l'esdeveniment de 38 bytes al costat del telèfon o al nucli.

- **Avantatges:** menys capes, latència mínima.
- **Inconvenients:** duplica la lògica del còdec d'entrada, trenca el contracte de
  `docs/native-gamepad-input.md` i fa que qualsevol canvi de protocol s'hagi de fer en dos
  llocs. No ho recomano.

## 3. Disseny recomanat (opció B)

```
[App Android]  --UDP (estat 60-125 Hz)-->  [Lits now Qt: servidor local]
   ^   |                                          |
   |   +-- haptics (rumble) <---------------------+
   |                                              v
   +-- codi QR d'aparellament          SDL_AttachVirtualJoystick
                                                  v
                                          ControllerInput -> NVST -> joc
```

Detalls que decideixen si això es nota o no:

1. **Aparellament segur.** El PC mostra un codi QR amb adreça, port i un testimoni d'un sol
   ús; el telèfon l'envia al primer paquet. Sense això, qualsevol a la Wi-Fi podria jugar
   amb el teu compte. A més, el servidor ha d'escoltar només a loopback o a la LAN i
   verificar un HMAC per paquet.
2. **Transport UDP amb seqüència i marca de temps.** TCP afegeix capçaleres i bloquejos;
   NVST ja treballa amb esdeveniments parcialment fiables i descarta els vells. Cal
   enviar a la freqüència de la pantalla del telèfon (mínim 60 Hz) i enviar sempre l'últim
   estat, no tots.
3. **Latència esperada.** A LAN, 3-8 ms de xarxa més 1-2 ms de processament: en total uns
   5-15 ms addicionals. És acceptable per a la majoria de jocs, però perceptible en jocs de
   ritme o d'esports. A Wi-Fi congestionada el jitter és el problema real, no la mitjana:
   convé un búfer d'un o dos esdeveniments i descartar els antics.
4. **Haptics de tornada.** El mateix canal en sentit invers (PC → telèfon) ha de transportar
   el *rumble* que NVST envia al mando. Sense això, el mando virtual se sent «mort».
5. **Disposició configurable.** Un mando tàctil fix no serveix per a tots els jocs: cal un
   editor amb plantilles (Xbox, PlayStation, Stadia), opacitat, mida i posició, i opció de
   girar la pantalla. Això és el 70 % de la feina real del producte.
6. **Trets del telèfon.** Giroscopi i acceleròmetre es poden mapar a l'estic dret, però el
   protocol natiu de GeForce NOW **no exposa informes de moviment**: la cadena
   `qt_native_gyro_unavailable` de `locales/en.json` ho diu literalment («The GeForce NOW
   native input protocol does not expose motion reports»), i l'esdeveniment de 38 bytes de
   `docs/native-gamepad-input.md` només porta botons, gallets i estics. Caldria convertir
   el moviment en valors d'estic, cosa que funciona però no és el mateix que un giroscopi
   natiu.
7. **Caselles.** GFN accepta quatre mandos; el telèfon n'ocuparia una. Si ja hi ha dos
   mandos físics connectats, cal deixar triar al jugador quina casella ocupa el telèfon.

## 4. Riscos i com es mitigarien

| Risc | Impacte | Mitigació |
| --- | --- | --- |
| Latència i jitter del Wi-Fi | Alt en jocs ràpids | UDP, búfer curt, indicador de qualitat de connexió a l'app |
| Seguretat (qualsevol a la LAN) | Alt | Aparellament per QR, testimoni d'un sol ús, HMAC per paquet, límit de dispositius |
| Sensació «sense mando» | Mitjà | Haptics, botons grans, zona morta configurable, vibració en prémer |
| Bateria del telèfon | Mitjà | Enviar només canvis d'estat i aturar la pantalla quan no es toca |
| Duplicació de codi d'entrada | Mitjà | No tocar NVST: injectar a SDL i deixar que el camí existent faci la feina |
| Només funciona amb Lits now | Baix | És l'objectiu; si cal mando global, opció A a Windows |

## 5. Esforç estimat

- **Prototip** (aparellament, UDP, mando SDL virtual, un sol perfil de botons):
  1-2 setmanes d'una persona.
- **Producte presentable** (editor de disposició, plantilles, haptics, indicador de
  qualitat, gestió de caselles, traducció, proves amb dos telèfons i un mando físic alhora):
  4-6 setmanes.
- **Cost de manteniment:** baix, perquè no toca ni el protocol ni el streamer.

## 6. Conclusió

Sí, l'app pot ser un mando virtual per a Lits now, i és una de les extensions amb millor
relació entre esforç i valor de tot el projecte: no necessita permisos especials, no depèn
de NVIDIA, funciona igual a Windows, Linux i macOS i reutilitza el camí d'entrada que ja
existeix.

El que **no** és: no substitueix un client Android de GeForce NOW i no dona un mando a
jocs fora d'Lits now (tret que s'accepti la dependència de ViGEmBus a Windows).

Següent pas concret, si es vol tirar endavant: una prova de concepte de dues setmanes amb
un botó, un estic i un pad direccional enviats per UDP des d'un telèfon al PC, injectats
amb `SDL_AttachVirtualJoystick` dins de `ControllerInput`, i mesurar la latència punta a
punta amb l'overlay d'estadístiques que ja té el client.
