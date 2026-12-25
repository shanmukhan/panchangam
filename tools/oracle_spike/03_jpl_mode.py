import ctypes, random, time, numpy as np
exec(open("01_position_accuracy.py").read().split("# ---------- 1.")[0])
jme.jme_jpl_open.argtypes = [ctypes.c_char_p, ctypes.c_char_p]; jme.jme_jpl_open.restype = I
rc = jme.jme_jpl_open(f"{S}/skydata/de440s.bsp".encode(), err)
print("jpl_open rc =", rc, err.value.decode()[:200])
eid = I(); sub = I()
jme.jme_calc_resolve_engine(2461000.5, 1, ctypes.byref(eid), ctypes.byref(sub), err)
print("engine id after open =", eid.value, "(1=JPL)", err.value.decode()[:120])
random.seed(3)
jd0 = jme.jme_julian_day(1900,1,1,0.0,1); jd1 = jme.jme_julian_day(2100,1,1,0.0,1)
pts = [random.uniform(jd0, jd1) for _ in range(600)]
es, em = [], []
for jd in pts:
    es.append(((calc(jd,0,0)[0]-sf_lon(jd,sun)+180)%360-180)*3600)
    em.append(((calc(jd,1,0)[0]-sf_lon(jd,moon)+180)%360-180)*3600)
for n, a in (("Sun", es), ("Moon", em)):
    a = np.abs(np.array(a)); print(f"JPL-mode {n}: mean={a.mean():.4f} max={a.max():.4f} arcsec")
for b, n in ((1, "moon"), (0, "sun")):
    t0 = time.perf_counter(); N = 5000
    for i in range(N): calc(2461000.5+i*0.013, b, 0)
    print(f"JPL-mode {n} call: {(time.perf_counter()-t0)/N*1e6:.1f} us")
import os; print("de440s.bsp MB:", os.path.getsize(f"{S}/skydata/de440s.bsp")/1e6)
