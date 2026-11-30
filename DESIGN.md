# PECOX · Sistema de Diseño Oficial (`DESIGN.md`)

> **Estética:** Eco-Fintech / Smart Reverse Vending Machine (inspiración Behance, Mobbin, Shadcn/ui, Apple Health).  
> **Objetivo:** Alto contraste, profundidad visual y legibilidad a distancia para proyección en auditorio ante jurados y uso diario en PWA/Android.

---

## 1. Paleta de Colores (Design Tokens)

| Token | Hex | Uso principal |
| :--- | :--- | :--- |
| `emeraldDeep` | `#022C22` | Fondos hero oscuros (Splash, Eco Wallet base, cabecera ejecutiva) |
| `emeraldPrimary` | `#006C49` | Color primario de marca, botones CTA principales, íconos activos |
| `emeraldBright` | `#10B981` | Acentos luminosos, anillos de progreso, pines activos, badges |
| `mintGlow` | `#6EE7B7` | Textos secundarios sobre verde oscuro, brillo de escáner IA/QR |
| `mintSurface` | `#ECFDF5` | Fondos suaves de chips, iconos destacados y tarjetas promocionales |
| `canvasBg` | `#F4F7F5` | Fondo base global (evita blanco plano quemado en proyectores) |
| `surfaceCard` | `#FFFFFF` | Tarjetas elevadas con borde `#E2EBE6` y sombra difusa |
| `inkPrimary` | `#0F172A` | Títulos y cifras clave (máximo contraste en auditorio) |
| `inkSecondary` | `#475569` | Textos descriptivos y etiquetas de apoyo |
| `inkMuted` | `#64748B` | Metadatos, placeholders y captions |
| `statusSuccess` | `#16A34A` | Estación activa, PET aceptado, ticket reclamado |
| `statusWarning` | `#D97706` | Pendiente de revisión, saldo insuficiente, advertencias ópticas |
| `statusDanger` | `#DC2626` | Material no admitido, estación fuera de servicio, errores |

---

## 2. Tipografía (Auditorio + Mobile First)

* **Títulos y cifras hero:** `Plus Jakarta Sans` (pesos `600`, `700`, `800`, *letterSpacing* `-0.4` a `-0.8` en titulares grandes).
* **Cuerpo, formularios y datos:** `Inter` (pesos `400`, `500`, `600`) con `FontFeature.tabularFigures()` en contadores de puntos, porcentajes de confianza IA y KPIs.
* **Regla de contraste para proyector:** Evitar textos críticos menores a `12px`; títulos de pantalla en `24px–28px`, métricas hero en `36px–44px`.

---

## 3. Superficies, Radios y Sombras

* **Radios:** `sm = 10`, `md = 14`, `lg = 20`, `xl = 24`, `pill = 999`.
* **Elevación multicapa:** Sombra ambiental `Color(0x0D0F172A)` (`blurRadius: 24, offset: (0, 8)`) + micro-borde `1px` en `#E2EBE6` para que cada tarjeta destaque sobre `#F4F7F5`.
* **Shell Responsive para Web/Proyector:** En pantallas anchas (`width > 560`), centrar la vista móvil en un marco elegante (`maxWidth: 440`) sobre un fondo ambiental esmeralda oscuro sutil, evitando estiramiento horizontal.

---

## 4. Iconografía y Motion

* **Iconos:** `lucide_icons_flutter` (mismo set geométrico que Shadcn/ui) en todo el proyecto — prohibido usar caracteres ASCII como `'‹'` o mezclar estilos inconsistentes.
* **Animaciones (`flutter_animate` + `confetti`):**
  * Entradas escalonadas de tarjetas: `fadeIn(duration: 380ms) + slideY(begin: 0.08, curve: easeOutCubic)`.
  * Efecto *shimmer* sutil en la tarjeta **Eco Wallet**.
  * Línea láser vertical continua en los visores de QR e IA (`TinyCLIP`).
  * Explosión de **Confetti** en momentos de recompensa (`P15` +50 pts y `P23` cupón generado).
  * Gráficos interactivos animados (`fl_chart` + `percent_indicator`) en `GC 06` y Perfil.

---

## 5. Assets 3D de Marca (`assets/images/`)

* `onboarding_station.png` — Estación inteligente PECOX 3D + pin de ubicación.
* `onboarding_pet.png` — Botella PET 500 ml + aro holográfico de validación de peso.
* `onboarding_rewards.png` — Escaneo QR + puntos eco + recompensa.
* `reward_detergente.png`, `reward_aceite.png`, `reward_arroz.png`, `reward_canasta.png` — Renders de producto 3D limpios para el catálogo de recompensas.
