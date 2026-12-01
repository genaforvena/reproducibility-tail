# Copy here-document bodies from the Netlib shell archive without executing it.
/^cd '\''/ { d=$0; sub(/^cd '\''/, "", d); sub(/'\''$/, "", d); dir = (dir == "" ? d : dir "/" d); next }
/^cd \.\.$/ { sub(/\/?[^\/]*$/, "", dir); next }
/^cat << .*SHAR_EOF.* > '\''/ { name=$0; sub(/^.*> '\''/, "", name); sub(/'\''$/, "", name); path = (dir == "" ? name : dir "/" name); system("mkdir -p \"" (dir == "" ? "." : dir) "\""); out=path; inside=1; next }
/^SHAR_EOF$/ { if (inside) { close(out); inside=0 }; next }
{ if (inside) print > out }
