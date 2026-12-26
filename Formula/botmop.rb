# Each Botmop release replaces this file. To change it, edit scripts/formula.sh
# in https://github.com/czekaj/botmop.
class Botmop < Formula
  desc "Reclaim space from idle Git worktrees used by coding agents"
  homepage "https://github.com/czekaj/botmop"
  version "0.3.24"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.24/botmop-0.3.24-aarch64-apple-darwin.tar.gz"
      sha256 "a08981211605244d3b28545bf30c090bb6ec72f1e55647cbf7dc96f3074a5fef"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.24/botmop-0.3.24-x86_64-apple-darwin.tar.gz"
      sha256 "9209a73dbf6160203e81d53bb9dd4a962b3e558c58907ac9cad8d680a3732ba4"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.24/botmop-0.3.24-aarch64-unknown-linux-musl.tar.gz"
      sha256 "fc86f934fed325df93e44d664b437a46238b7c68b377b55e2dcb26169bc0a768"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.24/botmop-0.3.24-x86_64-unknown-linux-musl.tar.gz"
      sha256 "b9f1233791e7def0927cf395fc10845ed68ffff10ba48498602f0e28053c71e2"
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
