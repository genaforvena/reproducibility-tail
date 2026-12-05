public final class BoundaryCheck {
    static double inverseNormal(double p) {
        double[] a = {-3.969683028665376e1, 2.209460984245205e2,
            -2.759285104469687e2, 1.383577518672690e2,
            -3.066479806614716e1, 2.506628277459239};
        double[] b = {-5.447609879822406e1, 1.615858368580409e2,
            -1.556989798598866e2, 6.680131188771972e1,
            -1.328068155288572e1};
        double[] c = {-7.784894002430293e-3, -3.223964580411365e-1,
            -2.400758277161838, -2.549732539343734,
            4.374664141464968, 2.938163982698783};
        double[] d = {7.784695709041462e-3, 3.224671290700398e-1,
            2.445134137142996, 3.754408661907416};
        double q, r;
        if (p < 0.02425) {
            q = Math.sqrt(-2.0 * Math.log(p));
            return (((((c[0]*q+c[1])*q+c[2])*q+c[3])*q+c[4])*q+c[5]) /
                ((((d[0]*q+d[1])*q+d[2])*q+d[3])*q+1.0);
        }
        if (p > 1.0 - 0.02425) {
            q = Math.sqrt(-2.0 * Math.log(1.0-p));
            return -(((((c[0]*q+c[1])*q+c[2])*q+c[3])*q+c[4])*q+c[5]) /
                ((((d[0]*q+d[1])*q+d[2])*q+d[3])*q+1.0);
        }
        q = p - 0.5;
        r = q*q;
        return (((((a[0]*r+a[1])*r+a[2])*r+a[3])*r+a[4])*r+a[5])*q /
            (((((b[0]*r+b[1])*r+b[2])*r+b[3])*r+b[4])*r+1.0);
    }

    public static void main(String[] args) {
        double p = 0.0465 * (1.0 - 1.0e-12);
        double r = Math.sqrt(Math.log(1.0/(p*p)));
        double c0 = 16.896201479841517652;
        double c1 = -2.793522347562718412;
        double c2 = -8.731478129786263127;
        double c3 = -1.000182518730158122;
        double d0 = 7.173787663925508066;
        double d1 = 8.759693508958633869;
        double approx = (c3*r*r*r+c2*r*r+c1*r+c0)/(r*r+d1*r+d0);
        double quantile = inverseNormal(p);
        double error = Math.abs(approx-quantile);
        System.out.printf("p %.17g r %.17g approximation %.17g inverse_normal %.17g%n", p,r,approx,quantile);
        System.out.printf("endpoint_absolute_error %.17g%n", error);
        System.out.printf("excess_over_registered_bound %.17g%n", error-2.458e-5);
    }
}
