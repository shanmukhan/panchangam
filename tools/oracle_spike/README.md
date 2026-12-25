# tools/oracle_spike — evidence for `docs/DESIGN_REVIEW.md`

Dev-time scripts that measured the Phase 1 engine claims against an independent oracle
(NASA JPL DE440s via Skyfield). **Nothing here ships in the app** and no Python is used at runtime.

| Script | Question | Raw output |
|---|---|---|
| `01_position_accuracy.py` | Sun/Moon error of the default (Moshier) engine vs DE440s, ΔT, ayanamsa variants | `results_01_position_accuracy.txt` |
| `02_conventions_and_events.py` | Sun error source, new moon/Ugadi 2026, Makara Sankramana per ayanamsa, sunrise conventions, call cost | `results_02_conventions_and_events.txt` |
| `03_jpl_mode.py` | Same library in JPL-kernel mode: accuracy & speed | `results_03_jpl_mode.txt` |
| `04_mean_vs_true_ayanamsa.py` | Does the engine use mean or true ayanamsa; effect on Sankramana | `results_04_mean_vs_true_ayanamsa.txt` |

## Reproduce
```bash
python3 -m venv venv && venv/bin/pip install skyfield numpy
# scratch dir must contain:
#   pkg/      unpacked jpl_moshier_ephemeris_dart 2.1.0 (pub.dev archive)
#   skydata/  de440s.bsp  (Skyfield downloads it on first run)
export PANCH_SCRATCH=/path/to/scratch
venv/bin/python 01_position_accuracy.py
```
Binary path in the scripts is `macos-arm64`; change `base` for other hosts.

## Known limits of this evidence
* Reference "published" values quoted in the scripts came from web-search summaries, not from fetching the almanacs; they are marked *unverified*.
* Sun error of the Moshier engine (`mean ≈ 0.07″, std ≈ 4.63″, max ≈ 7.1″`, vanishing at New Moon and absent in JPL mode) is consistent with an omitted Earth-to-EMB lunar reflex (`~6.44″ sin Δλ`); the common `≈ 0.15″` offset seen in JPL mode is a reduction-model difference to be explained in Spike 0.
* `01_position_accuracy.py` had the `engine id` print block added after `results_01_position_accuracy.txt` was captured; do not treat `results_01` as a verbatim stdout capture of the current script.
* `02_conventions_and_events.py` computed 2026 Makara Sankramana (`15:02:50 IST`) using default Moshier mode (`calc(jd, 0, 0)`) and mean ayanamsa (`jme_get_ayanamsa_ex_ut`), and printed Skyfield sunrise times using host-local `.astimezone()`. Spike 0 must use a clean, self-contained Skyfield/DE440s golden-fixture generator with explicit timezones and pinned `tools/requirements.txt`.
