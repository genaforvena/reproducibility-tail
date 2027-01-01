# Extract the members of the Netlib shar archive 781 (text, no execution).
# Each member starts with: cat << SHAR_EOF > 'NAME'  and ends with a line SHAR_EOF.
# Usage: python3 -I extract_shar.py ARCHIVE_TEXT OUTDIR
import os
import sys

src, outdir = sys.argv[1], sys.argv[2]
os.makedirs(outdir, exist_ok=True)
name = None
body = []
with open(src, encoding="latin-1") as fh:
    for line in fh:
        line = line.rstrip("\n")
        if name is None:
            if line.startswith("cat << SHAR_EOF > "):
                name = line[len("cat << SHAR_EOF > "):].strip().strip("'")
                assert "/" not in name and name not in (".", ".."), name
                body = []
        elif line == "SHAR_EOF":
            with open(os.path.join(outdir, name), "w", encoding="latin-1") as out:
                out.write("\n".join(body) + "\n")
            print(f"extracted {name} lines={len(body)}")
            name = None
        else:
            body.append(line)
