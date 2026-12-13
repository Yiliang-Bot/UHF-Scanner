# Design Notes

## Mechanical modules (3D printed)

1. **Phone holder** — adjustable width clamp, soft pads, tilt angle for
   reading while scanning. Parametric: phone width / thickness / case.
2. **Antenna head** — forward-facing UHF antenna under the phone.
   Keep metal, battery, and ESP32 ground planes away from the antenna.
   Parametric: antenna width / height / depth, tilt.
3. **Body** — ESP32, UHF reader module, buck-boost charger / power path,
   trigger switch, buzzer, LED, USB-C charging input, flashing
   and debug.
4. **Grip + battery adapter** — pistol grip sized for a Bosch 12 V Max
   3.0 Ah pack (approx. 47 x 50 x 86 mm, 0.18 kg for the original GBA
   12V 3.0Ah; compatible packs may vary). The pack stem inserts up into
   the grip, its base cap forms the bottom of the grip, and side latch
   buttons must stay reachable for swapping. Parametric: latch,
   contact position, pack width / depth — measure the actual pack
   before printing.

Print material target: PETG or ASA for toughness and heat resistance.
PLA only for fit-check prototypes.

## Electronics

| Block | Draft choice | Notes |
| --- | --- | --- |
| Controller | ESP32 / ESP32-S3 | BLE + Wi-Fi, UART to reader |
| UHF reader | R200-class module | EPC Gen2, UART, 3.3-5 V supply, external antenna |
| Antenna | Ceramic patch / panel, band-matched | Size trades range vs. head size |
| Power | Power-tool pack + USB-C, buck-boost charger / power path -> 5 V / 3.3 V | See power notes below |
| Input | Trigger switch | Hold to inventory, release to stop |
| Feedback | Buzzer, LED, optional vibration motor | Beep on new tag / batch |
| Phone link | BLE first, Wi-Fi web UI as fallback | iOS has no Web Bluetooth in Safari |

## Power

```text
                         +----------------------+
USB-C 5 V / 12 V-class ->| PD sink controller + |-> System rail -> 5 V / 3.3 V
  (negotiated input)     | buck-boost charger   |   ESP32 + UHF reader
                         | with power path      |
Power-tool battery <---->| (charge in parallel, |
  in grip, swappable     |  scan while charging)|
                         +----------------------+
```

- Input: swappable Bosch 12 V Max 3.0 Ah Li-ion pack. This is a
  3-cell (3S) pack: 10.8 V nominal, 12.6 V fully charged, about
  32-36 Wh. System input range design target: 9.0-12.6 V from the
  pack, with low-voltage cutoff above deep-discharge.
- **USB Type-C port**: PD sink input at 5 V and higher negotiated
  voltages (design for 5 V / 12 V-class sources; standard USB PD fixed
  steps are 5 / 9 / 15 / 20 V, so the converter must accept a wide
  input range rather than assuming exactly 12 V).
- **Buck-boost conversion**: one bidirectional buck-boost charger /
  power-path stage (BQ25730-class, 1-5 cell) sits between USB-C,
  battery, and system rail. It steps USB-C voltage up or down to the
  battery charge voltage, powers the scanner while charging in
  parallel so the scanner can scan while charging, and lets the
  battery supplement the system when USB-C power is not enough.
- **Charging is a controlled branch, not a direct parallel wire**:
  never connect a buck-boost output directly across a lithium pack.
  Charge current, charge voltage (per cell count), termination,
  temperature sensing, and pack BMS / balancing must match the exact
  power-tool pack. Until the pack brand / cell count is confirmed,
  charging stays disabled in firmware / hardware strapping and the
  original tool charger remains the safe charging method.
- Buck / buck-boost input range must cover full-charge pack voltage
  and maximum USB-C input voltage with margin.
- Separate rails: 5 V for reader module if required, 3.3 V for ESP32 logic.
- Add fuse, reverse-polarity protection, low-voltage cutoff, input
  current limit, backfeed protection between USB-C and battery, and a
  physical power switch.
- **v1 USB-C role (confirmed): PD sink input only** — charging in,
  scan while charging. USB-C power output to a phone is out of scope
  for v1 and can be revisited later with a dual-role PD controller.

