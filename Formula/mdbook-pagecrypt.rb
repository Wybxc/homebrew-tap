class MdbookPagecrypt < Formula
  desc "Password-protect sites built with mdBook"
  homepage "https://github.com/Wybxc/mdbook-pagecrypt"
  url "https://github.com/Wybxc/mdbook-pagecrypt/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "26d1a6373a96db40d6dc66497bdcff337786f48d80ceaf2eb1e55a9c6525ba7a"
  license "MPL-2.0"

  depends_on "rust" => :build
  depends_on "mdbook"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    (testpath/"book.toml").write <<~TOML
      [book]
      title = "PageCrypt test"

      [output.pagecrypt]
      password = "brew-test"
    TOML
    (testpath/"src/SUMMARY.md").write "# Summary\n\n- [Chapter](chapter.md)\n"
    (testpath/"src/chapter.md").write "# Hello from PageCrypt\n"
    ENV.prepend_path "PATH", bin
    system "mdbook", "build"
    html = (testpath/"book/chapter.html").read
    assert_match(/type=["']?password\b/, html)
    refute_includes html, "Hello from PageCrypt"
  end
end
