// Build-only compatibility shim for CALGO 798 (Berry & Minser 1999).
// The authors compiled with pre-ISO C++ <iostream.h>, which put the stream
// names in the global namespace. Modern libstdc++ needs the using-directive.
#include <iostream>
using namespace std;
