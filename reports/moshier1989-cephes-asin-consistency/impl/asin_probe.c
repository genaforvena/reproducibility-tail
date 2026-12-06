/* Focused driver for the registered Cephes mtst.c asin/sin test.
 * It follows the authors' loop and Wichmann-Hill stream in cmath.tgz/mtst.c
 * and drand.c. The preceding 20,000 draws are the two earlier one-argument
 * tests in mtst.c; preserving them keeps this test's exact stream position.
 * Claim: queue/moshier1989-cephes-asin-consistency.json.
 */
#include <math.h>
#include <stdio.h>

extern int drand(double *);
extern double asin(double);
extern double sin(double);
extern int dprec(void);

int main(void) {
    double x, z, y, error, maximum = 0.0;
    int i;
    dprec();
    for (i = 0; i < 20000; ++i) drand(&x);
    for (i = 0; i < 10000; ++i) {
        drand(&x);
        x = 2.0 * (x - 1.0) - 1.0;
        z = asin(x);
        y = sin(z);
        error = fabs((y - x) / x);
        if (error > maximum) maximum = error;
    }
    printf("VALUE max relative error sin(asin(x)) %.17g\n", maximum);
    return 0;
}
