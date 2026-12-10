# Data versions

Every fully tested data package is kept here, dated, so any past version can be restored.

| Date | Programs | Tests | File | Fingerprint |
|---|---|---|---|---|
| 2026-12-10 (1:05 pm PT) | 928 shown (same data) | 79 of 80 safety checks (open: hotel near MercyOne), 28 of 28 searches, multilingual examples / 50 translated programs / need links test, six languages, data sync, all other tests | [server-package.zip](versions/2026-12-10-ml50/server-package.zip) | b15451caf465 |
| 2026-12-10 (12:45 pm PT) | 928 shown (Polk 124 + IA 395 + WI 409; WI-WC-097 Gundersen cancer center back) | 79 of 80 safety checks (open: hotel near MercyOne), 28 of 28 searches, data sync (c7 to c8), six languages, call log, best time, team, notes/alerts, push, mic, tracking, usage, phone, a11y tests | [server-package.zip](versions/2026-12-10-c8/server-package.zip) | b2d0f57cafab |
| 2026-12-10 (12:35 pm PT) | 927 shown (same data) | 79 of 80 safety checks (open: hotel near MercyOne), 28 of 28 searches, best-time / navigator-matched / team-activity test, six-language test, all other tests | [server-package.zip](versions/2026-12-10-besttime/server-package.zip) | 627a59c57b46 |
| 2026-12-10 (12:25 pm PT) | 927 shown (same data) | 79 of 80 safety checks (open: hotel near MercyOne), 28 of 28 searches, six-language test, what's new / invite / call log, team, notes/alerts, push, mic, lang, tracking, usage, a11y tests | [server-package.zip](versions/2026-12-10-languages/server-package.zip) | 975c04a07f25 |
| 2026-12-10 (12:00 pm PT) | 927 shown (same data) | 79 of 80 safety checks (open: hotel near MercyOne), 28 of 28 searches, what's new / invite link / call log, team, notes/alerts, ideas, push, mic, lang, tracking, usage, a11y tests | [server-package.zip](versions/2026-12-10-calls/server-package.zip) | 63eb6f5dd932 |
| 2026-12-10 (11:15 am PT) | 927 shown (same data) | 79 of 80 safety checks (open: hotel near MercyOne), 28 of 28 searches, team, notes/alerts, ideas, push, mic, lang, tracking, usage, a11y tests | [server-package.zip](versions/2026-12-10-navigators/server-package.zip) | d674fe52c307 |
| 2026-12-10 (10:55 am PT) | 927 shown (same data) | 79 of 80 safety checks (open: hotel near MercyOne), 28 of 28 searches, team notes (encrypted), call helper, partner report, notes/alerts, push, mic, delta, tracking, usage, phone tests | [server-package.zip](versions/2026-12-10-teams/server-package.zip) | c89bf982044b |
| 2026-12-10 (10:35 am PT) | 927 shown (same data) | 79 of 80 safety checks (open: hotel near MercyOne), 28 of 28 searches, push/comments/usefulness/program-alert server test, notes+alerts, mic, delta, tracking, usage, phone tests; most-useful ordering, navigator digest, partner alert requests | [server-package.zip](versions/2026-12-10-partner-alerts/server-package.zip) | 2a0b8a3d60e0 |
| 2026-12-10 (10:15 am PT) | 927 shown (Polk 124 + IA 395 + WI 408) | 79 of 80 safety checks (open: hotel near MercyOne, PC085 hidden until MercyOne's page lists hotels), 28 of 28 searches, notes/sharing/alerts, push sender, delta sync, mic, app ZIP, tracking, usage, phone tests | [server-package.zip](versions/2026-12-10-notes-alerts/server-package.zip) | abab16d7eb13 |
| 2026-12-10 (9:48 am PT) | 926 shown (same data) | 80 of 80 safety checks, 28 of 28 searches, mic, delta data sync, app home ZIP and doctor-visit list, tracking, usage, health-system and phone tests; website and apps download only changed listings (data-version.json + data-changes.json) | [server-package.zip](versions/2026-12-10-delta/server-package.zip) | b6a5cdbd17b1 |
| 2026-12-10 (9:25 am PT) | 926 shown (same data) | 80 of 80 safety checks, 28 of 28 searches, voice input (mic) test, live data sync test, tracking, usage, health-system and phone tests; mic on every copy; web page and apps fetch newer listings from /finder-data.json | [server-package.zip](versions/2026-12-10-mic-sync/server-package.zip) | a1881c28c7ed |
| 2026-12-09 (1:40 pm PT) | 926 shown (same data) | 80 of 80 safety checks, 28 of 28 searches, tracking (returning people, 30-minute visits, no-storage browsers), usage, health-system and phone tests; usage dashboard headline with new vs returning people, retention by week, search success by need | [server-package.zip](versions/2026-12-09-usage/server-package.zip) | a004a0155e3f |
| 2026-12-09 | 909 shown (123 Polk + 395 Iowa county/state + 391 Wisconsin) | 77 of 77 safety checks, 28 of 28 searches; opens on ZIP 54601 (La Crosse) for the Gundersen demo | [server-package.zip](versions/2026-12-09/server-package.zip) | c1d63d28bd71 |
| 2026-12-08 | 123 shown (123 total) | 69 of 69 safety checks, 26 of 26 searches; public finder published 12:39 pm CT | [server-package.zip](versions/2026-12-08/server-package.zip) | c0bdb77728d0 |
| 2026-12-07 | 122 shown (122 total) | 68 of 68 safety checks, 26 of 26 searches; public finder published 7 pm | [server-package.zip](versions/2026-12-07/server-package.zip) | 399829a45dfd |
| 2026-12-06 | 117 shown (118 total) | 58 of 60 data checks, 25 of 25 scenarios | [server-package.zip](versions/2026-12-06/server-package.zip) | bd6a37ed313c |

2026-12-08 (5:40 pm CT): browser tab title changed from "Polk Cancer Resource Finder" to "Cancer Resource Finder" for the La Crosse demo; data and tests unchanged.

2026-12-08 (1:45 pm CT): added Polk County program needs page at /gaps.html and /gaps.json; finder and data unchanged.

To restore a version, point the server's SOURCE file at that version's raw link and run rh-refresh.
