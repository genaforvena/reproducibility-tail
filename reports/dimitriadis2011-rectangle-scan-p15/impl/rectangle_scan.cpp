#include <array>
#include <cmath>
#include <iomanip>
#include <iostream>
#include <vector>

// Conditional multinomial dynamic program for the registered rectangle scan.
// A state stores the allocated total and the preceding two daily counts.
int main() {
    constexpr int n = 500;
    constexpr int d = 365;
    constexpr int width = 3;
    constexpr int threshold = 15;
    constexpr int max_count = threshold;
    constexpr int sums = n + 1;
    constexpr int side = max_count + 1;
    constexpr int states = sums * side * side;
    auto index = [](int total, int prev2, int prev1) {
        return (total * side + prev2) * side + prev1;
    };

    // For r remaining equal-probability cells, each next count is
    // Binomial(remaining balls, 1/r), from the paper's Section 4 transition.
    std::vector<std::array<std::array<double, side>, sums>> binom(d + 1);
    for (int r = 1; r <= d; ++r) {
        for (int remaining = 0; remaining <= n; ++remaining) {
            auto &p = binom[r][remaining];
            p.fill(0.0);
            if (r == 1) {
                if (remaining <= max_count) p[remaining] = 1.0;
                continue;
            }
            const double q = static_cast<double>(r - 1) / r;
            p[0] = std::pow(q, remaining);
            for (int x = 0; x < max_count && x < remaining; ++x)
                p[x + 1] = p[x] * (remaining - x) / (x + 1) / (r - 1);
        }
    }

    std::vector<double> current(states, 0.0), next(states, 0.0);
    current[index(0, 0, 0)] = 1.0;
    for (int day = 0; day < d; ++day) {
        std::fill(next.begin(), next.end(), 0.0);
        const int r = d - day;
        for (int total = 0; total <= n; ++total) {
            const int remaining = n - total;
            const auto &prob = binom[r][remaining];
            for (int prev2 = 0; prev2 <= max_count; ++prev2) {
                for (int prev1 = 0; prev1 <= max_count; ++prev1) {
                    const double mass = current[index(total, prev2, prev1)];
                    if (mass == 0.0) continue;
                    int limit = std::min(max_count, remaining);
                    if (day >= width - 1)
                        limit = std::min(limit, threshold - prev2 - prev1);
                    for (int x = 0; x <= limit; ++x) {
                        const double transition = prob[x];
                        if (transition == 0.0) continue;
                        next[index(total + x, prev1, x)] += mass * transition;
                    }
                }
            }
        }
        current.swap(next);
    }

    double value = 0.0;
    for (int prev2 = 0; prev2 <= max_count; ++prev2)
        for (int prev1 = 0; prev1 <= max_count; ++prev1)
            value += current[index(n, prev2, prev1)];
    std::cout << "VALUE markov_rectangle_scan_probability_k15 "
              << std::setprecision(17) << value << '\n';
    return 0;
}
