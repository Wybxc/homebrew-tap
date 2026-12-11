class Aster < Formula
  desc "Typst-native static site generator"
  homepage "https://github.com/Wybxc/aster"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/Wybxc/aster/releases/download/v0.3.0/aster-aarch64-apple-darwin.tar.gz"
      sha256 "925af6fd34abe3ab5f117c07442e7fa0dd63d977b83db3aa081e9e8422e71b85"
    end
    on_intel do
      url "https://github.com/Wybxc/aster/releases/download/v0.3.0/aster-x86_64-apple-darwin.tar.gz"
      sha256 "5b890fdecd105545b5376d5f009bf76903ed6a211c3c55ea79629a77499ca031"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Wybxc/aster/releases/download/v0.3.0/aster-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "09ad9dfb814e86e8fc88a3953d7f103a86d3a464baade7a596e9dcb776e4495d"
    end
    on_intel do
      url "https://github.com/Wybxc/aster/releases/download/v0.3.0/aster-x86_64-unknown-linux-musl.tar.gz"
      sha256 "f746a5b43c8e160fad5d5b2508e3ba0abbd9da592a02b18c1fc564d21ff9d371"
    end
  end

  deny_network_access!

  def install
    bin.install "aster"
  end

  test do
    (testpath/"aster.toml").write ""
    (testpath/"pages/index.typ").write "Hello from Aster"
    system bin/"aster", "build"
    assert_match "Hello from Aster", (testpath/"dist/index.html").read
  end
end
