# Each Botmop release replaces this file. To change it, edit scripts/formula.sh
# in https://github.com/czekaj/botmop.
class Botmop < Formula
  desc "Reclaim space from idle Git worktrees used by coding agents"
  homepage "https://github.com/czekaj/botmop"
  version "0.3.7"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.7/botmop-0.3.7-aarch64-apple-darwin.tar.gz"
      sha256 "30f9721d43009bf1ab803d52dff2b710e5d823e0910e66cc0f8b3794c5c92a05"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.7/botmop-0.3.7-x86_64-apple-darwin.tar.gz"
      sha256 "d8177ae5234126e15461deb87d367cc69946e780b51f7fd7310753aa6d232f1b"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.7/botmop-0.3.7-aarch64-unknown-linux-musl.tar.gz"
      sha256 "868cd70b7b709421290abc9b9f285b5c32bc3fc2c9d9b686780e115271980d5b"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.7/botmop-0.3.7-x86_64-unknown-linux-musl.tar.gz"
      sha256 "6d56bf97fd73a6dcfd64ed43b97ef3edb77b291b18fff678a087db65b4675212"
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
