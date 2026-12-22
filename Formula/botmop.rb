# Each Botmop release replaces this file. To change it, edit scripts/formula.sh
# in https://github.com/czekaj/botmop.
class Botmop < Formula
  desc "Reclaim space from idle Git worktrees used by coding agents"
  homepage "https://github.com/czekaj/botmop"
  version "0.3.12"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.12/botmop-0.3.12-aarch64-apple-darwin.tar.gz"
      sha256 "7edf57b3c650c59ef5d7d8c427da7fe7dabf0c2dd3676be4a795f1b5f517abcb"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.12/botmop-0.3.12-x86_64-apple-darwin.tar.gz"
      sha256 "650277a5348f8457f651c5d167a11a94ec84df930c3db53906fde9acb42516ed"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.12/botmop-0.3.12-aarch64-unknown-linux-musl.tar.gz"
      sha256 "6ede5f0d2e144a47878b7e5492ca9c553ea4cdada982b4b59f2c7525ee2699c4"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.12/botmop-0.3.12-x86_64-unknown-linux-musl.tar.gz"
      sha256 "054a354c11657405a3b2eb4d8d5babfad23460331a34da7ead43e7a1c5642860"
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
