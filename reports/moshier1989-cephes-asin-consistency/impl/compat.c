/* Compatibility for the archived sin.c function-style isfinite call. */
int cephes_isfinite(double x) { return __builtin_isfinite(x); }