## Firmware flow

```text
Boot -> self-test reader -> advertise BLE / start Wi-Fi UI
Trigger pressed -> start UHF inventory -> stream EPC + RSSI
Trigger released -> stop inventory -> send batch summary
Phone -> deduplicate, count, search, export
```

## Open questions

- Exact Bosch 12 V pack variant (original vs. compatible) and latch measurements
- Taiwan UHF band plan and reader module variant to order
- Antenna gain target: pocket-size head vs. longer range
- Phone management: web UI only, or native iOS/Android app
- What is being counted, and what fields management needs

## Reference 3D-print models for the Bosch 12 V pack

Use existing community models as fit references for the grip socket
instead of guessing dimensions from the pack photo. Print a small test
socket first, check latch and contact fit on the actual pack, then
scale / add 0.3-0.5 mm clearance as needed before printing the full grip.

- Bosch BAT414 / GBA12V30 battery wall mount (Printables) — same
  12 V Max 3.0 Ah pack class, base / latch fit reference.
  https://www.printables.com/model/76607-bosch-bat414gba12v30-12v-battery-wall-mount
- Bosch 12V battery mounting (GBA) (Printables) — GBA 12 V base fit,
  PETG, no supports in suggested orientation.
  https://www.printables.com/model/71144-bosch-12v-battery-mounting-gba-bosch-gba-12v-akkuh
- Bosch 12V battery holder (Printables, coxx) — note the author edited
  the inside shape by -0.1 mm after fit feedback; treat clearance as a
  tunable parameter.
  https://www.printables.com/model/252079-bosch-12v-battery-holder
- Community Bosch Pro 12 V battery sockets / power adapters
  (Thingiverse) — electrical socket versions with slots for flat
  connectors (commonly 6.3 mm spade / flat connectors) for powering
  other devices; use these for contact position reference, not the
  wall mounts.

Caution: Bosch 12 V packs may rely on the tool for over-discharge
protection, so the scanner must implement its own low-voltage cutoff
and must not drain the pack below the safe limit.

## UHF reader module options

Taiwan UHF RFID band: **922-928 MHz**. Any module must be settable to
that band (US 902-928 MHz variants usually cover it; EU 865-868 MHz
variants do not). Verify region / frequency setting in firmware before
ordering. Transmit power and antenna gain together determine range and
regulatory compliance; do not run maximum power by default.

| Option | Class | Interface | Notes |
| --- | --- | --- | --- |
| R200 module | Low-cost, approx. US$25-55 | UART TTL, 3.3 V logic, 5 V supply recommended | EPC Gen2, external ceramic antenna via U.FL; ESP32/Arduino libraries exist; range depends heavily on antenna (60 x 70 mm 4 dBi ceramic approx. 0-3 m claimed) |
| Impinj E710-based module (e.g. CM710 class) | Handheld-PDA grade, approx. US$90-180 | UART / pin connector | Up to 30 dBm adjustable, much faster multi-tag inventory, better sensitivity; higher peak current, needs solid 5 V rail |
| ThingMagic M7e Deka / Mega | Professional embedded | UART | Documented regional settings incl. Taiwan 922-928 MHz; Deka 27 dBm approx. 4.5 m, Mega 30 dBm approx. 9 m claimed; highest cost / supply effort |

**Decision (2026-12-11): v1 uses an R200-class module** in the 902-928 MHz variant,
frequency locked to 922-928 MHz, paired with the largest ceramic patch
antenna that fits the antenna head. Upgrade path: E710-based module on
the same UART + antenna interface if range / tag rate is not enough.

### R200 v1 wiring notes

- ESP32 hardware UART (e.g. Serial2, GPIO16 RX / GPIO17 TX) to R200
  TX/RX, common ground, 3.3 V logic levels.
- Power the R200 from the regulated 5 V rail, not from the ESP32
  board 3.3 V pin; add local decoupling capacitance at the module.
- Antenna: external ceramic patch via U.FL / IPEX, mounted in the
  antenna head facing forward, away from battery, phone, and metal.
