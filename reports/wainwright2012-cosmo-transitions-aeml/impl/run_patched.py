"""Run the CPC archive README example without its optional plots."""
from __future__ import print_function
import testModels

model = testModels.model1()
model.getPhases()
model.calcTcTrans()
transitions = model.calcFullTrans(outTunnelObj=True)
print("VALUE high-temperature nucleation temperature", transitions[0]["Tnuc"])
