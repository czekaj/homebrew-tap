# Each Botmop release replaces this file. To change it, edit scripts/formula.sh
# in https://github.com/czekaj/botmop.
class Botmop < Formula
  desc "Reclaim space from idle Git worktrees used by coding agents"
  homepage "https://github.com/czekaj/botmop"
  version "0.3.8"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.8/botmop-0.3.8-aarch64-apple-darwin.tar.gz"
      sha256 "eb9e0106468b8bc5d84bed8cc42ff9949eaed9d6653cfe9e3a2f9e9587fa220e"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.8/botmop-0.3.8-x86_64-apple-darwin.tar.gz"
      sha256 "b1621c7fe61ca7392e7c90f703f985f7b2941dd8e2a5f316aa3aaa3c9375df50"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.8/botmop-0.3.8-aarch64-unknown-linux-musl.tar.gz"
      sha256 "5c7d2272e0cb1ff231c576a37484530ba47e32bb6b9b7b685f32a3168914ac8a"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.8/botmop-0.3.8-x86_64-unknown-linux-musl.tar.gz"
      sha256 "1877c67d5c6cf98960c4231b50f1b41d27c520b73da3e7682375e57f98c1071a"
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
