# Each Botmop release replaces this file. To change it, edit scripts/formula.sh
# in https://github.com/czekaj/botmop.
class Botmop < Formula
  desc "Reclaim space from idle Git worktrees used by coding agents"
  homepage "https://github.com/czekaj/botmop"
  version "0.3.2"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.2/botmop-0.3.2-aarch64-apple-darwin.tar.gz"
      sha256 "ec0a6e2b4cdff43c085d57fc16088828523c75463bff43b743177e0038ad1699"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.2/botmop-0.3.2-x86_64-apple-darwin.tar.gz"
      sha256 "88aa83f31ff4a98734b4fdfa427790525ac01f9eb20b3d59154fe808e6b1661d"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.2/botmop-0.3.2-aarch64-unknown-linux-musl.tar.gz"
      sha256 "f23330909c58a1e08637f9d0d3ef8b1a156bf87a64e61dd7df7240d1608e0c6d"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.2/botmop-0.3.2-x86_64-unknown-linux-musl.tar.gz"
      sha256 "ea06a8a886572194b1b42ce80a2f6b677c85d054db156286749a1943af923906"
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
