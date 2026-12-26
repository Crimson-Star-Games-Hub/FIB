---
tags: [disseny, nivell, mansio]
---

# Disseny de la mansió (primera missió)

Plànol espacial de la mansió Art Déco de dues plantes generada per `scripts/art_deco_builder.gd`. Serveix de referència per col·locar NPC, objectius, objectes i enemics, i per a qualsevol remodelació futura.

## Convencions

- Coordenades: **X** cap a l'est, **Z** cap al sud, **Y** amunt.
- Planta baixa: sòl **Y=0**, sostre **Y=6**. Planta primera: sòl **Y=7**, coberta **Y=13**.
- Empremta exterior: **X −34..+34**, **Z −33..+28** (68 × 61 u). Parets exteriors de gruix 1 u.
- Les parets es defineixen per la seva línia central; les obertures (portes, arcades i finestres) es retallen de la paret i es tanquen amb marcs i vidres col·lisionables.

## Planta baixa (zona social i de recepció)

| Sala | Extensió (X, Z) | Notes |
| --- | --- | --- |
| **Vestíbul central** (doble alçada) | X −14..+14, Z −5..+22 | Monument central a (0, 9); 8 columnes; 3 aranyes; escala monumental al nord |
| **Rebedor d'entrada** | X −14..+14, Z +22..+28 | Portes principals al sud (decoratives, tancades) |
| **Sala de banquets** (oest) | X −34..−14, Z −5..+28 | 2 taules llargues; finestrals alts a l'oest (protestes) |
| **Saló de ball** (est) | X +14..+34, Z −5..+28 | Terra polit, aranya central |
| **Cuina** (nord-oest) | X −34..−3, Z −33..−5 | Taulells i fogons |
| **Rebost** (nord-est) | X +3..+34, Z −33..−5 | Prestatgeries |
| **Passadís de servei** (nord) | X −3..+3, Z −33..−5 | Porta posterior al nord |

### Circulació de la planta baixa
- Vestíbul ↔ banquets: 2 arcades a X=−14 (Z −1.5..3.5 i 11..16).
- Vestíbul ↔ saló de ball: 2 arcades a X=+14 (mateixes obertures).
- Vestíbul ↔ rebedor: pas ample a Z=+22 (X −8..+8).
- Cuina ↔ banquets (X −27..−24) i rebost ↔ saló (X +24..+27), a la paret Z=−5.
- Cuina ↔ passadís (X=−3, Z −24..−22) i rebost ↔ passadís (X=+3, Z −24..−22).

## Planta primera (zona noble i privada)

El **buit del vestíbul** (X −14..+14, Z −5..+22) deixa una galeria interior d'uns 3 u al seu voltant, amb **barana de ferro forjat** que envolta el buit.

| Espai | Extensió (X, Z) | Notes |
| --- | --- | --- |
| **Galeria nord** | X −14..+14, Z −8..−5 | Rep l'escala monumental |
| **Galeria sud** | X −14..+14, Z +22..+28 | Sobre el rebedor |
| **Galeria oest / est** | X −17..−14 i +14..+17, Z −5..+22 | Donen accés a les habitacions laterals |
| **Despatx privat / VIP** (nord-oest) | X −34..−3, Z −33..−8 | Escriptori i caixa forta |
| **Passadís nord** | X −3..+3, Z −33..−8 | Connecta despatx i habitacions nord |
| **Habitacions nord** | X +3..+18 i +18..+34, Z −33..−8 | Dues habitacions connectades |
| **Habitacions oest** | X −34..−17, Z −8..+9 i +9..+28 | Accés a galeria i balcó oest |
| **Habitacions est** | X +17..+34, Z −8..+9 i +9..+28 | Accés a galeria i balcó est |
| **Balcons exteriors** | X −37..−34 i +34..+37, Z −5..+22 | En voladís, amb barana |

### Circulació de la planta primera
- Escala monumental (14 graons, amplada 10, X −5..+5) → galeria nord per un buit a la barana de Z=−5.
- Galeria nord ↔ passadís nord: porta a Z=−8 (X −3..+3).
- Despatx ↔ passadís (X=−3, Z −22..−20); habitació nord 1 ↔ passadís (X=+3) i ↔ habitació nord 2 (X=+18).
- Galeria oest/est ↔ habitacions laterals: portes a X=∓17 (Z 1..3 i 12..14).
- Habitacions oest/est ↔ balcons exteriors: portes a X=∓34 (Z 1..3 i 12..14).

## NPC, enemics i objectius (posicions actuals)

- **Jugador:** apareix al rebedor, (0, 0.2, 25).
- **MonumentTrigger** (objectiu `area` `monument_central`): (0, 1, 9), radi 6.
- **Sentinelles (5):** (−6,0,9) i (6,0,9) flanquegen el monument; (24,0,9) al saló; (−24,0,9) al banquet; (−15,0,−20) a la cuina. *Nota: no apareixen a l'inici de la missió introductòria "El Banquet"; només s'activen després del brot del virus (Fase 3).*
- **NPC:** Mercader (−24,0,14) al banquet; Guarda (0,0,20) al vestíbul; Viatger (24,0,14) al saló.
