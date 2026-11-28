"""
Builds the release zip for manual uploads, e.g. to CurseForge:

    python CreateRelease.py

Reads the version from "## Version:" in IAmAMerchant.toc and checks that
the title contains it. The zip contains the TOC file, every file the TOC
file lists, the Lua files the XML files load with <Script file="...">,
Bindings.xml, README.md and CHANGELOG.md, inside an "IAmAMerchant" folder.

For automatic uploads with a Git tag, see .github/workflows/release.yml.
"""
import re
import sys
import zipfile

TOC_FILE = "IAmAMerchant.toc"
EXTRA_FILES = ["Bindings.xml", "README.md", "CHANGELOG.md"]

version = None
files = []
with open(TOC_FILE, encoding="utf-8") as toc:
    lines = [line.strip() for line in toc]
for line in lines:
    if line.startswith("## Version:"):
        version = line.split(":", 1)[1].strip()
    elif line and not line.startswith("#"):
        files.append(line)

if not version:
    print(f"[ERROR] Could not find the addon version in {TOC_FILE}")
    sys.exit(1)
title = next((line for line in lines if line.startswith("## Title:")), "")
if f"v{version}" not in title:
    print(f"[ERROR] The title in {TOC_FILE} doesn't contain v{version}: {title}")
    sys.exit(1)

# Lua files loaded by the XML files instead of the TOC file
for name in list(files):
    if name.endswith(".xml"):
        with open(name, encoding="utf-8") as xml:
            for script in re.findall(r'<Script\s+file="([^"]+)"', xml.read()):
                if script not in files:
                    files.append(script)

zip_name = f"IAmAMerchant_v{version}.zip"
with zipfile.ZipFile(zip_name, "w", zipfile.ZIP_DEFLATED) as archive:
    for name in [TOC_FILE] + files + EXTRA_FILES:
        archive.write(name, f"IAmAMerchant/{name}")
print(f"Created {zip_name} with {len(files) + len(EXTRA_FILES) + 1} files")
