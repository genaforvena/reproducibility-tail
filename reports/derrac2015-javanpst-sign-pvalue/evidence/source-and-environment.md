# Source and environment

- Paper: Derrac, García, and Herrera, “JavaNPST: Nonparametric Statistical Tests in Java,” arXiv:1501.04222v1, https://arxiv.org/abs/1501.04222v1. Retained PDF SHA-256: `08d43868a02f07a276d45aaeefcb25c576ef202747f362e62cb923e7f3f4576f`.
- Table 2 is PDF pp. 12–13. It has 25 rows in each of two side-by-side dataset columns, 50 pairs total. Section 4.1 (PDF p. 13) constructs `SignTest` from `drop3VSchc.xml` and calls `getExactDoublePValue()`.
- The cited author page `https://sci2s.ugr.es/software/javanpst/` was fetched inside the sandbox with `curl -L --fail --max-time 5`; the request timed out after 5 seconds with 0 bytes. The earlier 20-second attempt also timed out. No author archive was obtained. Exact latest attempt is in `original-attempt.log`.
- Diagnostic implementation: `../impl/SignTest.java`, based on the 50 printed Table 2 pairs and the exact binomial sign-test tail. It reports 15 positive differences, 35 negative differences, no ties, and p=`0.0066004480`. This reproduces the rounded printed number using all 50 table pairs, but it does not execute the registered 43-pair claim.
- Recipe command: `bash reports/derrac2015-javanpst-sign-pvalue/recipe.sh`. It stages the source in `/work` and runs `javac` and `java` through `tools/sandbox.sh`; the source is compiled twice in separate recipe invocations. Output logs are `recipe-run.log` and `recipe-repeat.log`.
- Toolchain versions printed inside the sandbox are in `environment-pins.txt`. No external dependencies or data downloads beyond the public paper were used.
