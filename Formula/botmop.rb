# Each Botmop release replaces this file. To change it, edit scripts/formula.sh
# in https://github.com/czekaj/botmop.
class Botmop < Formula
  desc "Reclaim space from idle Git worktrees used by coding agents"
  homepage "https://github.com/czekaj/botmop"
  version "0.3.22"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.22/botmop-0.3.22-aarch64-apple-darwin.tar.gz"
      sha256 "f4678b1c8a994c283fab80f087a848008cebda13d73f96f6ff9421a09edc3179"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.22/botmop-0.3.22-x86_64-apple-darwin.tar.gz"
      sha256 "3db2e09a79fed7c55a0d4889c4f55c597f601b0515a85703600ffbfc27e6d8f7"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.22/botmop-0.3.22-aarch64-unknown-linux-musl.tar.gz"
      sha256 "e36c8ba08b03f5feb96855b08dad98686baaa056ccd0847877f61920ce6f06e3"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.22/botmop-0.3.22-x86_64-unknown-linux-musl.tar.gz"
      sha256 "9c521151369f5dc59b9f65d0ee6b510c3e4b0658b5003a51432c329636ab9e63"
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
