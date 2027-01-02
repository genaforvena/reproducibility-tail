/* K_nu(z) by the one-sided trapezoidal rule of the integral representation
   K_nu(z) = int_0^inf cosh(nu t) exp(-z cosh t) dt   (Schwartz 2012, Eq. 1.1),
   with the step h halved eight times from h = 2 (Method 1.2), as in the
   structure of the paper's Appendix B listing. Output is h*sum with no scaling.
   Nu and z are taken from argv instead of the listing's interactive scanf loop. */
#include <stdio.h>
#include <stdlib.h>
#include <math.h>

int main(int argc, char **argv)
{
    double nu, z, h, t, term, sum;
    int n, k;
    if (argc < 3) { fprintf(stderr, "usage: %s nu z\n", argv[0]); return 2; }
    nu = atof(argv[1]);
    z = atof(argv[2]);
    h = 2.0;
    for (k = 1; k <= 8; k++) {
        t = 0.;
        sum = 0.5 * exp(-z);          /* half weight at t = 0 */
        n = 1;
        do {
            t += h;
            term = cosh(nu * t) * exp(-z * cosh(t));
            sum += term;
            n++;
        } while (term / sum > 1.e-20);
        printf("h= %lf, n=%d, ans = %24.16e\n", h, n, h * sum);
        h = h / 2.;
    }
    return 0;
}
