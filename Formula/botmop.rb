# Each Botmop release replaces this file. To change it, edit scripts/formula.sh
# in https://github.com/czekaj/botmop.
class Botmop < Formula
  desc "Reclaim space from idle Git worktrees used by coding agents"
  homepage "https://github.com/czekaj/botmop"
  version "0.3.23"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.23/botmop-0.3.23-aarch64-apple-darwin.tar.gz"
      sha256 "71bd6143b0afe0def5027f9234d47567be132d0c029c93ec0de91643a46e3802"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.23/botmop-0.3.23-x86_64-apple-darwin.tar.gz"
      sha256 "20ebf97d3f419f746e901340fde37201a43ed38e6e0e56c4c8ea56d4ffe2bed1"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.23/botmop-0.3.23-aarch64-unknown-linux-musl.tar.gz"
      sha256 "1b0764891a33382918805a55c56370552386ae9cb31a5517579ebeeb8ed10aa2"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.23/botmop-0.3.23-x86_64-unknown-linux-musl.tar.gz"
      sha256 "3b8f6f4b3b8d5d2d05a3cbc58f49922edb8511334fb130f463869e5d2cf4a680"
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
