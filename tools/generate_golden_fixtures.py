#!/usr/bin/env python3
"""
Spike 0 Golden Reference Fixture Generator (Dev-Time Only — Never Shipped).

Generates deterministic ground-truth CSV fixtures from unmodified NASA JPL
DE440s evaluated via Skyfield (IAU 2006/2000A reductions).

Outputs:
  - assets/ephemeris/de440s.bsp (gitignored 32.7 MB binary)
  - assets/ephemeris/de440s.sha256
  - test/fixtures/golden_positions.csv  (Gate G1: 2,000 instants 1900-2100 + edges)
  - test/fixtures/golden_events.csv     (Gate G2: 200 syzygies + 24 Sankramanas + Ugadi 2026)
  - test/fixtures/golden_horizon.csv    (Gate G3: 7 cities x 40 dates Sun & Moon rise/set)
"""

from __future__ import annotations

import csv
import hashlib
import math
import os
import random
from datetime import datetime, timedelta, timezone
from pathlib import Path

import numpy as np
from skyfield import almanac
from skyfield.api import Loader, wgs84
from skyfield.nutationlib import iau2000a_radians
from skyfield.earthlib import sidereal_time

ROOT = Path(__file__).resolve().parent.parent
EPH_DIR = ROOT / "assets" / "ephemeris"
FIXTURES_DIR = ROOT / "test" / "fixtures"
EPH_DIR.mkdir(parents=True, exist_ok=True)
FIXTURES_DIR.mkdir(parents=True, exist_ok=True)


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def lahiri_mean_ayanamsa_deg(jd_tt: float) -> float:
    """
    Canonical Lahiri (Chitrapaksha) mean ayanamsa specification (IAU 2006 precession).
    Anchor: Rashtriya Panchang / Indian Astronomical Ephemeris / Swiss Ephemeris SE_SIDM_LAHIRI
    at J2000.0 (JD 2451545.0 TT) = 23° 51' 25.5324" = 23.857092333333333°
    using IAU 2006 general precession in longitude p_A(T):
      p_A(T) = 5028.796195*T + 1.1054348*T^2 + 0.00007964*T^3 - 0.000023857*T^4 - 0.0000000383*T^5  (arcsec)
    """
    t = (jd_tt - 2451545.0) / 36525.0
    p_arcsec = (
        5028.796195 * t
        + 1.1054348 * (t**2)
        + 0.00007964 * (t**3)
        - 0.000023857 * (t**4)
        - 0.0000000383 * (t**5)
    )
    return 23.857092333333333 + p_arcsec / 3600.0


def bisect_root(fn, a: float, b: float, iters: int = 64) -> float:
    fa = fn(a)
    for _ in range(iters):
        m = 0.5 * (a + b)
        fm = fn(m)
        if (fa < 0.0) == (fm < 0.0):
            a, fa = m, fm
        else:
            b = m
    return 0.5 * (a + b)


def wrap_signed_180(deg: float) -> float:
    return ((deg + 180.0) % 360.0) - 180.0


