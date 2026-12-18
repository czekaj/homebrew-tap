# Each Botmop release replaces this file. To change it, edit scripts/formula.sh
# in https://github.com/czekaj/botmop.
class Botmop < Formula
  desc "Reclaim space from idle Git worktrees used by coding agents"
  homepage "https://github.com/czekaj/botmop"
  version "0.2.3"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.2.3/botmop-0.2.3-aarch64-apple-darwin.tar.gz"
      sha256 "ec61999c9f9cd0031381bbe270f0375f9370a95acb559fab598865229c43aacf"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.2.3/botmop-0.2.3-x86_64-apple-darwin.tar.gz"
      sha256 "7d4936ffff9625b503d1db01d0f2d1aacf3193e5b23205036ac788e6601683a3"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.2.3/botmop-0.2.3-aarch64-unknown-linux-musl.tar.gz"
      sha256 "e6e7a55c8c5c006c62357606df1af625c6880d912ec9f48bc41397f677d49943"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.2.3/botmop-0.2.3-x86_64-unknown-linux-musl.tar.gz"
      sha256 "e246536d1c3f7f178b85e8a548de4257ec6b7ec7c73e9809d5102fee9fc62c73"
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