- Firmware sets frequency band to 922-928 MHz on boot and starts at a
  conservative transmit power; raise power only after range testing.

## Phone holder

Reference phone: iPhone 16 Pro, 149.6 x 71.5 x 8.25 mm, 199 g
(camera bump approx. 12.25 mm thick). Holder must also fit other
phones, so it is adjustable rather than phone-specific.

- **Decision updated (2026-12-11; tilt set to 12 degrees on 2026-12-12, see dimensions.md): sled-deck phone placement following
  Yiliang's reference photo.** Phone with case lies on the top deck,
  long axis front-to-back, screen up tilted about 12 degrees toward
  the operator, centered over the grip. This supersedes the earlier
  upright portrait holder.
- Clamp range: width 65-85 mm, thickness 8-14 mm to allow a phone case.
- Mechanism: spring side clamp or screw knob with TPU / foam pads;
  bottom lip carries the phone weight, side clamps only retain it.
- Keep side buttons, camera bump, and USB-C port clear; do not press
  on the camera plateau.
- The UHF antenna head sits below / in front of the phone and must not
  be shadowed by the phone body or holder metal parts. No metal screws
  or springs in front of the antenna.
- Holder is a separate printed module on a common mounting rail, so a
  different phone only needs a reprinted holder, not a new body.

## Controller: ESP32-S3

**Decision (2026-12-11): ESP32-S3** (DevKitC-1 class board for v1, module on a
custom PCB later).

- Dual-core 240 MHz, Wi-Fi, Bluetooth 5 LE, native USB, more GPIO and
  optional PSRAM than classic ESP32. No Bluetooth Classic, which this
  project does not need.
- BLE to the phone for tag data; Wi-Fi web UI as fallback / setup.
  Note iOS Safari has no Web Bluetooth, so BLE needs a native app or
  a BLE-capable browser, while the Wi-Fi web UI works in Safari.
- Pin plan (v1): hardware UART to R200, GPIO for trigger, buzzer,
  LED, vibration motor, battery voltage ADC, charger status / I2C to
  the buck-boost charger, USB-C native port for flashing / debug.
- Keep the ESP32 antenna area clear of the UHF antenna, battery, and
  phone; orient the board so its PCB antenna faces outward / upward.

## Form-factor reference (provided by Yiliang, 2026-12-11)

Reference: commercial pistol-grip UHF sled scanner photo provided by
Yiliang. Design cues to follow:

- Large flat rectangular antenna panel at the front, facing forward,
  clearly separated from the phone holder so the phone does not shadow it.
- Ergonomic curved pistol grip with a large front trigger.
- Body / sled deck on top of the grip carrying the phone holder,
  side buttons, LED, and USB-C port.
- Phone placement follows the reference sled deck, optimized with
  adjustable side clamps, operator-end stop lip, camera/button/USB-C
  clearance, and center-of-gravity over the grip. The Bosch 12 V Max stem battery inserts
  into the grip so only a compact base cap shows at the bottom.

## Ergonomics and center of gravity

Confirmed direction (2026-12-11): follow the three-view concept, with
grip center of gravity and ergonomics as explicit requirements.

- The combined center of gravity (phone + holder + antenna head +
  body + battery) must fall close to vertically above the grip palm
  center, so the wrist does not fight a forward or backward moment
  during long inventory sessions. See the red CG marker in
  `docs/three-view.png`.
- Mass balance: the front antenna panel creates a forward moment;
  offset it by placing the phone center over / slightly behind the
  grip axis and keeping the Bosch 12 V pack low in the grip as a
  counterweight. Do not move the phone forward to clear the antenna;
  move the antenna head forward instead.
- Grip angle approx. 15-20 degrees from vertical, palm swell at the
  back, trigger reachable by the index finger without shifting grip,
  trigger force light enough for repeated pulls.
- Keep total mass low and close to the hand: light printed shell,
  no unnecessary metal in the antenna head or phone holder.
- Validate with a weighted mockup before final printing: phone with
  case, battery pack, and dummy masses for reader / antenna, held
  one-handed for several minutes; adjust deck position fore/aft until
  the device balances on the grip with a neutral wrist.
