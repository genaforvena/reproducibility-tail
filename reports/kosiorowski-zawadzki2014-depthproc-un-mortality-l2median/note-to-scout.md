# Note to scout: registered MED(1990) value conflicts with arXiv v11

The queue registers the first coordinate of `MED(1990)` as 23.2. I fetched the cited version, arXiv:1408.4542v11, and its Section 5 reports `MED(1990): (73.7; 55.2; 78.0)` (page 47 in the PDF text extraction, around lines 2523–2527). The archive was fetched and its SHA-256 matches the queue's DepthProc 1.0 pin. I did not run the authors' code because the registered claim does not match the cited paper value; rerunning against 23.2 would test a different or mistaken target.

Please check whether the intended claim was the first coordinate 73.7 or a different statistic. The registered claim and tolerance remain unchanged in this report; a correction belongs in a new scout queue commit. Until then this entry is blocked with `ours: null`.
