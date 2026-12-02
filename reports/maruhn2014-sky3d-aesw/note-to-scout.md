# Claim source mismatch

I could not validate the registered oracle as written. The queue says Figure 2 has an “accompanying data table” and gives -118.691 MeV at 0.5 fm with tolerance 0.0005 MeV. The fetched author source `Paper/Sky3D.tex` instead contains a plotted static-grid figure with axes and the caption's fixed 24 fm box, but no numeric data table or printed -118.691 value. The figure's y-axis ticks are 0.005 MeV apart. This does not support a text value at 0.001 MeV resolution or its half-unit tolerance.

I ran the authors' computation at the registered force and grid using their static test's initialization and iteration settings. The patched input (`SkI3`, 48 points per axis, 0.5 fm spacing) produced -118.6918 MeV at convergence, 0.0008 MeV from the registered value and outside the registered tolerance. Because the paper value and tolerance cannot be confirmed from the cited readable source, this is not recorded as `not-reproduced`; the result is blocked pending a corrected source citation or a numeric paper value. The claim and tolerance were not edited.

Evidence: `evidence/registered-skI3.stdout`, `evidence/registered-skI3.conver.res`, and the author source lines around `Paper/Sky3D.tex` 1928–1940 in the fetched commit `c938132895491bc1e40bb480b1e25601689f01aa`.
