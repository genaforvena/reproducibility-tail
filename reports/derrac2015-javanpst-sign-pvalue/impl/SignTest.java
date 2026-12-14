
/*
 * Reimplementation from Derrac et al., arXiv:1501.04222v1, Section 4.1,
 * Table 2 (PDF pp. 12-13). The paper's example constructs SignTest from
 * the 43 printed DROP3 and CHC values and requests getExactDoublePValue().
 */
public final class SignTest {
    private static final double[][] PAIRS = {
        {0.7550,0.5517}, {0.8735,0.9255}, {0.7255,0.8216}, {0.5946,0.8297},
        {0.7821,0.8723}, {0.8186,0.9178}, {0.9362,0.9451}, {0.7468,0.9163},
        {0.8615,0.9021}, {0.8380,0.8673}, {0.6230,0.5680}, {0.7441,0.8553},
        {0.7078,0.8471}, {0.6783,0.8667}, {0.7889,0.9198}, {0.7937,0.8658},
        {0.8521,0.9186}, {0.7872,0.9125}, {0.9749,0.7834}, {0.9070,0.8592},
        {0.8348,0.9141}, {0.7623,0.7926}, {0.6308,0.8846}, {0.5583,0.7894},
        {0.5871,0.9061}, {0.8607,0.8211}, {0.6687,0.8321}, {0.8727,0.8330},
        {0.8997,0.5581}, {0.9562,0.7740}, {0.9468,0.5089}, {0.8191,0.7262},
        {0.7775,0.8708}, {0.8790,0.7852}, {0.7369,0.8075}, {0.6042,0.8187},
        {0.8737,0.5889}, {0.8648,0.9049}, {0.9483,0.7957}, {0.6670,0.8649},
        {0.8132,0.9057}, {0.9015,0.5130}, {0.7316,0.8838}, {0.6808,0.8155},
        {0.9072,0.9265}, {0.5741,0.8094}, {0.7291,0.5044}, {0.8298,0.8801},
        {0.7282,0.8374}, {0.7681,0.8374}
    };

    public static void main(String[] args) {
        int positive = 0, negative = 0, ties = 0;
        for (double[] pair : PAIRS) {
            int cmp = Double.compare(pair[0], pair[1]);
            if (cmp > 0) positive++;
            else if (cmp < 0) negative++;
            else ties++;
        }
        int n = positive + negative;
        int tail = Math.min(positive, negative);
        double probability = Math.scalb(1.0, -n);
        double cdf = probability;
        for (int k = 1; k <= tail; k++) {
            probability *= (double)(n - k + 1) / k;
            cdf += probability;
        }
        double p = Math.min(1.0, 2.0 * cdf);
        System.out.printf("pairs=%d positive=%d negative=%d ties=%d n=%d%n",
                          PAIRS.length, positive, negative, ties, n);
        System.out.printf("VALUE javanpst_sign_exact_double_p_value %.10f%n", p);
    }
}
