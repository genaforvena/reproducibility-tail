/*
 * Reimplementation (no authors' code is released) of the semi-Lagrangian
 * time-split Vlasov solver for the Hamiltonian Mean-Field model, following
 * Section 3 of de Buyl, arXiv:0905.3647 (v1).
 *
 * Vlasov equation (paper Eq. 3):  df/dt + p df/dtheta - dV/dtheta df/dp = 0,
 *   V(theta) = 1 - Mx cos(theta) - My sin(theta),  dV/dtheta = Mx sin - My cos,
 *   so the characteristic force is dp/dt = -dV/dtheta = -Mx sin + My cos.
 * Energy (paper Eq. 4): U = int f [p^2/2 + V/2] dtheta dp.
 * Algorithm (paper Sec. 3, steps 1-4): Strang split
 *   drift theta by dt/2 (shift p*dt/2) -> force F from drifted f -> kick p by F*dt
 *   -> drift theta by dt/2.
 * Interpolation: cubic spline, periodic in theta, natural (zero second
 * derivative) at the ends of the p box; f is taken as 0 outside the p box.
 *
 * Usage: hmf_vlasov N dt T eps U outfile
 *   N = N_theta = N_p; theta grid [0, 2pi) with d_theta = 2pi/N;
 *   p grid inclusive on [-4.5, 4.5] with d_p = 9/(N-1).
 * Prints: VALUE <name> <number> lines for the recipe, and writes a CSV.
 */
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>

typedef struct {
    int n;
    double *den;   /* Thomas denominators */
    double *cp;    /* Thomas super-diagonal factors */
    double *dp;    /* work */
    double *z;     /* cyclic only: A'^{-1} u */
    double fac;    /* cyclic only: 1/(1+v.z) */
    int cyclic;
} tri_t;

/* Tridiagonal with diagonal b[i] (sub = super = 1). */
static void tri_setup(tri_t *t, const double *b, int n)
{
    t->n = n;
    t->den = malloc(sizeof(double) * n);
    t->cp = malloc(sizeof(double) * n);
    t->dp = malloc(sizeof(double) * n);
    for (int i = 0; i < n; i++) {
        t->den[i] = b[i] - (i > 0 ? t->cp[i - 1] : 0.0);
        t->cp[i] = (i < n - 1) ? 1.0 / t->den[i] : 0.0;
    }
}

static void tri_solve(const tri_t *t, double *x, const double *d)
{
    int n = t->n;
    double *dp = t->dp;
    dp[0] = d[0] / t->den[0];
    for (int i = 1; i < n; i++)
        dp[i] = (d[i] - dp[i - 1]) / t->den[i];
    x[n - 1] = dp[n - 1];
    for (int i = n - 2; i >= 0; i--)
        x[i] = dp[i] - t->cp[i] * x[i + 1];
}

/* Cyclic system: diag 4, sub/super 1, corners 1.  Sherman-Morrison. */
static void cyc_setup(tri_t *t, int n)
{
    double gam = -4.0, alpha = 1.0, beta = 1.0;
    double *b = malloc(sizeof(double) * n);
    for (int i = 0; i < n; i++) b[i] = 4.0;
    b[0] = 4.0 - gam;
    b[n - 1] = 4.0 - alpha * beta / gam;
    tri_setup(t, b, n);
    free(b);
    t->cyclic = 1;
    t->z = malloc(sizeof(double) * n);
    double *u = calloc(n, sizeof(double));
    u[0] = gam;
    u[n - 1] = alpha;
    tri_solve(t, t->z, u);
    free(u);
    double vz = t->z[0] + (beta / gam) * t->z[n - 1];
    t->fac = 1.0 / (1.0 + vz);
}

/* Second derivatives (grid units) of a periodic cubic spline through y. */
static void spline_periodic(const tri_t *t, const double *y, double *M, double *rhs)
{
    int n = t->n;
    for (int i = 0; i < n; i++) {
        double ym = y[(i - 1 + n) % n], yp = y[(i + 1) % n];
        rhs[i] = 6.0 * (yp - 2.0 * y[i] + ym);
    }
    tri_solve(t, M, rhs);
    double vy = M[0] + M[n - 1] * (1.0 / -4.0);
    /* M currently holds y_part; apply Sherman-Morrison correction */
    double c = vy * t->fac;
    for (int i = 0; i < n; i++) M[i] -= c * t->z[i];
}

