# Each Botmop release replaces this file. To change it, edit scripts/formula.sh
# in https://github.com/czekaj/botmop.
class Botmop < Formula
  desc "Reclaim space from idle Git worktrees used by coding agents"
  homepage "https://github.com/czekaj/botmop"
  version "0.3.21"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.21/botmop-0.3.21-aarch64-apple-darwin.tar.gz"
      sha256 "e3e36d85f452dc23e8bc8ec387befc537aaa76647c3e87d08c7a3749c73c8bd2"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.21/botmop-0.3.21-x86_64-apple-darwin.tar.gz"
      sha256 "026dbad979ef32888bb376a99c1b87962921adf105730d648d5759b0f050062c"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.21/botmop-0.3.21-aarch64-unknown-linux-musl.tar.gz"
      sha256 "edee560772cf2adb41965e9d8c3eb4daf0ff397a9a756145f87eefb1a82522df"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.21/botmop-0.3.21-x86_64-unknown-linux-musl.tar.gz"
      sha256 "ff4e34c71687b5fce195e990da07f6e02395b346329c7c7689d7753bd626f31e"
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
