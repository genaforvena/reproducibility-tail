# Magdon-Ismail and Boutsidis (2015): PitProps Batch sparse encoder

**Verdict: blocked.** No coefficient was computed. The paper's own Matlab implementation is not present in the arXiv source archive, and the available description does not specify the deterministic column selection used for Batch. The registered PitProps matrix is also absent from the source archive; the cited TPower publications page currently exposes no data or code link.

## Claim

The frozen queue entry registers Section 3.3's Batch encoder for PitProps with `k=2`, `r=5`: second row of the first component, paper value `-0.8`, absolute tolerance `0.05`. Claim and tolerance are unchanged. Queue source commit: `27e61b3071454a813a572514d27223fd6b9e15e7`.

## Original artifact

The arXiv v1 source archive at `https://export.arxiv.org/src/1502.06626v1` has SHA-256 `ffe43b047b8164f9cb2b973017cfd467ba39201f82e45077269b01ca5bc30e4e`. Its members are TeX, bibliography and figures; it has no Matlab source or driver. The original implementation attempt is therefore `not-possible`. See `evidence/original-attempt.log`.

## Missing specification and data

Section 3 says Batch uses the deterministic technique in part (i) of Theorem Cmain to select five columns. The theorem gives a bound and runtime but no selection steps, and points to Theorem 2 of Malik et al. The following blackbox procedure specifies how to form the encoder once columns are selected, but not which columns the authors' Matlab code selected. The cited TPower publication page was fetched from the URL registered in the queue; its current anchor inventory has no TPower, PitProps or data download link. The paper describes the input only as a 13 by 13 correlation matrix from 180 observations and does not print its entries.

It would require guessing both the deterministic selection implementation and the benchmark matrix to produce the exact coefficient. No implementation or value was guessed. Details and locations are in `evidence/method-inspection.txt` and `evidence/data-source-inspection.txt`.

## Bounded continuation

The missing evidence is the deterministic column-selection procedure used by the authors and the exact PitProps correlation matrix. A bounded next action is to resume if the authors' implementation or the cited benchmark asset becomes available from the registered publication source. Until then `ours` remains null and the result remains blocked.