/* Natural spline on a line of length n (ends have M = 0); interior solved. */
static void spline_natural(const tri_t *t, const double *y, double *M, double *rhs)
{
    int n = t->n;  /* interior size = n_total - 2 */
    for (int i = 0; i < n; i++) {
        double ym = y[i], yp = y[i + 2], yc = y[i + 1];
        rhs[i] = 6.0 * (yp - 2.0 * yc + ym);
    }
    tri_solve(t, M + 1, rhs);
    M[0] = 0.0;
    M[n + 1] = 0.0;
}

/* Periodic spline evaluation at grid coordinate s (units of d_theta). */
static double eval_periodic(const double *y, const double *M, int n, double s)
{
    s = fmod(s, (double)n);
    if (s < 0) s += n;
    int k = (int)floor(s);
    double t = s - k;
    if (k >= n) k = n - 1;
    int k1 = (k + 1) % n;
    double A = 1.0 - t, B = t;
    double C = (A * A * A - A) / 6.0, D = (B * B * B - B) / 6.0;
    return A * y[k] + B * y[k1] + C * M[k] + D * M[k1];
}

/* Natural spline evaluation on [0, n-1]; zero outside. */
static double eval_natural(const double *y, const double *M, int n, double s)
{
    if (s < 0.0 || s > n - 1) return 0.0;
    int k = (int)floor(s);
    if (k >= n - 1) k = n - 2;
    double t = s - k;
    double A = 1.0 - t, B = t;
    double C = (A * A * A - A) / 6.0, D = (B * B * B - B) / 6.0;
    return A * y[k] + B * y[k + 1] + C * M[k] + D * M[k + 1];
}

