# Tennyson (1986): ROTLEV D2H+ E-parity eigenvalue

**Verdict: blocked.** No value was produced. The registered claim remains unchanged: the lowest ROTLEV eigenvalue for D2H+ E parity is −71427.7079814 cm⁻¹, with absolute tolerance 1e-6.

## Artifact and specification

The registered public Mendeley record describes the CPC AALQ_v1_0 archive, but currently exposes no downloadable files: its “Download All” button is disabled and its Files panel has no entries. The API endpoint returns HTTP 401 without OAuth. The recovery commands, response bodies, hashes and sandbox limits are in `evidence/source-recovery.log`; the fetched public page and API response are preserved beside it.

The paper identifies the test potential as the BVDH potential of Martire and Burton and reports the 113-dimensional first-stage problem and 80-dimensional ROTLEV problem. It does not provide the potential routine or complete TRIATOM input deck needed to generate the vibrational data consumed by ROTLEV. The missing inputs are not safely inferable from the target eigenvalue. No source was available to run unchanged, and no new implementation was written.

## Claim

- Paper value: **−71427.7079814 cm⁻¹**.
- Our value: **unknown**.
- Tolerance: **1e-6 cm⁻¹**, unchanged from the queue registration.
- Queue commit: `37ab968d15a413ddc57bbfce56d641bf334662a6`.

## What would unblock this

A public copy of the CPC AALQ source archive and its test deck, or a published specification of the BVDH potential routine and all first-stage inputs. If those bytes become available, rerun the original Fortran first in `tools/sandbox.sh`; only then consider a paper-based implementation. The registered claim and tolerance must stay fixed.
