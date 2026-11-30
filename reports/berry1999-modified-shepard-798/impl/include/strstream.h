// Build-only compatibility shim for CALGO 798. <strstream.h> was renamed
// <strstream> and its names moved into namespace std.
#include <strstream>
using std::ostrstream;
using std::istrstream;
using std::strstream;
using std::ends;
