# svrngs from its signed GitHub Release: the programs scripts/build-release.sh
# builds, kept as released. Each sha256 is that file's line in the release's
# SHA256SUMS.
class Svrngs < Formula
  desc "Keep what your group shares on your own computers"
  homepage "https://github.com/alexsbryan/svrngs"
  license "AGPL-3.0-or-later"

  on_macos do
    on_arm do
      url "https://github.com/alexsbryan/svrngs/releases/download/v1.15.0/svrngs-darwin-aarch64.tar.gz"
      sha256 "56bae289383b3e377df011d2f294ad3acfe0fa6084bc8836b68cbb0d573097c9"
    end
    on_intel do
      url "https://github.com/alexsbryan/svrngs/releases/download/v1.15.0/svrngs-darwin-x86_64.tar.gz"
      sha256 "5194292697bbeacbfe74ab98240401c88f422e064e40c14162a67997b7fac9ab"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/alexsbryan/svrngs/releases/download/v1.15.0/svrngs-linux-aarch64.tar.gz"
      sha256 "55ec55595c2f6429518cca0e205255646c1eb68caede39d59fbf9260c4d8db5c"
    end
    on_intel do
      url "https://github.com/alexsbryan/svrngs/releases/download/v1.15.0/svrngs-linux-x86_64.tar.gz"
      sha256 "c14e97b7c88ba1108228ac41aa889710c3877704d84549f269a4a46a1e883f0d"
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
