# Rohart et al. (2013): M1 Lasso+ true positives

## Verdict: blocked

The registered claim is the Appendix A, Table 3 mean true-positive count for Lasso+ on 100 M1 simulations: 5.00, tolerance 0.005. No value was produced, and the claim and tolerance remain unchanged.

The paper defines two true random effects and their shared balanced grouping partition, then says the M1 model is fitted assuming q=3. Table 3 reports a third fitted random-effect variance, but the paper does not define the third grouping factor's level count, observation allocation, or relationship to the two generated factors. The authors' MMS 3.00 `lassop` function takes the fitted random-effect design and grouping variable as inputs. The archive has the fitting function and an example for q=2, but no M1 simulation driver. Choosing the missing third design would invent a material input and could change the claimed TP count, so I stopped before generating data or running the fit.

The authors' R package and dependencies are available in the isolated sandbox: R 4.2.3, MMS 3.0, mht 3.0, glmnet 4.1.8, Matrix 1.6.5. The MMS archive SHA-256 matches the registered `0faae17e1e982fd8fc3e649ec65a01b0d545c140408189b428198a2d424a2019`. The package interface and files were inspected with:

```sh
rtk tools/sandbox.sh rohart2013-highdim-lmm-lasso-plus-m1-tp -- bash -lc 'sed -n "1,80p" /work/MMS/R/lassop.R; sed -n "1,60p" /work/MMS/man/lassop.Rd; find /work/MMS -maxdepth 3 -type f | sort'
```

G1 is not applicable because the run stopped at the missing input specification before any simulation attempt. See [the source review](evidence/paper-method-extract.log), [the archived package inventory](evidence/authors-artifact-inventory.log), [the environment pins](evidence/toolchain-pins.log), and [the note to scout](note-to-scout.md).
