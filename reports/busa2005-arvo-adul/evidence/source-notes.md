# Paper evidence used by the reimplementation

Source: Buša et al., “ARVO: A Fortran package for computing the solvent accessible surface area and the excluded volume of overlapping spheres via analytic equations,” Computer Physics Communications 165(1), 59–96 (2005), DOI 10.1016/j.cpc.2004.08.002. The paper PDF was fetched from the author-hosted URL recorded in `paper-fetch.txt`; SHA256 `f0e0e58b1cfda72c07559f8d9555ebc8c46adc936eb99292fd84ed06576da771`.

The input in `input.dat` is transcribed from Section 6.2.2, printed page 78: three sphere rows, radii 1, 2, and 3 Å; the paper identifies center distances AB=2, BC=4, and CA=3 Å. The registered value is the union row of Table 3 on printed page 79, `144.3669682217146 Å³`.

Implementation basis: Section 2.1, Eqs. (5)–(9), defines the stereographic mapping and exposed sphere patches. Section 2.2, Eqs. (10)–(12), reduces each patch contribution to boundary integrals. Section 2.3, Eqs. (13)–(18), defines the projected circles, their orientation and arc integrals, and the full-sphere term for an unbounded projected domain. The code implements those equations for the registered three-sphere geometry. The published Fortran package is distinct from this Python implementation and was not recovered.
