# Each Botmop release replaces this file. To change it, edit scripts/formula.sh
# in https://github.com/czekaj/botmop.
class Botmop < Formula
  desc "Reclaim space from idle Git worktrees used by coding agents"
  homepage "https://github.com/czekaj/botmop"
  version "0.3.11"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.11/botmop-0.3.11-aarch64-apple-darwin.tar.gz"
      sha256 "8a7c2d43a6f0eb7e2b5660fef527fb6e570be97a00823c5ff8dceb8fd64f410a"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.11/botmop-0.3.11-x86_64-apple-darwin.tar.gz"
      sha256 "ed41a06fa75579f8c58b0b798e76803e99dc2c6299f714055ff95abc7de8a45b"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.11/botmop-0.3.11-aarch64-unknown-linux-musl.tar.gz"
      sha256 "79334313bd95b221cc7e32fed3fdaada9bee43ebd94811fba4443404a6e63c0f"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.11/botmop-0.3.11-x86_64-unknown-linux-musl.tar.gz"
      sha256 "6875e8dfca31c5caa24825a41e6ff46d8faa512bb4b6ac1e53c3b480ac7a3870"
    end
  end

  head do
    url "https://github.com/czekaj/botmop.git", branch: "main"
    depends_on "rust" => :build
  end

  def install
    if build.head?
      system "cargo", "install", *std_cargo_args
    else
      bin.install "botmop"
    end
    generate_completions_from_executable(bin/"botmop", "completions")
  end

  test do
    system "git", "init", "-b", "main"
    (testpath/"README.md").write "Fixture"
    system "git", "add", "README.md"
    system "git", "-c", "user.name=Fixture", "-c", "user.email=test@example.invalid", "commit", "-m", "Fixture"
    report = JSON.parse(shell_output("#{bin}/botmop scan --repo . --json"))
    assert_equal 0, report.fetch("ready_bytes")
    assert_empty report.fetch("rows")
  end
end
