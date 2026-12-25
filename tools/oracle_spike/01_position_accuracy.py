import ctypes, math, random, time, sys
import numpy as np
from skyfield.api import Loader
from skyfield.framelib import ecliptic_frame

import os
S = os.environ["PANCH_SCRATCH"]  # dir containing pkg/ (unpacked jpl_moshier_ephemeris_dart) and skydata/ (de440s.bsp)
base = f"{S}/pkg/libs/macos-arm64"
ctypes.CDLL(f"{base}/libcalceph.dylib")
jme = ctypes.CDLL(f"{base}/libjme.dylib")
D = ctypes.c_double; I = ctypes.c_int; P = ctypes.POINTER
jme.jme_calc.argtypes = [D, I, I, P(D), ctypes.c_char_p]
jme.jme_calc_ut.argtypes = [D, I, I, P(D), ctypes.c_char_p]
jme.jme_julian_day.argtypes = [I, I, I, D, I]; jme.jme_julian_day.restype = D
jme.jme_delta_t.argtypes = [D]; jme.jme_delta_t.restype = D
jme.jme_set_sidereal_mode.argtypes = [I, D, D]
jme.jme_get_ayanamsa_ex_ut.argtypes = [D, I, P(D), ctypes.c_char_p]
jme.jme_rise_trans.argtypes = [D, I, ctypes.c_char_p, I, I, P(D), D, D, P(D), ctypes.c_char_p]
jme.jme_calc_resolve_engine.argtypes = [D, I, P(I), P(I), ctypes.c_char_p]
err = ctypes.create_string_buffer(512)

def calc(jd_et, body, flags=0):
    r = (D * 6)()
    rc = jme.jme_calc(jd_et, body, flags, r, err)
    if rc < 0: raise RuntimeError(err.value)
    return list(r)

def calc_ut(jd_ut, body, flags=0):
    r = (D * 6)()
    rc = jme.jme_calc_ut(jd_ut, body, flags, r, err)
    if rc < 0: raise RuntimeError(err.value)
    return list(r)

load = Loader(f"{S}/skydata")
eph = load("de440s.bsp"); ts = load.timescale()
earth, sun, moon = eph["earth"], eph["sun"], eph["moon"]

def sf_lon(jd_tt, body):
    t = ts.tt_jd(jd_tt)
    lat, lon, dist = earth.at(t).observe(body).apparent().frame_latlon(ecliptic_frame) if False else earth.at(t).observe(body).apparent().ecliptic_latlon(epoch="date")
    return lon.degrees

# engine id
eid = I(); sub = I()
for b, n in ((0, "sun"), (1, "moon")):
    jme.jme_calc_resolve_engine(2461000.5, b, ctypes.byref(eid), ctypes.byref(sub), err)
    print("engine id for", n, "=", eid.value, "(1=JPL 2=Moshier 3=VSOP87+ELP82B)")

# ---------- 1. position accuracy vs JPL DE440s ----------
random.seed(1)
jd0 = jme.jme_julian_day(1900, 1, 1, 0.0, 1); jd1 = jme.jme_julian_day(2100, 1, 1, 0.0, 1)
es, em, eel, tt_t = [], [], [], []
for _ in range(1500):
    jd = random.uniform(jd0, jd1)
    s = calc(jd, 0, 1); m = calc(jd, 1, 1)
    ds = ((s[0] - sf_lon(jd, sun) + 180) % 360 - 180) * 3600
    dm = ((m[0] - sf_lon(jd, moon) + 180) % 360 - 180) * 3600
    es.append(ds); em.append(dm)
    rel = (m[3] - s[3])  # deg/day relative speed
    dele = (dm - ds)  # arcsec error in elongation
    tt_t.append(abs(dele / 3600.0 / rel) * 86400.0)  # seconds of tithi-transition timing error
def st(a, label, unit):
    a = np.abs(np.array(a)); print(f"{label:34s} mean={a.mean():8.3f} p95={np.percentile(a,95):8.3f} p99={np.percentile(a,99):8.3f} max={a.max():8.3f} {unit}")
print("\n== Position error vs JPL DE440s, 1900-2100, n=1500 ==")
st(es, "Sun apparent longitude", "arcsec"); st(em, "Moon apparent longitude", "arcsec")
st(tt_t, "Tithi/Karana transition timing", "seconds")

# ---------- 2. delta T ----------
print("\n== Delta T (s): JME vs Skyfield ==")
for y in (1950, 2000, 2026, 2050, 2100):
    jd = jme.jme_julian_day(y, 1, 1, 0.0, 1)
    t = ts.tt_jd(jd)
    print(y, "JME", round(jme.jme_delta_t(jd), 2), "Skyfield", round(float(t.delta_t), 2))

# ---------- 3. Ayanamsa variants ----------
print("\n== Ayanamsa (deg) ==")
models = {"LAHIRI": 1, "LAHIRI_ICRC": 406, "TRUE_CITRA": 383, "KRISHNAMURTI": 377, "RAMAN": 378}
jd2000 = 2451545.0; jd2026 = jme.jme_julian_day(2026, 1, 1, 0.0, 1)
for k, v in models.items():
    a = D(); b = D()
    jme.jme_get_ayanamsa_ex_ut(jd2000, v, ctypes.byref(a), err); jme.jme_get_ayanamsa_ex_ut(jd2026, v, ctypes.byref(b), err)
    print(f"{k:14s} J2000={a.value:.6f}  2026-01-01={b.value:.6f}")

