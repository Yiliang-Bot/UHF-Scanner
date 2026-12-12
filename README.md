# UHF-Scanner

A pistol-grip handheld UHF RFID scanner for long-range inventory counting.

The scanner combines:

- **ESP32-S3** controller board (BLE + Wi-Fi web UI, so iPhone needs no app)
- **UHF RFID reader module** (R200 class, EPC Gen2 / ISO 18000-6C, 902-928 MHz variant firmware-locked to Taiwan's 922-928 MHz band)
- **Forward-facing antenna panel**, separate from and unobstructed by the phone
- **Flat top-deck phone mount** for a cased iPhone or other phone, screen up and tilted toward the operator, centered over the grip for ergonomics — the phone is the display and management terminal
- **3D-printed pistol-grip enclosure** — phone holder, antenna head, body, and grip are separate printable modules
- **Swappable Bosch 12 V Max 3.0 Ah power-tool battery** in the grip as the main power source
- **USB Type-C charging input with buck-boost power conversion** — USB-C 5 V / 12 V-class input powers the scanner and charges the battery in parallel through a proper charger / power-path stage, so it can scan while charging

## How it works

```text
UHF tags  --860-960 MHz-->  Antenna + UHF reader module
                                      |
                                   UART
                                      |
                                   ESP32
                                 /        \
                         BLE / Wi-Fi      Trigger, buzzer, LED
                               |
                            Phone app / web UI
                               |
                    Inventory list, search, export CSV
```

1. Hold the grip and pull the trigger.
2. The UHF reader inventories many tags at once from a distance.
3. The ESP32 deduplicates EPCs, adds RSSI and timestamp, and sends them to the phone.
4. The phone shows the count, lets the user search / check items, and exports the result for management.

## Why UHF, not NFC

- NFC is 13.56 MHz, a few centimetres, one tag at a time, and phones can already read it.
- UHF RFID is 860-960 MHz, metres of range, many tags at once, and phones cannot read it — that is why a dedicated pistol-grip scanner makes sense.

## Repository layout

```text
docs/       Design notes, BOM, power and safety notes
firmware/   ESP32 firmware (reader control, BLE/Wi-Fi, trigger, buzzer)
enclosure/  Parametric 3D-printed enclosure (SolidCraft / STEP / STL)
app/        Phone management UI (web UI first, native app later)
```

## Status

Concept / design phase. Reader type confirmed: **UHF long-range inventory**.
Still to confirm before ordering parts or printing the grip:

- [x] Battery: Bosch 12 V Max 3.0 Ah Li-ion, swappable in the grip
- [x] Reader: R200 module, 902-928 MHz variant locked to Taiwan 922-928 MHz
- [x] Controller: ESP32-S3, BLE + Wi-Fi web UI
- [x] Phone holder: sled-deck mount following reference form, adjustable, fits phone with case
- [x] USB-C charging input, buck-boost charger / power path, scan while charging
- [ ] Measure actual battery pack latch / contacts before printing the grip
- [ ] Antenna size / gain and read-range test
- [ ] Management use case: warehouse inventory, asset tracking, retail stock, other

## Safety

Power-tool batteries can deliver very high current. The grip must include
correct polarity, a fuse, a buck-boost charger / power-path stage rated for the
battery voltage,
low-voltage cutoff, and mechanical retention so the pack cannot short or
fall out. Never connect a power-tool pack directly to the ESP32 or reader.
