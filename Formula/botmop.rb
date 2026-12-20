# Each Botmop release replaces this file. To change it, edit scripts/formula.sh
# in https://github.com/czekaj/botmop.
class Botmop < Formula
  desc "Reclaim space from idle Git worktrees used by coding agents"
  homepage "https://github.com/czekaj/botmop"
  version "0.3.1"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.1/botmop-0.3.1-aarch64-apple-darwin.tar.gz"
      sha256 "8f4421eb53d83379aec4c13b343f88a315a3c6f5f6f1b9d351be735e8abd05d1"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.1/botmop-0.3.1-x86_64-apple-darwin.tar.gz"
      sha256 "e5dedb2fbfc92f20c232be23c1003d945957ba68bbf3c7b3fdf334272c34ad8a"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.1/botmop-0.3.1-aarch64-unknown-linux-musl.tar.gz"
      sha256 "6862e6dbb623275879387effd1c735bdadcdb7363f77c25726f0087eeac244e1"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.3.1/botmop-0.3.1-x86_64-unknown-linux-musl.tar.gz"
      sha256 "552074b34bb14681a82c9a87e5120234de710d33b5a0349f5ccb617f7cd51125"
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
