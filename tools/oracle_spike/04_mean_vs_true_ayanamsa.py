"""Mean vs true ayanamsa: how does the engine define sidereal longitude, and how large is the difference?"""
import ctypes, random, numpy as np
exec(open("01_position_accuracy.py").read().split("# ---------- 1.")[0])
jme.jme_get_ayanamsa_ex2_ut.argtypes = [D, I, I, P(D), P(D), ctypes.c_char_p]
def ayan(jd_ut, model, flags):
    a = D(); r = D(); rc = jme.jme_get_ayanamsa_ex2_ut(jd_ut, model, flags, ctypes.byref(a), ctypes.byref(r), err)
    assert rc >= 0, err.value; return a.value
random.seed(5)
jd0 = jme.jme_julian_day(1950,1,1,0.0,1); jd1 = jme.jme_julian_day(2050,1,1,0.0,1)
d_mt, d_mean, d_true = [], [], []
LAH = 1
jme.jme_set_sidereal_mode(LAH, 0.0, 0.0)
for _ in range(400):
    u = random.uniform(jd0, jd1); tt = u + jme.jme_delta_t(u)/86400.0
    trop = calc(tt, 0, 0)[0]
    sid = calc(tt, 0, 512)[0]
    am, at = ayan(u, LAH, 0), ayan(u, LAH, 1)
    d_mt.append((at - am) * 3600)
    d_mean.append(((trop - am) - sid + 180) % 360 - 180)
    d_true.append(((trop - at) - sid + 180) % 360 - 180)
f = lambda a: f"mean={np.mean(a):8.3f} std={np.std(a):7.3f} max|.|={np.max(np.abs(a)):7.3f}"
print("true - mean ayanamsa (arcsec):          ", f(d_mt))
print("JME sidereal(512) vs (trop - MEAN ayan): ", f(np.array(d_mean)*3600))
print("JME sidereal(512) vs (trop - TRUE ayan): ", f(np.array(d_true)*3600))
print("=> Sankramana shift if mean vs true ayanamsa is used: up to", round(np.max(np.abs(d_mt)) * 24.4 / 60, 1), "minutes")
