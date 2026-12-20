class Cinder < Formula
  desc "Heterogeneous Apple Silicon Metal 4 + AMD RDNA LLM inference engine for macOS"
  homepage "https://github.com/trozzelle/cinder"
  url "https://github.com/trozzelle/cinder/releases/download/v0.2.4/cinder-0.2.4-macos-arm64.tar.gz"
  sha256 "f8b1e3b760159314c54e5f23feba29a1c4bcf03ce634bbb49380a85046abd240"
  version "0.2.4"
  # Original Cinder source is MIT; prebuilt r9700_ops.hsaco links NCSA ROCm device
  # bitcode via macrdna-hipcc. See share/cinder/licenses/.
  license "MIT"

  depends_on macos: :sequoia
  depends_on arch: :arm64
  depends_on "trozzelle/tap/macrdna"
  preserve_rpath

  def install
    libexec.install Dir["*"]
    (libexec/"lib").mkpath
    (libexec/"lib").install_symlink Formula["trozzelle/tap/macrdna"].opt_libexec/"lib/libmacrdna_metal.dylib"
    bin.install_symlink libexec/"bin/cinder" => "cinder"
  end

  def caveats
    <<~EOS
      Apple Silicon Metal-only inference works immediately:
        cinder chat mlx-community/Qwen3-8B-4bit
        cinder serve mlx-community/Qwen3-8B-4bit

      For Thunderbolt 5 AMD RDNA eGPU modes (SIP stays enabled):
        macrdna setup
        cinder doctor
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cinder --version")
    assert_match "Usage: cinder doctor", shell_output("#{bin}/cinder doctor --help")
    assert_match "Usage:", shell_output("#{libexec}/libexec/cinder/cinder-infer --help")
    assert_match "Usage:", shell_output("#{libexec}/libexec/cinder/cinder-serve --help")
  end
end
