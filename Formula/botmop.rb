# Each Botmop release replaces this file. To change it, edit scripts/formula.sh
# in https://github.com/czekaj/botmop.
class Botmop < Formula
  desc "Reclaim space from idle Git worktrees used by coding agents"
  homepage "https://github.com/czekaj/botmop"
  version "0.3.3"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.3/botmop-0.3.3-aarch64-apple-darwin.tar.gz"
      sha256 "855aed37324a1d99edd5e978ec9ce3828d35fc8d71bcdb70f22dd70678abeb71"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.3/botmop-0.3.3-x86_64-apple-darwin.tar.gz"
      sha256 "65d3449f402c7b4dd87dc0396a86cae4dde2e81a89b0f56f4de6c64400434c21"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.3/botmop-0.3.3-aarch64-unknown-linux-musl.tar.gz"
      sha256 "79e73566ece8100df858539f44866dd99590e7d7ded6cf88c59661f97bc371f2"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.3/botmop-0.3.3-x86_64-unknown-linux-musl.tar.gz"
      sha256 "679ede3fcbba7d1cc7a0bb8d7a8d0177c7633e8f229ecffd044cf3454a267094"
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
