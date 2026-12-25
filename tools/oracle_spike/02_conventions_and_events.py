import ctypes, random, time
import numpy as np
from skyfield.api import Loader
from skyfield import almanac
from skyfield.framelib import ecliptic_frame
exec(open("01_position_accuracy.py").read().split("# ---------- 1.")[0])   # reuse bindings, calc(), sf_lon, etc.

IST = 5.5/24
def ut_to_tt(jd_ut): return jd_ut + jme.jme_delta_t(jd_ut)/86400.0   # jme_delta_t returns SECONDS
def fmt(jd_ut):
    t = ts.tt_jd(jd_ut + 0.0)  # treat as UT1-ish JD for printing only
    dt = ts.ut1_jd(jd_ut).utc_datetime()
    from datetime import timedelta
    d = dt + timedelta(hours=5.5)
    return d.strftime("%Y-%m-%d %H:%M:%S IST")
def bisect(f, a, b, it=60):
    fa = f(a)
    for _ in range(it):
        m = (a+b)/2; fm = f(m)
        if (fa < 0) == (fm < 0): a, fa = m, fm
        else: b = m
    return (a+b)/2

# --- A. where does the Sun's few-arcsec difference come from? ---
random.seed(2)
jd0 = jme.jme_julian_day(1900,1,1,0.0,1); jd1 = jme.jme_julian_day(2100,1,1,0.0,1)
pts = [random.uniform(jd0, jd1) for _ in range(300)]
def sf_variant(jd, kind):
    t = ts.tt_jd(jd)
    if kind == "apparent": o = earth.at(t).observe(sun).apparent()
    elif kind == "astrometric": o = earth.at(t).observe(sun)
    else: o = (sun - earth).at(t)
    return o.ecliptic_latlon(epoch="date")[1].degrees
print("== Sun: JME flag variant vs Skyfield variant (signed mean / std, arcsec) ==")
for jf, jn in ((0, "default"), (64, "TRUE_POSITION"), (1024|2048, "NO_ABERR|NO_DEFL")):
    for kind in ("apparent", "astrometric", "geometric"):
        e = np.array([((calc(jd, 0, jf)[0] - sf_variant(jd, kind) + 180) % 360 - 180)*3600 for jd in pts])
        print(f"JME {jn:18s} vs SF {kind:12s} mean={e.mean():8.3f} std={e.std():6.3f} max|e|={abs(e).max():7.3f}")
e = np.array([((calc(jd, 0, 0)[0] - sf_variant(jd, 'apparent') + 180) % 360 - 180)*3600 for jd in pts])
yrs = np.array([(jd-2451545.0)/365.25+2000 for jd in pts]); o = np.argsort(yrs)
print("default-vs-apparent by era (mean arcsec):", {int(a):round(float(e[(yrs>=a)&(yrs<a+50)].mean()),2) for a in (1900,1950,2000,2050)})

# --- B. new moon & Ugadi 2026, correct time scales ---
print("\n== New moon near 2026-03-19 ==")
def elong(fn):
    def f(jd_ut):
        jd = ut_to_tt(jd_ut); return ((fn(jd, 1) - fn(jd, 0) + 180) % 360) - 180
    return f
fj = elong(lambda jd, b: calc(jd, b, 0)[0]); fs = elong(lambda jd, b: sf_lon(jd, sun if b == 0 else moon))
a = jme.jme_julian_day(2026,3,18,12.0,1); b = jme.jme_julian_day(2026,3,19,12.0,1)
nj = bisect(fj, a, b); ns = bisect(fs, a, b)
print("JME  new moon:", fmt(nj)); print("JPL  new moon:", fmt(ns), " JME-JPL =", round((nj-ns)*86400,1), "s")
e12j = lambda u: ((calc(ut_to_tt(u),1)[0]-calc(ut_to_tt(u),0)[0]) % 360) - 12
e12s = lambda u: ((sf_lon(ut_to_tt(u),moon)-sf_lon(ut_to_tt(u),sun)) % 360) - 12
print("Pratipada end JME:", fmt(bisect(e12j, nj, nj+1.3)), " JPL:", fmt(bisect(e12s, ns, ns+1.3)))
print("Published (Drik via web search, NOT verified by me): start 06:52, end 04:52 next day")

