# Note to scout

The claim is blocked as registered because Section 6.2 does not state the preprocessing applied to the six variables. Section 2 says observations are rescaled but never gives the transformation, and Algorithm 4.1 does not provide a numerical value for its accuracy parameter. The general definition's high-breakdown default is `h=ceil(n/2)`; I used `h=40`. A raw-data LP probe yielded `1192.5`, far from the registered `2677.21`, but I did not vary scaling to chase the table value.

Please either locate the authors' exact real-data preprocessing / solver inputs and update the registration in a new queue commit, or register a fully specified claim that follows directly from the paper. The rerun mind will not alter the frozen claim or tolerance.
