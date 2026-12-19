# Each Botmop release replaces this file. To change it, edit scripts/formula.sh
# in https://github.com/czekaj/botmop.
class Botmop < Formula
  desc "Reclaim space from idle Git worktrees used by coding agents"
  homepage "https://github.com/czekaj/botmop"
  version "0.2.6"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.2.6/botmop-0.2.6-aarch64-apple-darwin.tar.gz"
      sha256 "fe388b18eebcb6217035f6749ee8ef9c9a0b85eb3c0b69caaf88c513fbc79f69"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.2.6/botmop-0.2.6-x86_64-apple-darwin.tar.gz"
      sha256 "105c109f60b8e23fabb382f58f1dffb7d868d6fc5b42943f5958f60d1fc6bd04"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.2.6/botmop-0.2.6-aarch64-unknown-linux-musl.tar.gz"
      sha256 "078d8b48af6093eaf294321753ec1e3baf1dd1db797d84abde1dd6ab105f1b54"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.2.6/botmop-0.2.6-x86_64-unknown-linux-musl.tar.gz"
      sha256 "fec29df5947748979093ab17a731873bcc51f044adf708b2a6aec63599a89dac"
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
