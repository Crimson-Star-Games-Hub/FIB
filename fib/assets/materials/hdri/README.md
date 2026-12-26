# HDRIs — Poly Haven (CC0)

Cels HDRI reals per als entorns de FIB. Tots provenen de [Poly Haven](https://polyhaven.com/)
i són **CC0 1.0 Universal (domini públic)**: es poden usar, modificar i distribuir
lliurement, sense atribució obligatòria.

Data de descàrrega: 2026-12-18. Resolució 2K (`.hdr`, RGBE), sense modificar.

| Preset | Fitxer | Asset original | Mida |
|---|---|---|---|
| Dia (hospital) | `kloofendal_48d_partly_cloudy_puresky_2k.hdr` | [kloofendal_48d_partly_cloudy_puresky](https://polyhaven.com/a/kloofendal_48d_partly_cloudy_puresky) | 5,2 MB |
| Capvespre (El Raso, platja, ajuntament, mansió) | `belfast_sunset_puresky_2k.hdr` | [belfast_sunset_puresky](https://polyhaven.com/a/belfast_sunset_puresky) | 4,4 MB |
| Nit (variant nocturna de `DayNight`, reflexos d'interiors) | `satara_night_no_lamps_2k.hdr` | [satara_night_no_lamps](https://polyhaven.com/a/satara_night_no_lamps) | 7,2 MB |

- Recursos `Sky` (PanoramaSkyMaterial) que els embolcallen: `sky_day.tres`,
  `sky_dusk.tres` i `sky_night.tres` (aquesta mateixa carpeta).
- Els `.import` porten `compress/mode=2` (VRAM), `mipmaps/generate=true` i
  `detect_3d/compress_to=0`.
- `scripts/sky_library.gd` és el registre central; `DayNight` intercanvia el cel
  de capvespre/dia pel de nit quan es fa fosc (`NIGHT_PANO_FACTOR`).
