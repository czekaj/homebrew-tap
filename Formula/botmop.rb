# Each Botmop release replaces this file. To change it, edit scripts/formula.sh
# in https://github.com/czekaj/botmop.
class Botmop < Formula
  desc "Reclaim space from idle Git worktrees used by coding agents"
  homepage "https://github.com/czekaj/botmop"
  version "0.3.13"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.13/botmop-0.3.13-aarch64-apple-darwin.tar.gz"
      sha256 "90d18dd1c9a94b702bca004192ba97b93922aab305ac8a582606da2911db2e12"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.13/botmop-0.3.13-x86_64-apple-darwin.tar.gz"
      sha256 "29d0b3b2ca1e185f0715633b4451dc9ca7d5164e24b5fab17a686584d3b1af74"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.13/botmop-0.3.13-aarch64-unknown-linux-musl.tar.gz"
      sha256 "6994c177c990c9d7d228a452b26809e870e9e8ff4daa8631416a77281dbc91bc"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.13/botmop-0.3.13-x86_64-unknown-linux-musl.tar.gz"
      sha256 "19e65d1f200060c8d542584ea768c49938dd05dd0e9b34bd5f058b826caba328"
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
