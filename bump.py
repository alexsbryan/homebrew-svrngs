#!/usr/bin/env python3
"""Point the formula at a signed svrngs release: `./bump.py <version>`.

It downloads release v<version>'s SHA256SUMS and SHA256SUMS.sshsig, refuses
unless the svrngs release key signed the sums (ssh-keygen -Y verify, as
svrngs's own install.sh checks them), then writes the four URLs and
checksums in Formula/svrngs.rb from the sums' lines. It commits and pushes
nothing: it prints the commands for you to run.
"""
import re
import subprocess
import sys
import tempfile
from pathlib import Path

REPO = "alexsbryan/svrngs"
# The svrngs release key, as web/install.sh in svrngs pins it. Its one home here.
SIGNER = "svrngs-release ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBSRYOlmGjMPC1IV5jeachHsuLSUz8L9led/rV2KoBNI"
FORMULA = Path(__file__).resolve().parent / "Formula/svrngs.rb"
NAMES = [f"svrngs-{system}-{arch}.tar.gz" for system in ("darwin", "linux") for arch in ("aarch64", "x86_64")]


def signed_sums(version):
    """The release's SHA256SUMS as {file name: sum}, or an exit if the release key did not sign it."""
    with tempfile.TemporaryDirectory() as tmp:
        got = subprocess.run(["gh", "release", "download", f"v{version}", "-R", REPO, "-D", tmp,
                              "-p", "SHA256SUMS", "-p", "SHA256SUMS.sshsig"])  # fmt: skip
        sums, signature, signers = Path(tmp, "SHA256SUMS"), Path(tmp, "SHA256SUMS.sshsig"), Path(tmp, "signers")
        if got.returncode or not sums.is_file() or not signature.is_file():
            sys.exit(f"Could not download SHA256SUMS and SHA256SUMS.sshsig from release v{version}. The formula was not changed.")
        signers.write_text(SIGNER + "\n")
        verify = ["ssh-keygen", "-Y", "verify", "-f", signers, "-I", "svrngs-release", "-n", "svrngs-release", "-s", signature]
        if subprocess.run(verify, stdin=sums.open("rb"), capture_output=True).returncode:
            sys.exit(f"v{version}'s SHA256SUMS was not signed by the svrngs release key. The formula was not changed.")
        return {name: sha for sha, name in re.findall(r"^([0-9a-f]{64})  (\S+)$", sums.read_text(), re.M)}


def bumped(formula, version, sums):
    """The formula's text with each file's URL and checksum written for this release."""
    for name in NAMES:
        if name not in sums:
            sys.exit(f"v{version}'s SHA256SUMS has no line for {name}. The formula was not changed.")
        url = f'url "https://github.com/{REPO}/releases/download/v{version}/{name}"'
        pair = rf'url "[^"]*/{re.escape(name)}"(\s+)sha256 "[0-9a-f]{{64}}"'
        formula, count = re.subn(pair, rf'{url}\1sha256 "{sums[name]}"', formula)
        if count != 1:
            sys.exit(f"{FORMULA} has no one url and sha256 pair for {name}. The formula was not changed.")
    return formula


def main(version):
    if not re.fullmatch(r"\d+\.\d+\.\d+", version):
        sys.exit("Give the version as three numbers, like 1.15.0.")
    old = FORMULA.read_text()
    new = bumped(old, version, signed_sums(version))
    if new == old:
        return print(f"The formula is already svrngs {version}, checked against its signed release. Nothing to do.")
    FORMULA.write_text(new)
    print(f"Formula/svrngs.rb is now svrngs {version}, from its signed release. Read the change, then publish it:\n")
    print(f"    git -C {FORMULA.parent.parent} diff")
    print(f'    git -C {FORMULA.parent.parent} commit -m "svrngs {version}, from its signed release" Formula/svrngs.rb')
    print(f"    git -C {FORMULA.parent.parent} push origin main")


if __name__ == "__main__":
    main(*sys.argv[1:]) if len(sys.argv) == 2 else sys.exit(__doc__.strip())
