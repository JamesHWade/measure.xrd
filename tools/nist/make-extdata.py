"""Rebuild the two CSV files in inst/extdata from the NIST archives.

Usage: python3 -I make-extdata.py DOWNLOAD_DIR OUTPUT_DIR

DOWNLOAD_DIR holds the two archives, downloaded from
  https://data.nist.gov/od/ds/mds2-2251/srm640f_cifs_20200601a.zip
  https://data.nist.gov/od/ds/mds2-2315/srm_660c_cifs_20201029_081700.zip
Only the Python standard library is used. Nothing is unpacked to disk.
"""

import hashlib
import sys
import zipfile
from pathlib import Path

NOTICE = """\
# Source: National Institute of Standards and Technology, {title}
# Dataset: https://doi.org/{doi}
# File: {member}
# File SHA-256: {digest}
# This data was created by employees of the National Institute of Standards and
# Technology (NIST) and is not subject to copyright protection in the United
# States (17 U.S.C. 105). It may be subject to foreign copyright. It is provided
# AS IS without warranty. Terms: https://www.nist.gov/open/license
# Changed 2026-12-31: the angle and measured intensity columns were copied from
# the CIF to this CSV file and renamed. The numbers are unchanged. The
# statistical weights and the NIST calculated profile were left out.
# Intensity unit: counts per second. The CIF does not name the unit. It follows
# from its weights, which are tau^2 / (counts + 1) for a counting time tau.
"""

SETS = [
    {
        "archive": "srm640f_cifs_20200601a.zip",
        "sha256": "f135999e3c1639a9825b3d09c464756db569fab7d690ef028992daad8ffe0b96",
        "member": "cif_gen_20180612_073551.10.0.tan.cif",
        "out": "srm640f-silicon.csv",
        "title": "Diffraction Data for SRM 640f",
        "doi": "10.18434/M32251",
        "note": "# Specimen: SRM 640f silicon powder, 20.455 degrees C\n"
        "# Radiation: Cu K-alpha-1, Ge 111 incident-beam monochromator\n"
        "# Geometry: Bragg-Brentano, goniometer radius 217.5 mm, PSD\n"
        "# Fitted specimen displacement: -0.01756 mm (not corrected here)\n",
    },
    {
        "archive": "srm_660c_cifs_20201029_081700.zip",
        "sha256": "92034d06498161db365420831fe35d91ec18bad4ed17385329a1761658da2c42",
        "member": "660_cert_cif_mosaic_consensus_100a.cif",
        "out": "srm660c-lab6.csv",
        "title": "Diffraction Data for SRM 660c",
        "doi": "10.18434/mds2-2315",
        "note": "# Specimen: SRM 660c lanthanum hexaboride powder, 20.85 degrees C\n"
        "# Radiation: Cu K-alpha-1 and K-alpha-2, graphite analyzer\n"
        "# Geometry: Bragg-Brentano, goniometer radius 217.5 mm, point detector\n"
        "# Fitted specimen displacement: -0.07877 mm (not corrected here)\n",
    },
]
COLUMNS = [
    "_pd_proc_2theta_corrected",
    "_pd_proc_intensity_total",
    "_pd_proc_ls_weight",
]


def profile(text, kind):
    """Return [angle, intensity] text pairs from the _meas or _calc block."""
    lines = iter(text.splitlines())
    for line in lines:
        if line.startswith("data_pd_proc_") and line.rstrip().endswith(kind):
            break
    for line in lines:
        if line.strip() == "loop_":
            break
    header = [next(lines).strip() for _ in COLUMNS]
    if header != COLUMNS:
        raise SystemExit(f"unexpected columns: {header}")
    rows = []
    for line in lines:
        fields = line.split()
        if len(fields) != len(COLUMNS) or fields[0].startswith(("_", "data_")):
            break
        float(fields[0]), float(fields[1])
        rows.append(fields[:2])
    return rows


def open_archive(path, sha256):
    if hashlib.sha256(path.read_bytes()).hexdigest() != sha256:
        raise SystemExit(f"{path.name}: checksum differs from the NIST record")
    return zipfile.ZipFile(path)


def main(download, output):
    for item in SETS:
        with open_archive(download / item["archive"], item["sha256"]) as archive:
            raw = archive.read(item["member"])
        digest = hashlib.sha256(raw).hexdigest()
        rows = profile(raw.decode("utf-8"), "_meas")
        text = NOTICE.format(digest=digest, **item) + item["note"]
        text += "two_theta_deg,intensity_cps\n"
        text += "".join(f"{a},{b}\n" for a, b in rows)
        (output / item["out"]).write_text(text, encoding="ascii")
        print(item["out"], len(rows), hashlib.sha256(text.encode()).hexdigest())


if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(sys.argv[2]))
