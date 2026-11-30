# typed: strict
# frozen_string_literal: true

# Builds StatusMonitor from the pinned source archive. No Apple signing account is needed.
class Statusmonitor < Formula
  desc "Menu bar monitor for CPU, RAM, network, disk, GPU, battery and temperature"
  homepage "https://github.com/nisarg96/StatusMonitor"
  url "https://github.com/nisarg96/StatusMonitor/archive/0dab8d0e30b3497d1928ab8cace9a60d83eb4d9b.tar.gz"
  version "0.1.0"
  sha256 "6885dd11b0c675dfc43a94d75adba0b66e3044b575306770432684f10f067110"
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