def main() -> None:
    print("Loading NASA JPL DE440s via Skyfield...")
    load = Loader(str(EPH_DIR))
    eph = load("de440s.bsp")
    ts = load.timescale()

    bsp_path = EPH_DIR / "de440s.bsp"
    digest = sha256_file(bsp_path)
    size_bytes = bsp_path.stat().st_size
    (EPH_DIR / "de440s.sha256").write_text(f"{digest}  de440s.bsp\n", encoding="utf-8")
    print(f"de440s.bsp: {size_bytes:,} bytes, SHA-256 = {digest}")

    earth = eph["earth"]
    sun = eph["sun"]
    moon = eph["moon"]

    # ------------------------------------------------------------------
    # GATE G1: 2,000 random instants (1900-2100) + DE440s boundary edges
    # ------------------------------------------------------------------
    print("Generating Gate G1: test/fixtures/golden_positions.csv ...")
    rng = random.Random(20260319)
    jd_1900 = ts.tt(1900, 1, 1, 0, 0, 0).tt
    jd_2100 = ts.tt(2100, 1, 1, 0, 0, 0).tt

    sample_jds = [
        ts.tt(1850, 1, 1, 0, 0, 0).tt,
        ts.tt(1900, 1, 1, 0, 0, 0).tt,
        ts.tt(1947, 8, 15, 0, 0, 0).tt,
        ts.tt(1982, 12, 15, 12, 0, 0).tt,
        ts.tt(2000, 1, 1, 12, 0, 0).tt,
        ts.tt(2026, 1, 14, 9, 35, 0).tt,
        ts.tt(2026, 3, 19, 1, 23, 28).tt,
        ts.tt(2026, 5, 17, 0, 30, 0).tt,
        ts.tt(2100, 1, 1, 0, 0, 0).tt,
        ts.tt(2149, 12, 31, 0, 0, 0).tt,
    ]
    sample_jds.extend(rng.uniform(jd_1900, jd_2100) for _ in range(1990))
    sample_jds.sort()

    t_arr = ts.tt_jd(sample_jds)
    e_at = earth.at(t_arr)
    sun_app = e_at.observe(sun).apparent()
    moon_app = e_at.observe(moon).apparent()

    s_lat, s_lon, s_dist = sun_app.ecliptic_latlon(epoch="date")
    m_lat, m_lon, m_dist = moon_app.ecliptic_latlon(epoch="date")
    s_ra, s_dec, _ = sun_app.radec(epoch="date")
    m_ra, m_dec, _ = moon_app.radec(epoch="date")

    dpsi_rad, deps_rad = iau2000a_radians(t_arr)
    dpsi_arcsec = np.degrees(dpsi_rad) * 3600.0
    deps_arcsec = np.degrees(deps_rad) * 3600.0
    gast_deg = t_arr.gast * 15.0
    delta_t_arr = t_arr.delta_t

    pos_path = FIXTURES_DIR / "golden_positions.csv"
    with pos_path.open("w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow([
            "jd_tt",
            "jd_ut1",
            "delta_t_s",
            "sun_lon_deg",
            "sun_lat_deg",
            "sun_dist_km",
            "sun_ra_deg",
            "sun_dec_deg",
            "moon_lon_deg",
            "moon_lat_deg",
            "moon_dist_km",
            "moon_ra_deg",
            "moon_dec_deg",
            "dpsi_arcsec",
            "deps_arcsec",
            "gast_deg",
        ])
        for i in range(len(sample_jds)):
            w.writerow([
                f"{sample_jds[i]:.10f}",
                f"{float(t_arr.ut1[i]):.10f}",
                f"{float(delta_t_arr[i]):.6f}",
                f"{float(s_lon.degrees[i]):.10f}",
                f"{float(s_lat.degrees[i]):.10f}",
                f"{float(s_dist.km[i]):.4f}",
                f"{float(s_ra.hours[i] * 15.0):.10f}",
                f"{float(s_dec.degrees[i]):.10f}",
                f"{float(m_lon.degrees[i]):.10f}",
                f"{float(m_lat.degrees[i]):.10f}",
                f"{float(m_dist.km[i]):.4f}",
                f"{float(m_ra.hours[i] * 15.0):.10f}",
                f"{float(m_dec.degrees[i]):.10f}",
                f"{float(dpsi_arcsec[i]):.6f}",
                f"{float(deps_arcsec[i]):.6f}",
                f"{float(gast_deg[i]):.10f}",
            ])
    print(f"Wrote {len(sample_jds)} rows to {pos_path.relative_to(ROOT)}")

    # ------------------------------------------------------------------
    # GATE G2: 200 New/Full Moons + 24 Sankramanas (Lahiri Mean & True)
    #          + Ugadi 2026 Pratipada end
    # ------------------------------------------------------------------
    print("Generating Gate G2: test/fixtures/golden_events.csv ...")
    events: list[tuple[str, str, str, float, str]] = []

    # 200 syzygies (New Moon=0, Full Moon=2) from 2020-01-01 onward (~8.1 years)
    t_start = ts.utc(2020, 1, 1)
    t_end = ts.utc(2028, 6, 1)
    t_ph, y_ph = almanac.find_discrete(t_start, t_end, almanac.moon_phases(eph))
    syzygy_count = 0
    for tt, yy in zip(t_ph, y_ph):
        if yy in (0, 2):
            kind = "NEW_MOON" if yy == 0 else "FULL_MOON"
            events.append((kind, "NONE", "0" if yy == 0 else "180", float(tt.tt), tt.utc_iso()))
            syzygy_count += 1
            if syzygy_count >= 200:
                break

    # Ugadi 2026 Pratipada end (elongation = 12 deg)
    def elong_minus(jd_tt: float, target_deg: float) -> float:
        t = ts.tt_jd(jd_tt)
        e = earth.at(t)
        sl = e.observe(sun).apparent().ecliptic_latlon(epoch="date")[1].degrees
        ml = e.observe(moon).apparent().ecliptic_latlon(epoch="date")[1].degrees
        return wrap_signed_180((ml - sl) % 360.0 - target_deg)

    ugadi_nm_tt = bisect_root(lambda j: elong_minus(j, 0.0), ts.utc(2026, 3, 18, 12).tt, ts.utc(2026, 3, 19, 12).tt)
    ugadi_p1_end_tt = bisect_root(lambda j: elong_minus(j, 12.0), ugadi_nm_tt + 0.5, ugadi_nm_tt + 1.3)
    events.append(("TITHI_END", "NONE", "12", ugadi_p1_end_tt, ts.tt_jd(ugadi_p1_end_tt).utc_iso()))

    # 24 Solar Sankramanas across 2025-2027 (both LAHIRI_MEAN and LAHIRI_TRUE)
    def sun_sidereal_residual(jd_tt: float, target_deg: float, use_true: bool) -> float:
        t = ts.tt_jd(jd_tt)
        sl = earth.at(t).observe(sun).apparent().ecliptic_latlon(epoch="date")[1].degrees
        ayan = lahiri_mean_ayanamsa_deg(jd_tt)
        if use_true:
            dpsi_r, _ = iau2000a_radians(t)
            ayan += math.degrees(float(dpsi_r))
        return wrap_signed_180((sl - ayan) % 360.0 - target_deg)

    # Scan every 5 days from 2025-01-01 to 2027-02-01 for all 12 Rashis * 2 years = 24 Sankramanas per spec
    for spec_name, use_true in (("LAHIRI_MEAN", False), ("LAHIRI_TRUE", True)):
        scan_jds = np.arange(ts.utc(2025, 1, 1).tt, ts.utc(2027, 2, 1).tt, 5.0)
        found = 0
        for target_rashi in range(12):
            target_deg = target_rashi * 30.0
            prev_j = float(scan_jds[0])
            prev_v = sun_sidereal_residual(prev_j, target_deg, use_true)
            for cur_j in scan_jds[1:]:
                cur_j = float(cur_j)
                cur_v = sun_sidereal_residual(cur_j, target_deg, use_true)
                if prev_v <= 0.0 < cur_v and abs(cur_v - prev_v) < 180.0:
                    root_tt = bisect_root(
                        lambda j, td=target_deg, ut=use_true: sun_sidereal_residual(j, td, ut),
                        prev_j,
                        cur_j,
                    )
                    events.append((
                        "SANKRAMANA",
                        spec_name,
                        str(target_rashi + 1),
                        root_tt,
                        ts.tt_jd(root_tt).utc_iso(),
                    ))
                    found += 1
                prev_j, prev_v = cur_j, cur_v
        print(f"  Solved {found} Sankramanas for {spec_name}")

    # Sort Sankramanas chronologically after syzygies
    ev_path = FIXTURES_DIR / "golden_events.csv"
    with ev_path.open("w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["kind", "ayanamsa_spec", "target_value", "jd_tt", "utc_iso"])
        for row in events:
            w.writerow([row[0], row[1], row[2], f"{row[3]:.10f}", row[4]])
    print(f"Wrote {len(events)} rows to {ev_path.relative_to(ROOT)}")

    # Print exact JPL DE440s Ugadi 2026 & Makara Sankramana 2026 diagnostics
    ist = timezone(timedelta(hours=5, minutes=30))
    print("  JPL DE440s Ugadi 2026 New Moon:", ts.tt_jd(ugadi_nm_tt).utc_datetime().astimezone(ist).strftime("%Y-%m-%d %H:%M:%S IST"))
    print("  JPL DE440s Ugadi 2026 Pratipada End:", ts.tt_jd(ugadi_p1_end_tt).utc_datetime().astimezone(ist).strftime("%Y-%m-%d %H:%M:%S IST"))
    for row in events:
        if row[0] == "SANKRAMANA" and row[2] == "10" and row[4].startswith("2026-01"):
            dt_ist = ts.tt_jd(row[3]).utc_datetime().astimezone(ist).strftime("%Y-%m-%d %H:%M:%S IST")
            print(f"  JPL DE440s Makara Sankramana 2026 ({row[1]}): {dt_ist}")

    # ------------------------------------------------------------------
    # GATE G3: Horizon Events — 5 Indian cities + 2 Diaspora x 40 dates
    # ------------------------------------------------------------------
    print("Generating Gate G3: test/fixtures/golden_horizon.csv ...")
    cities = [
        ("Hyderabad", 17.3850, 78.4867, 5.5),
        ("Vijayawada", 16.5062, 80.6480, 5.5),
        ("Visakhapatnam", 17.6868, 83.2185, 5.5),
        ("Chennai", 13.0827, 80.2707, 5.5),
        ("Bengaluru", 12.9716, 77.5946, 5.5),
        ("Dallas", 32.7767, -96.7970, -6.0),
        ("London", 51.5074, -0.1278, 0.0),
    ]
    # 40 dates spanning 2026 solstices, equinoxes, Ugadi, Adhika Jyeshtha, leap 2024-02-29, 1950, 2050
    base_dates = [
        datetime(2026, 1, 14),
        datetime(2026, 1, 15),
        datetime(2026, 3, 19),
        datetime(2026, 3, 20),
        datetime(2026, 3, 21),
        datetime(2026, 5, 17),
        datetime(2026, 6, 15),
        datetime(2026, 6, 21),
        datetime(2026, 9, 22),
        datetime(2026, 12, 21),
        datetime(2024, 2, 29),
        datetime(1950, 6, 15),
        datetime(2050, 6, 15),
    ]
    # Add 27 consecutive days in March/April 2026 (guaranteed to hit skipped moonrise/moonset days!)
    for d in range(27):
        dt = datetime(2026, 3, 22) + timedelta(days=d)
        if dt not in base_dates:
            base_dates.append(dt)
    base_dates = sorted(base_dates)[:40]

    # Solar conventions tested against Skyfield's fixed horizon_degrees AND exact body radius
    # Note: almanac.find_risings / find_settings uses exact dynamic angular radius + 34' refraction!
    hz_path = FIXTURES_DIR / "golden_horizon.csv"
    hz_rows = 0
    with hz_path.open("w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow([
            "city",
            "lat_deg",
            "lon_deg",
            "tz_offset_h",
            "civil_date",
            "sun_rise_upper_std_jd_ut1",
            "sun_set_upper_std_jd_ut1",
            "sun_rise_center_refr_jd_ut1",
            "sun_set_center_refr_jd_ut1",
            "sun_rise_center_geom_jd_ut1",
            "sun_set_center_geom_jd_ut1",
            "moon_rise_jd_ut1",
            "moon_set_jd_ut1",
        ])

        def first_event(t_arr_ev, y_arr_ev, target_y: int) -> str:
            for tt, yy in zip(t_arr_ev, y_arr_ev):
                if int(yy) == target_y:
                    return f"{float(tt.ut1):.10f}"
            return ""

        for city, lat, lon, tz_off in cities:
            loc = wgs84.latlon(lat, lon, elevation_m=0.0)
            obs = earth + loc
            for d in base_dates:
                # Local civil midnight [00:00, 24:00) in fixed tz_offset_h
                utc_start = datetime(d.year, d.month, d.day, tzinfo=timezone.utc) - timedelta(hours=tz_off)
                utc_end = utc_start + timedelta(days=1)
                t0 = ts.from_datetime(utc_start)
                t1 = ts.from_datetime(utc_end)

                # Sun: 1. Upper limb std (-0°50' = -0.8333333333°), 2. Center refracted (-34' = -0.5666666667°), 3. Center geom (0.0°)
                f_sr_u = almanac.risings_and_settings(eph, sun, loc, horizon_degrees=-0.8333333333)
                t_u, y_u = almanac.find_discrete(t0, t1, f_sr_u)

                f_sr_cr = almanac.risings_and_settings(eph, sun, loc, horizon_degrees=-34.0 / 60.0)
                t_cr, y_cr = almanac.find_discrete(t0, t1, f_sr_cr)

                f_sr_cg = almanac.risings_and_settings(eph, sun, loc, horizon_degrees=0.0)
                t_cg, y_cg = almanac.find_discrete(t0, t1, f_sr_cg)

                # Moon: topocentric upper limb with standard 34' refraction & exact dynamic lunar radius (horizon_degrees=None)
                t_mr, y_mr = almanac.find_risings(obs, moon, t0, t1)
                t_ms, y_ms = almanac.find_settings(obs, moon, t0, t1)

                mr_str = f"{float(t_mr[0].ut1):.10f}" if len(t_mr) > 0 and y_mr[0] else ""
                ms_str = f"{float(t_ms[0].ut1):.10f}" if len(t_ms) > 0 and y_ms[0] else ""

                w.writerow([
                    city,
                    f"{lat:.4f}",
                    f"{lon:.4f}",
                    f"{tz_off:.2f}",
                    d.strftime("%Y-%m-%d"),
                    first_event(t_u, y_u, 1),
                    first_event(t_u, y_u, 0),
                    first_event(t_cr, y_cr, 1),
                    first_event(t_cr, y_cr, 0),
                    first_event(t_cg, y_cg, 1),
                    first_event(t_cg, y_cg, 0),
                    mr_str,
                    ms_str,
                ])
                hz_rows += 1
    print(f"Wrote {hz_rows} rows to {hz_path.relative_to(ROOT)}")
    print("Golden fixture generation complete.")


if __name__ == "__main__":
    main()
