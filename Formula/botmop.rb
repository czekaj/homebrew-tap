# Each Botmop release replaces this file. To change it, edit scripts/formula.sh
# in https://github.com/czekaj/botmop.
class Botmop < Formula
  desc "Reclaim space from idle Git worktrees used by coding agents"
  homepage "https://github.com/czekaj/botmop"
  version "0.3.17"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.17/botmop-0.3.17-aarch64-apple-darwin.tar.gz"
      sha256 "a070cdcf84559a7784bd43f2b4a1cd645e82f612259b299846e062364abc51be"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.17/botmop-0.3.17-x86_64-apple-darwin.tar.gz"
      sha256 "d8b4b7061c28168efb452251f90f7f0633b9c52378afd0a8370e284fefe04f11"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.17/botmop-0.3.17-aarch64-unknown-linux-musl.tar.gz"
      sha256 "b19a60a6fb6f6e4e2940a269ee1d58208f30555f6911526179894d4b1ba118a2"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.17/botmop-0.3.17-x86_64-unknown-linux-musl.tar.gz"
      sha256 "4bb0ac956f0b1f49ef48accbde8bd7f9b489b7e8116da2d69a300039afc36115"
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
