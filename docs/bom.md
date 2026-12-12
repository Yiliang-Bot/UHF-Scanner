# Draft BOM

Battery confirmed: Bosch 12 V Max 3.0 Ah. Reader confirmed: R200, 902-928 MHz variant only (not EU 865-868 MHz). Measure the actual pack before printing the grip.

| # | Item | Qty | Notes |
| --- | --- | --- | --- |
| 1 | ESP32-S3 dev board (DevKitC-1 class) | 1 | BLE 5 + Wi-Fi + native USB |
| 2 | UHF RFID reader module, R200 class, UART | 1 | EPC Gen2, band-matched variant |
| 3 | UHF antenna, ceramic patch or panel | 1 | Gain / size TBD |
| 4 | UHF EPC Gen2 tags / labels | 20+ | For testing, various types |
| 5 | Buck-boost charger / power-path IC, BQ25730 class | 1 | 1-5 cell, wide input, USB-C PD sink, power path |
| 6 | USB-C PD controller + USB-C receptacle | 1 set | PD sink, negotiate 5 V / higher input |
| 7 | Fuse + holder, power switch | 1 set | Sized for reader + ESP32 + buzzer + charging |
| 8 | Trigger switch, buzzer, LED, vibration motor | 1 set | Feedback |
| 9 | Bosch 12 V Max 3.0 Ah battery + matching socket / contacts | 1+ | 3S Li-ion, 10.8 V nominal / 12.6 V full, approx. 47 x 50 x 86 mm |
| 10 | Temperature sensor for battery pack | 1 | Required before enabling USB-C charging |
| 11 | Screws, heat-set inserts, wires, connectors | 1 set | M3 inserts for printed enclosure |
| 12 | PETG / ASA filament | 1 spool | Enclosure |
