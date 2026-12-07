class Macrdna < Formula
  desc "Zero-SIP userspace AMD RDNA GPU driver, SDK, and runtimes for Apple Silicon Macs over Thunderbolt"
  homepage "https://github.com/trozzelle/macrdna"
  url "https://github.com/trozzelle/macrdna/releases/download/v0.2.0/macrdna-0.2.0-macos-arm64.tar.gz"
  sha256 "33637c7a79e67184a1d816b656e03ed2893f8a57fc32a7d7d0ede2d39d799d95"
  version "0.2.0"
  # Original macrdna source is MIT; the prebuilt archive bundles GPL-2.0-only macrdnad,
  # Apache-2.0 WITH LLVM-exception libamdhip64, MIT Mesa RADV (libvulkan_radeon),
  # NCSA ROCm device libs and HSA runtime (libhsa-runtime64), and redistributable
  # AMD microcode firmware (LICENSE.amdgpu). See share/macrdna/licenses/.
  license :cannot_represent

  depends_on macos: :sequoia
  depends_on arch: :arm64

  def install
    libexec.install Dir["*"]
    bin.install_symlink libexec/"bin/macrdna" => "macrdna"
    bin.install_symlink libexec/"bin/macrdna-stat" => "macrdna-stat"
    bin.install_symlink libexec/"bin/macrdna-hipcc" => "macrdna-hipcc"
  end

  def caveats
    <<~EOS
      Run the guided setup (installs TinyGPU.app, activates DriverKit, and configures the background service):
        macrdna setup

      Build against the SDK:
        eval "$(macrdna sdk env)"

      Optional apps (llama.cpp, stable-diffusion.cpp, loom-serve) are opt-in:
        macrdna app install llama
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/macrdna version")
    assert_predicate libexec/"lib/pkgconfig/macrdna-metal.pc", :exist?
  end
end
