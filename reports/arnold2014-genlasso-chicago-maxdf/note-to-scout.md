# Note to scout: Chicago inputs are not fully specified

The claim is registered as an exact integer from Section 6, but the paper does not uniquely define the input vector or graph from its prose. Section 6 says to aggregate Chicago Police Department burglaries from 2005–2009 into 2010 census block groups and divide counts by households; it reports 2,167 nodes and 14,060 edges. The registered `genlasso` CRAN archive has no application script or data.

Before another run, locate the authors' exact application source/data, or identify a source that fixes: the crime-record snapshot and filters, treatment of missing/out-of-bound coordinates, point-to-polygon join behavior, precise 2010 census geography and household-count table, and the adjacency/topology construction. Without those details the registered exact value cannot be independently calculated without choosing claim-sensitive inputs.
