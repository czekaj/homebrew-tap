# Each Botmop release replaces this file. To change it, edit scripts/formula.sh
# in https://github.com/czekaj/botmop.
class Botmop < Formula
  desc "Reclaim space from idle Git worktrees used by coding agents"
  homepage "https://github.com/czekaj/botmop"
  version "0.2.1"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.2.1/botmop-0.2.1-aarch64-apple-darwin.tar.gz"
      sha256 "ae489a46b258972cb2518d288ba57f26f7d5dc914016faf339fa81184ee47db0"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.2.1/botmop-0.2.1-x86_64-apple-darwin.tar.gz"
      sha256 "a66c4d167ce9f1fc6b939da1d85b6f2ca6209bc620f4ba0b85e0d6e91109702d"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.2.1/botmop-0.2.1-aarch64-unknown-linux-musl.tar.gz"
      sha256 "7eb079d87c4451e899d8c1ac13004b5b83fae5980c61d9ed14dcd55cbb47d33d"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.2.1/botmop-0.2.1-x86_64-unknown-linux-musl.tar.gz"
      sha256 "b946f7e78e35562c125c6c32446016810ae60295892b149a19b942bb0048b0df"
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
