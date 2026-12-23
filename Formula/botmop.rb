# Each Botmop release replaces this file. To change it, edit scripts/formula.sh
# in https://github.com/czekaj/botmop.
class Botmop < Formula
  desc "Reclaim space from idle Git worktrees used by coding agents"
  homepage "https://github.com/czekaj/botmop"
  version "0.3.14"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.14/botmop-0.3.14-aarch64-apple-darwin.tar.gz"
      sha256 "db129488c11a636379826595beb0f41c871a7837fccd2f81a3b07434b522fe5a"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.14/botmop-0.3.14-x86_64-apple-darwin.tar.gz"
      sha256 "56d84a046651096dc583680c6c103253933a1de9311ac0d9adcc4972a9793d17"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.14/botmop-0.3.14-aarch64-unknown-linux-musl.tar.gz"
      sha256 "658237ef78c4c3760898769d1532c1a7cb5ccbf3de6f2a979c4432efbb42addc"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.14/botmop-0.3.14-x86_64-unknown-linux-musl.tar.gz"
      sha256 "a98fc1078c7d66b7e381bea8c2458fc0a1ea9b034b70e34fa594af8f2213cca5"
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
