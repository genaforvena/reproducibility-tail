/X\(\*, 1\)/ {
  if (getline <= 0) exit 1
  gsub(/D/, "E")
  printf "%.6f\n", $1 + 0
  found = 1
  exit
}
END { if (!found) exit 1 }
