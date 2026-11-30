import Combine

/**
 Holds whether the administrator-approval removal dialog is showing.

 A reference type keeps the flag in `@StateObject`, which the toolchain's SwiftUI macros support.
 */
final class RemovalConfirmation: ObservableObject {
    /// True while the confirmation dialog is shown.
    @Published var isPresented = false
}
