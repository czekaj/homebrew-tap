# Each Botmop release replaces this file. To change it, edit scripts/formula.sh
# in https://github.com/czekaj/botmop.
class Botmop < Formula
  desc "Reclaim space from idle Git worktrees used by coding agents"
  homepage "https://github.com/czekaj/botmop"
  version "0.3.18"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.18/botmop-0.3.18-aarch64-apple-darwin.tar.gz"
      sha256 "1514d2ed10a55102abee4f0a08c533de3343b0bf7e4e6196aec1178e662edf92"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.18/botmop-0.3.18-x86_64-apple-darwin.tar.gz"
      sha256 "fa337c77db7d0cac48536489c899c46f3cafa8c697c2477b945127b72c84ae37"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.18/botmop-0.3.18-aarch64-unknown-linux-musl.tar.gz"
      sha256 "b44d8d50257cfaa914fce0a2e55f006bb8e627c256aefc36932ad6bd5e27a4e4"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.18/botmop-0.3.18-x86_64-unknown-linux-musl.tar.gz"
      sha256 "79b45b406ba8cb953df7fe17be737ea667c95ee7e3d4d4e1303df4aabd175060"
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
