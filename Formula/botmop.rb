# Each Botmop release replaces this file. To change it, edit scripts/formula.sh
# in https://github.com/czekaj/botmop.
class Botmop < Formula
  desc "Reclaim space from idle Git worktrees used by coding agents"
  homepage "https://github.com/czekaj/botmop"
  version "0.3.15"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.15/botmop-0.3.15-aarch64-apple-darwin.tar.gz"
      sha256 "c89554712ecfd2eb8dd92542ad579fd07abf486db0a01a388357596e2ea75a2b"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.15/botmop-0.3.15-x86_64-apple-darwin.tar.gz"
      sha256 "6d70bfdf5bd1857df6c6d2db046b183f478f99e9ef463b4b2d4f6fa215c65c5c"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.15/botmop-0.3.15-aarch64-unknown-linux-musl.tar.gz"
      sha256 "0947902d6527e788a8ebdae03a2b70acbc8adecff7c22eee7c681c62eeb6a030"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.15/botmop-0.3.15-x86_64-unknown-linux-musl.tar.gz"
      sha256 "5d3a5be6480eb25ec78e540b6542a51fcda309a08c31fc52c6cd6bbd9c5f8e8d"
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
