# Each Botmop release replaces this file. To change it, edit scripts/formula.sh
# in https://github.com/czekaj/botmop.
class Botmop < Formula
  desc "Reclaim space from idle Git worktrees used by coding agents"
  homepage "https://github.com/czekaj/botmop"
  version "0.2.5"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.2.5/botmop-0.2.5-aarch64-apple-darwin.tar.gz"
      sha256 "9e177de3b0fec83979956dc0094fc5559a4a47c355295be1834ff806c76c9936"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.2.5/botmop-0.2.5-x86_64-apple-darwin.tar.gz"
      sha256 "6cb37c8411da7d54c8b266e2422e68a05e1db189742f827840de0cd8dba2b65a"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/czekaj/botmop/releases/download/v0.2.5/botmop-0.2.5-aarch64-unknown-linux-musl.tar.gz"
      sha256 "a36f6bebd2c6b6dcec2c181871a6519f8baf15d3bdd7a726a30860abd7608d2a"
    end
    on_intel do
      url "https://github.com/czekaj/botmop/releases/download/v0.2.5/botmop-0.2.5-x86_64-unknown-linux-musl.tar.gz"
      sha256 "02ffdf043b3174983c3bf0d44a9842d05293f752abe0e1400b8028ca5ef1ce31"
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
