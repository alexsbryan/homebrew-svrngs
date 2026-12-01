# svrngs from its signed GitHub Release: the programs scripts/build-release.sh
# builds, kept as released. Each sha256 is that file's line in the release's
# SHA256SUMS.
class Svrngs < Formula
  desc "Keep what your group shares on your own computers"
  homepage "https://github.com/alexsbryan/svrngs"
  license "AGPL-3.0-or-later"

  on_macos do
    on_arm do
      url "https://github.com/alexsbryan/svrngs/releases/download/v1.16.0/svrngs-darwin-aarch64.tar.gz"
      sha256 "c22da2cd47bc6bf5bdc89cd1d18c33b6221cf9230dde1b29bcee848023047ac0"
    end
    on_intel do
      url "https://github.com/alexsbryan/svrngs/releases/download/v1.16.0/svrngs-darwin-x86_64.tar.gz"
      sha256 "8455d026f5d4a1d8c6c269c30965a745abc426021ea34391c8983679adef3078"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/alexsbryan/svrngs/releases/download/v1.16.0/svrngs-linux-aarch64.tar.gz"
      sha256 "b4b2e2933344039eb00efc06c2086319f7c3d8fd47ef41d40c0a5d9203faa8f9"
    end
    on_intel do
      url "https://github.com/alexsbryan/svrngs/releases/download/v1.16.0/svrngs-linux-x86_64.tar.gz"
      sha256 "5a44191510494083f48365c4bb1478d904800d1f83b85db372b5ad8a6b0c7cb0"
    end
  end

  def install
    bin.install "svrngs", "svrngs-keeper"
    # svrngs reads this beside itself, bin/../lib/svrngs/updated-by, and then
    # never replaces itself: `svrngs update` says its first line
    # (crates/svrngs-node/src/update.rs, UPDATED_BY and packaged).
    (lib/"svrngs/updated-by").write <<~EOS
      Homebrew installed this svrngs, so update it there: brew upgrade svrngs
    EOS
  end

  def caveats
    <<~EOS
      Run svrngs next: it opens your home page, where you join a group from
      its link or start one.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/svrngs --version")
    assert_predicate bin/"svrngs-keeper", :executable?
    assert_match "brew upgrade svrngs", shell_output("#{bin}/svrngs update")
  end
end
