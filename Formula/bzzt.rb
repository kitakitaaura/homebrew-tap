class Bzzt < Formula
  desc "Makes a MacBook's trackpad vibrate with whatever the Mac is playing"
  homepage "https://github.com/kitakitaaura/bzzt"
  url "https://github.com/kitakitaaura/bzzt/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "b5b51a34883330dda4d1c29ab51ac2633d927a04218acc593da2dac673098e5d"
  license "MIT"
  head "https://github.com/kitakitaaura/bzzt.git", branch: "main"

  depends_on macos: :sonoma

  def install
    # Homebrew's build can't reach the keychain, so this never looks for a certificate there.
    system "make", "install", "PREFIX=#{prefix}", "SIGNER=-"
  end

  service do
    run [opt_bin/"bzzt", "listen"]
    environment_variables BZZT_AT_LOGIN: "1"
    keep_alive successful_exit: false
    process_type :interactive
    throttle_interval 30
  end

  def caveats
    <<~EOS
      Run `bzzt listen`, play something with bass, and rest a finger on the trackpad.
      macOS will ask whether bzzt may record your Mac's sound. Say yes. It may ask again after an update.
      `bzzt listen` needs macOS 14.2 or later.
    EOS
  end

  test do
    assert_match "usage: bzzt", shell_output("#{bin}/bzzt --help")
    system "/usr/bin/codesign", "--verify", bin/"bzzt"
  end
end