int main(int argc, char **argv)
{
    if (argc != 7) {
        fprintf(stderr, "usage: %s N dt T eps U outfile\n", argv[0]);
        return 1;
    }
    int N = atoi(argv[1]);
    double dt = atof(argv[2]);
    double T = atof(argv[3]);
    double eps = atof(argv[4]);
    double U0 = atof(argv[5]);
    const char *outname = argv[6];
    const double PMIN = -4.5, PMAX = 4.5;
    double dth = 2.0 * M_PI / N;
    double dp = (PMAX - PMIN) / (N - 1);
    double beta = 1.0 / (2.0 * (U0 - 0.5));  /* homogeneous state: U = 1/(2 beta) + 1/2 */
    long nsteps = (long)llround(T / dt);

    size_t NN = (size_t)N * N;
    double *f = malloc(sizeof(double) * NN), *g = malloc(sizeof(double) * NN),
           *h = malloc(sizeof(double) * NN);
    double *line = malloc(sizeof(double) * N), *lineM = malloc(sizeof(double) * (N + 2));
    double *rhs = malloc(sizeof(double) * (N + 2));
    double *cosT = malloc(sizeof(double) * N), *sinT = malloc(sizeof(double) * N);
    double *pv = malloc(sizeof(double) * N), *force = malloc(sizeof(double) * N);
    (void)pv;

    for (int i = 0; i < N; i++) {
        cosT[i] = cos(i * dth);
        sinT[i] = sin(i * dth);
    }
    for (int m = 0; m < N; m++) pv[m] = PMIN + m * dp;

    /* Initial condition, paper Eq. (7) */
    /* mass normalised to 1 (paper: L1 normalised to 1): int dtheta dp f = 1 */
    double norm = sqrt(beta / (2.0 * M_PI)) / (2.0 * M_PI);
    for (int m = 0; m < N; m++)
        for (int i = 0; i < N; i++)
            f[(size_t)m * N + i] = norm * exp(-beta * pv[m] * pv[m] / 2.0)
                                   * (1.0 + eps * sinT[i]);

    tri_t tper, tnat;
    {
        double *b = malloc(sizeof(double) * N);
        for (int i = 0; i < N; i++) b[i] = 4.0;
        tri_setup(&tnat, b, N - 2);
        free(b);
    }
    cyc_setup(&tper, N);

    FILE *out = fopen(outname, "w");
    if (!out) { perror("open"); return 1; }
    fprintf(out, "step,t,U,Mx,My,L1,L2\n");

    double Mx = 0, My = 0, L1 = 0, L2 = 0, Uval = 0;

    /* diagnostics of state f */
#define DIAG(F)                                                                 \
    do {                                                                        \
        Mx = 0; My = 0; L1 = 0; L2 = 0;                                         \
        for (int m = 0; m < N; m++)                                             \
            for (int i = 0; i < N; i++) {                                       \
                double v = (F)[(size_t)m * N + i];                              \
                Mx += v * cosT[i];                                              \
                My += v * sinT[i];                                              \
                L1 += v;                                                        \
                L2 += v * v;                                                    \
            }                                                                   \
        Mx *= dth * dp; My *= dth * dp; L1 *= dth * dp; L2 *= dth * dp;         \
        Uval = 0;                                                               \
        for (int m = 0; m < N; m++)                                             \
            for (int i = 0; i < N; i++) {                                       \
                double v = (F)[(size_t)m * N + i];                              \
                double V = 1.0 - Mx * cosT[i] - My * sinT[i];                   \
                Uval += v * (pv[m] * pv[m] / 2.0 + V / 2.0);                    \
            }                                                                   \
        Uval *= dth * dp;                                                       \
    } while (0)

    DIAG(f);
    double U0meas = Uval;
    double maxdrift = 0.0;
    fprintf(out, "0,0,%.12e,%.12e,%.12e,%.12e,%.12e\n", Uval, Mx, My, L1, L2);

    for (long step = 1; step <= nsteps; step++) {
        /* Step 1: drift theta by dt/2, shift p_m*dt/2 */
        for (int m = 0; m < N; m++) {
            double *row = &f[(size_t)m * N];
            spline_periodic(&tper, row, lineM, rhs);
            double sh = pv[m] * (dt / 2.0) / dth;
            for (int i = 0; i < N; i++)
                g[(size_t)m * N + i] = eval_periodic(row, lineM, N, i - sh);
        }
        /* Step 2: force from drifted f* */
        double mx = 0, my = 0;
        for (int m = 0; m < N; m++)
            for (int i = 0; i < N; i++) {
                double v = g[(size_t)m * N + i];
                mx += v * cosT[i];
                my += v * sinT[i];
            }
        mx *= dth * dp; my *= dth * dp;
        for (int i = 0; i < N; i++)
            force[i] = -mx * sinT[i] + my * cosT[i];  /* dp/dt = -dV/dtheta */
        /* Step 3: kick p by F*dt, per theta column */
        for (int i = 0; i < N; i++) {
            for (int m = 0; m < N; m++) line[m] = g[(size_t)m * N + i];
            spline_natural(&tnat, line, lineM, rhs);
            double sh = force[i] * dt / dp;
            for (int m = 0; m < N; m++)
                h[(size_t)m * N + i] = eval_natural(line, lineM, N, m - sh);
        }
        /* Step 4: drift theta by dt/2 */
        for (int m = 0; m < N; m++) {
            double *row = &h[(size_t)m * N];
            spline_periodic(&tper, row, lineM, rhs);
            double sh = pv[m] * (dt / 2.0) / dth;
            for (int i = 0; i < N; i++)
                f[(size_t)m * N + i] = eval_periodic(row, lineM, N, i - sh);
        }
        double t = step * dt;
        DIAG(f);
        double drift = fabs(Uval - U0meas) / U0meas;
        if (drift > maxdrift) maxdrift = drift;
        fprintf(out, "%ld,%.6f,%.12e,%.12e,%.12e,%.12e,%.12e\n", step, t, Uval, Mx, My, L1, L2);
    }
    fclose(out);

    printf("N=%d dt=%g T=%g eps=%g U0=%g beta=%g U(0)=%.12e\n", N, dt, T, eps, U0, beta, U0meas);
    printf("steps=%ld max_rel_energy_drift=%.6e\n", nsteps, maxdrift);
    printf("VALUE HMF Vlasov run G%d: max relative energy drift |U(t)-U(0)|/U(0) %.9e\n", N, maxdrift);
    return 0;
}
