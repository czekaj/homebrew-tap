# Each Botmop release replaces this file. To change it, edit scripts/formula.sh
# in https://github.com/czekaj/botmop.
class Botmop < Formula
  desc "Reclaim space from idle Git worktrees used by coding agents"
  homepage "https://github.com/czekaj/botmop"
  version "0.3.9"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.9/botmop-0.3.9-aarch64-apple-darwin.tar.gz"
      sha256 "8d6cae07a87465c63475d07643787562b3c57a0e3bed47b050a8c9683e001163"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.9/botmop-0.3.9-x86_64-apple-darwin.tar.gz"
      sha256 "e8e67e4fd3b38d0e28e237f084c79e91db090c3e0c91b8cabae76e3c98ca6ca7"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.9/botmop-0.3.9-aarch64-unknown-linux-musl.tar.gz"
      sha256 "b0c94a5f76de63b613053c0fb67bbf519cc4ac6b2b9bc29761281ca2a26b78ab"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.9/botmop-0.3.9-x86_64-unknown-linux-musl.tar.gz"
      sha256 "f4ddc3b3b238e1d0dbc163cf148e89ab1c47b88c39d4518534e14302fc23a548"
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
