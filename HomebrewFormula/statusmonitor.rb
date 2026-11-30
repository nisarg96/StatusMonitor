# typed: strict
# frozen_string_literal: true

# Builds StatusMonitor from the pinned source archive. No Apple signing account is needed.
class Statusmonitor < Formula
  desc "Menu bar monitor for CPU, RAM, network, disk, GPU, battery and temperature"
  homepage "https://github.com/nisarg96/StatusMonitor"
  url "https://github.com/nisarg96/StatusMonitor/archive/13d11ddbefd7ec8713209743eed57bd07a111522.tar.gz"
  version "0.1.0"
  sha256 "9047cf8e1dada6c82e455e1015b37d9286695c955f61c05c4339d64ee6f6c662"
  license "MIT"
  head "https://github.com/nisarg96/StatusMonitor.git", branch: "main"

  depends_on macos: :ventura

  def install
    system "./compile.sh"
    prefix.install "build/StatusMonitor.app"
    (bin/"statusmonitor").write <<~EOS
      #!/bin/sh
      exec open "#{prefix}/StatusMonitor.app" "$@"
    EOS
  end

  def caveats
    <<~EOS
      Built on this Mac, so macOS does not quarantine the app and no Apple signature is needed.
      It is ad-hoc signed only.

      Start it with:
        statusmonitor

      Optional, to find it in Spotlight and Launchpad:
        ln -sfn "#{opt_prefix}/StatusMonitor.app" /Applications/StatusMonitor.app

      Building needs the Xcode Command Line Tools. If they are missing, run:
        xcode-select --install
    EOS
  end

  test do
    assert_path_exists prefix/"StatusMonitor.app/Contents/MacOS/StatusMonitor"
    system prefix/"StatusMonitor.app/Contents/MacOS/StatusMonitor", "--dump-samples", "2"
  end
end
