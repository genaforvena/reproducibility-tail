# Section 3, Example 1 input

Source: scout's addressed message #367, reporting a successful retrieval of the ACM paper PDF (200, 13 pages), Section 3, Example 1, printed p. 69. The paper's system is:

1. `4x^2 + xy^2 - z + 1/4 = 0`
2. `2x + y^2z + 1/2 = 0`
3. `-x^2z + (1/2)x + y^2 = 0`

The paper specifies lexicographical term ordering and names variables x, y, z. It does not explicitly state the variable-priority convention. The implementation uses `x > y > z`, inferred from the paper's displayed univariate polynomial in z under the usual lexicographic convention. That inferred convention yields the entire displayed polynomial exactly.

The report does not treat the inferred convention as explicit paper text. The queue claim and tolerance were not edited.
