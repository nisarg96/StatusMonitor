import AppKit
import Foundation
import StatusMonitorCore

let dumpSamplesParse = DumpSamplesArguments.parse(CommandLine.arguments)
let snapshotParse = SnapshotArguments.parse(CommandLine.arguments)

if case .failure(let error) = dumpSamplesParse {
    FileHandle.standardError.write(Data((error.message + "\n").utf8))
    exit(2)
}
if case .failure(let error) = snapshotParse {
    FileHandle.standardError.write(Data((error.message + "\n").utf8))
    exit(2)
}

if SpeedTestArguments.isRequested(CommandLine.arguments) {
    exit(SpeedTestCommand.run(port: CompositionRoot.speedTestPort()))
}

switch dumpSamplesParse {
case .success(nil):
    break
case .success(let count?):
    let dependencies = CompositionRoot.sampleDumpDependencies()
    SampleDumpCommand.run(count: count, sources: dependencies.sources, settings: dependencies.settings)
    exit(0)
case .failure(let error):
    FileHandle.standardError.write(Data((error.message + "\n").utf8))
    exit(2)
}

switch snapshotParse {
case .success(nil):
    break
case .success(let folder?):
    do {
        try MainActor.assumeIsolated {
            try SnapshotCommand.run(folder: folder, root: SnapshotCommand.makeRoot())
        }
        exit(0)
    } catch {
        FileHandle.standardError.write(Data(("--snapshot failed: \(error.localizedDescription)\n").utf8))
        exit(1)
    }
case .failure(let error):
    FileHandle.standardError.write(Data((error.message + "\n").utf8))
    exit(2)
}

MainActor.assumeIsolated {
    let app = NSApplication.shared
    // Accessory policy: no Dock icon and no app menu. LSUIElement in Info.plist does the same for the bundle.
    app.setActivationPolicy(.accessory)
    let appDelegate = AppDelegate()
    app.delegate = appDelegate
    app.run()
}
