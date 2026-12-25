# Each Botmop release replaces this file. To change it, edit scripts/formula.sh
# in https://github.com/czekaj/botmop.
class Botmop < Formula
  desc "Reclaim space from idle Git worktrees used by coding agents"
  homepage "https://github.com/czekaj/botmop"
  version "0.3.19"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.19/botmop-0.3.19-aarch64-apple-darwin.tar.gz"
      sha256 "e88e2de920a900a7bc257650ef3479011f95ca6576ee58c212920a18a425f044"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.19/botmop-0.3.19-x86_64-apple-darwin.tar.gz"
      sha256 "c44735089c6d9bdf6bf89952810d681a15744a080f2b5a9c78d95299113df1d3"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.19/botmop-0.3.19-aarch64-unknown-linux-musl.tar.gz"
      sha256 "05efd45fb74e499b280c6158a3cf4ad0e486ab546bb806a9839cdf714ec8a4fb"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.19/botmop-0.3.19-x86_64-unknown-linux-musl.tar.gz"
      sha256 "63e47aa4c2c86a9f0bade598e05d655d5ec86a50ca47eab8d92e25d409e3f31f"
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

  def caveats
    <<~EOS
      Clean up finished Codex and Claude Code worktrees every hour:
        botmop on
      Before you uninstall Botmop, remove its background job:
        botmop off
    EOS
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
