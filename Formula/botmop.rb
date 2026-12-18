# Each Botmop release replaces this file. To change it, edit scripts/formula.sh
# in https://github.com/czekaj/botmop.
class Botmop < Formula
  desc "Reclaim space from idle Git worktrees used by coding agents"
  homepage "https://github.com/czekaj/botmop"
  version "0.2.4"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.2.4/botmop-0.2.4-aarch64-apple-darwin.tar.gz"
      sha256 "2073713b42ce9e46c3c22ac4b036584f7a39a3e6c27e3a4616a744e8490d7d4f"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.2.4/botmop-0.2.4-x86_64-apple-darwin.tar.gz"
      sha256 "b46666770da5650373bf799cd0cde04bf480955b51a7f962061a83be19841e33"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.2.4/botmop-0.2.4-aarch64-unknown-linux-musl.tar.gz"
      sha256 "68f70fc13122756383bfba02051db0dc374b7a2b92f779ddc0194ad1b0673578"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.2.4/botmop-0.2.4-x86_64-unknown-linux-musl.tar.gz"
      sha256 "e30b7cd5cbe7d511b67a5f36fa67f04f8ecfbc283fbb25b6217639b9d22af777"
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
