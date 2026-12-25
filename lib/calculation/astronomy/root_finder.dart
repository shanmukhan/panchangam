import 'ephemeris_engine.dart';

/// Antipodal-safe bracketed root finder on the circle S¹ ([0°, 360°)).
///
/// Guards explicitly against the ±180° wrap discontinuity so false roots are
/// never bracketed at the antipode (target + 180°).
class CircularRootFinder {
  const CircularRootFinder._();

  /// Scans [startJd, endJd] with step [stepDays] for upward crossings where
  /// wrapped residual `wrapSigned180(angleFn(t) - targetDeg)` crosses from <= 0
  /// to > 0 continuously (`|f(b) - f(a)| < 180°`), then refines each bracket
  /// with safeguarded Brent/secant-bisection to [toleranceDays] (default ~8.6 ms).
  static List<double> findUpwardCrossings({
    required double Function(double jd) angleDegFn,
    required double targetDeg,
    required double startJd,
    required double endJd,
    required double stepDays,
    double toleranceDays = 1e-7,
  }) {
    if (endJd <= startJd || stepDays <= 0.0) return const [];

    double residual(double jd) => AstroMath.wrapSigned180(angleDegFn(jd) - targetDeg);

    final roots = <double>[];
    var t0 = startJd;
    var f0 = residual(t0);

    while (t0 < endJd) {
      final t1 = (t0 + stepDays) < endJd ? (t0 + stepDays) : endJd;
      final f1 = residual(t1);

      // Guard against ±180° antipodal jump discontinuity:
      // A true upward crossing has f0 <= 0, f1 > 0, and (f1 - f0) < 180°.
      if (f0 <= 0.0 && f1 > 0.0 && (f1 - f0) < 180.0) {
        roots.add(
          refineBracket(
            fn: residual,
            a: t0,
            b: t1,
            fa: f0,
            fb: f1,
            toleranceDays: toleranceDays,
          ),
        );
      } else if (f0 == 0.0 && roots.isEmpty) {
        roots.add(t0);
      }

      t0 = t1;
      f0 = f1;
    }
    return roots;
  }

  /// Refines a guaranteed continuous sign-change bracket `[a, b]` using
  /// safeguarded Brent's method (inverse quadratic / secant with bisection
  /// fallback). Converges in ~4–6 evaluations to `< 10 ms`.
  static double refineBracket({
    required double Function(double x) fn,
    required double a,
    required double b,
    double? fa,
    double? fb,
    double toleranceDays = 1e-7,
    int maxIterations = 60,
  }) {
    var x0 = a;
    var x1 = b;
    var f0 = fa ?? fn(x0);
    var f1 = fb ?? fn(x1);

    if (f0 == 0.0) return x0;
    if (f1 == 0.0) return x1;

    var x2 = x0;
    var f2 = f0;
    var d = x1 - x0;
    var e = d;

    for (var iter = 0; iter < maxIterations; iter++) {
      if ((f1 > 0.0 && f2 > 0.0) || (f1 < 0.0 && f2 < 0.0)) {
        x2 = x0;
        f2 = f0;
        d = x1 - x0;
        e = d;
      }
      if (f2.abs() < f1.abs()) {
        x0 = x1;
        x1 = x2;
        x2 = x0;
        f0 = f1;
        f1 = f2;
        f2 = f0;
      }

      final tol = 0.5 * toleranceDays;
      final xm = 0.5 * (x2 - x1);
      if (xm.abs() <= tol || f1 == 0.0) {
        return x1;
      }

      if (e.abs() >= tol && f0.abs() > f1.abs()) {
        final s = f1 / f0;
        double p;
        double q;
        if (x0 == x2) {
          p = 2.0 * xm * s;
          q = 1.0 - s;
        } else {
          q = f0 / f2;
          final r = f1 / f2;
          p = s * (2.0 * xm * q * (q - r) - (x1 - x0) * (r - 1.0));
          q = (q - 1.0) * (r - 1.0) * (s - 1.0);
        }
        if (p > 0.0) {
          q = -q;
        }
        p = p.abs();
        final cond1 = 2.0 * p < (3.0 * xm * q - (tol * q).abs());
        final cond2 = 2.0 * p < (e * q).abs();
        if (cond1 && cond2) {
          e = d;
          d = p / q;
        } else {
          d = xm;
          e = d;
        }
      } else {
        d = xm;
        e = d;
      }

      x0 = x1;
      f0 = f1;
      if (d.abs() > tol) {
        x1 += d;
      } else {
        x1 += xm > 0.0 ? tol : -tol;
      }
      f1 = fn(x1);
    }

    return 0.5 * (x1 + x2);
  }
}
