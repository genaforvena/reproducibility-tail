from decimal import Decimal as D, getcontext
getcontext().prec = 60
left = tuple(map(D, ("11", "58", "234", "102", "95")))
right = tuple(map(D, ("30", "119", "439", "182", "230")))
size_left, size_right = D(500), D(1000)
# Independent Decimal evaluation of the Lagrange-multiplier minimum of Eq. 6.
terms = [((a*a/size_left) + (b*b/size_right)).sqrt() for a,b in zip(left,right)]
minimum = sum(terms, D(0)) ** 2 - size_left - size_right
print("VALUE Test 1 STAT", minimum)
