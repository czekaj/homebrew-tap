# Each Botmop release replaces this file. To change it, edit scripts/formula.sh
# in https://github.com/czekaj/botmop.
class Botmop < Formula
  desc "Reclaim space from idle Git worktrees used by coding agents"
  homepage "https://github.com/czekaj/botmop"
  version "0.3.16"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.16/botmop-0.3.16-aarch64-apple-darwin.tar.gz"
      sha256 "5b24dc0838b873e30cbcb25546e3ca58edc6790f8bea3a811e05f31f76a436e9"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.16/botmop-0.3.16-x86_64-apple-darwin.tar.gz"
      sha256 "33bb4c6c3ae85a2df82987335e2b82a1c5e486bda41b5d88e7f9c374175862b4"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.16/botmop-0.3.16-aarch64-unknown-linux-musl.tar.gz"
      sha256 "802da8e482da53d89ae51b7e5ade5ed529dbebc30042621d70bb336cd4494470"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.16/botmop-0.3.16-x86_64-unknown-linux-musl.tar.gz"
      sha256 "3526327c2bdd10f51f347ab513631a4ad2f4b81da9223537a435fbb839d5e508"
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
