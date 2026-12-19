# Each Botmop release replaces this file. To change it, edit scripts/formula.sh
# in https://github.com/czekaj/botmop.
class Botmop < Formula
  desc "Reclaim space from idle Git worktrees used by coding agents"
  homepage "https://github.com/czekaj/botmop"
  version "0.3.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.0/botmop-0.3.0-aarch64-apple-darwin.tar.gz"
      sha256 "3f2e2c216ff444349305c5ff5b211fd0f9ee49359743985d811b8d5d8bcc7e41"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.0/botmop-0.3.0-x86_64-apple-darwin.tar.gz"
      sha256 "753758344fb56b552e543d8af67fc9e4c20d3c1d5b1c2db387493f17d5a6ecc9"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.0/botmop-0.3.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "753b050d3c214146f401de9df9abf764e4012c6411aa51690b98911342f550a2"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.0/botmop-0.3.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "04e7b9eba6d89309a246782807e1802f31b14082507fcfb3fa6ec924cbac40a0"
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