# --- C. Sankramana 2026: no global state, sidereal = tropical - ayanamsa(t) ---
print("\n== Makara Sankramana 2026 (sidereal Sun = 270) ==")
models = {"LAHIRI":1, "LAHIRI_ICRC":406, "TRUE_CITRA":383, "KRISHNAMURTI":377}
res = {}
for k, v in models.items():
    def f(u, v=v):
        jd = ut_to_tt(u); ay = D()
        jme.jme_get_ayanamsa_ex_ut(u, v, ctypes.byref(ay), err)
        return ((calc(jd, 0, 0)[0] - ay.value - 270 + 180) % 360) - 180
    r = bisect(f, jme.jme_julian_day(2026,1,13,0.0,1), jme.jme_julian_day(2026,1,16,0.0,1)); res[k] = r
    print(f"{k:14s} {fmt(r)}")
print("spread across ayanamsa variants:", round((max(res.values())-min(res.values()))*1440,2), "min")
print("Published (web search, unverified): Sankramana ~15:04-15:13 IST on Jan 14")
print("Sensitivity: 1 arcsec of ayanamsa error =", round(86400/3548.0,1), "s of Sankramana time;  1 arcsec of Sun error =", round(86400/3548.0,1), "s")

# --- D. sunrise conventions vs Skyfield ---
print("\n== Hyderabad 2026-03-19 sunrise/sunset ==")
from skyfield.api import wgs84
loc = wgs84.latlon(17.3850, 78.4867, elevation_m=0)
t0 = ts.utc(2026,3,18,18,30); t1 = ts.utc(2026,3,19,18,30)
for name, h in (("upper limb (-0.8333)", -0.8333), ("center refracted (-0.5667)", -0.5667), ("center geometric (0.0)", 0.0)):
    f = almanac.risings_and_settings(eph, sun, loc, horizon_degrees=h)
    t, y = almanac.find_discrete(t0, t1, f)
    print(f"Skyfield {name:28s}", [ (('rise' if yy else 'set'), tt.utc_datetime().astimezone().strftime('%H:%M:%S') ) for tt,yy in zip(t,y)] , "(host local tz printed)")
RISE, SET = 1, 2
start = jme.jme_julian_day(2026,3,18,18.5,1)
def rs(flags, elev, rsmi=RISE, pr=1013.25, tp=15.0):
    geo = (D*3)(78.4867, 17.3850, elev); t = (D*10)()
    rc = jme.jme_rise_trans(start, 0, None, 0, rsmi|flags, geo, pr, tp, t, err)
    return t[0] if rc >= 0 else ("ERR:"+err.value.decode())
for nm, fl, el, pr in (("flags=0", 0, 0.0, 1013.25), ("DISC_CENTER(256)", 256, 0.0, 1013.25), ("DISC_BOTTOM(2048)", 2048, 0.0, 1013.25), ("FIXED_DISC(1024)", 1024, 0.0, 1013.25),
                       ("NO_REFRACTION(8192)", 8192, 0.0, 1013.25), ("CENTER|NO_REFR", 256|8192, 0.0, 1013.25), ("HINDU_RISING(4096)", 4096, 0.0, 1013.25),
                       ("flags=0 elev=542", 0, 542.0, 1013.25), ("flags=0 pressure=0", 0, 0.0, 0.0)):
    r = rs(fl, el, RISE, pr); print(f"JME {nm:22s}", fmt(r) if not isinstance(r, str) else r)

# --- E. cost per call ---
print("\n== raw call cost (ctypes) ==")
for fl, nm in ((0, "no speed"), (1, "with speed"), (512|1, "sidereal+speed")):
    t0 = time.perf_counter(); n = 5000
    for i in range(n): calc(2461000.5+i*0.013, 1, fl)
    print(f"moon flags={nm:16s} {(time.perf_counter()-t0)/n*1e6:7.1f} us")
t0 = time.perf_counter()
for i in range(200): rs(0, 0.0)
print(f"jme_rise_trans {(time.perf_counter()-t0)/200*1e3:.2f} ms/call")
