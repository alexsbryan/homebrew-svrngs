# homebrew-svrngs

[svrngs](https://github.com/alexsbryan/svrngs) for Homebrew, on macOS and Linux.

    brew install alexsbryan/svrngs/svrngs

Then run `svrngs`: your home page opens, where you join a group from its
link or start one.

Type the whole name to install. Homebrew asks you to trust a tap that is
not its own, and the whole name is how you say so. After that,
`brew upgrade svrngs` updates it. If you uninstall svrngs, Homebrew forgets
that trust, so install it again by the whole name.

The formula installs the programs from svrngs's signed release as they
were released. Each checksum in it is that file's line in the release's
`SHA256SUMS`.

## At a svrngs release

Once the release is signed and on GitHub, from this repository:

    ./bump.py 1.16.0

It downloads that release's `SHA256SUMS` and `SHA256SUMS.sshsig`, checks
with `ssh-keygen` that the svrngs release key signed the sums, and writes
the formula's four URLs and checksums from them. It refuses, and leaves
the formula as it was, if the signature is not the release key's or a
file's line is missing. It needs `gh`, `ssh-keygen` and Python 3. It
commits and pushes nothing: it prints the three git commands for you to
run.
