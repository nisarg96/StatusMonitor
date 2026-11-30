import Foundation
import Testing
@testable import StatusMonitorCore

@MainActor
@Suite("SettingsViewModel alert values and login item")
struct SettingsViewModelAlertAndLoginTests {
    private struct RegistrationFailure: LocalizedError {
        var errorDescription: String? { "Operation not permitted" }
    }

    private func makeViewModel(loginItem: LoginItemService? = nil) -> SettingsViewModel {
        SettingsViewModel(repository: InMemorySettingsRepository(), loginItem: loginItem)
    }

    @Test("a negative alert value is clamped to zero for every item")
    func negativeClamped() {
        let viewModel = makeViewModel()
        viewModel.setAlertDisplayValue(.cpu, -5)
        #expect(viewModel.settings.itemConfig(for: .cpu).alertAbove == 0)
        viewModel.setAlertDisplayValue(.network, -5)
        #expect(viewModel.settings.itemConfig(for: .network).alertAbove == 0)
        #expect(viewModel.alertDisplayValue(.network) == 0)
    }

    @Test("default alerts: 80 percent, 90 degrees, 500 MB/s for disk, 50 MB/s for network")
    func defaultAlerts() {
        #expect(SettingsViewModel.defaultAlert(for: .cpu) == 80)
        #expect(SettingsViewModel.defaultAlert(for: .thermal) == 90)
        #expect(SettingsViewModel.defaultAlert(for: .disk) == 500 * 1_048_576)
        #expect(SettingsViewModel.defaultAlert(for: .network) == 50 * 1_048_576)
    }

    @Test("turning the login item off updates the toggle from the system state")
    func loginItemOff() {
        let login = FakeLoginItem()
        login.enabled = true
        let viewModel = makeViewModel(loginItem: login)
        #expect(viewModel.opensAtLogin)
        viewModel.setOpensAtLogin(false)
        #expect(!viewModel.opensAtLogin)
        #expect(viewModel.loginItemError == nil)
    }

    @Test("a later success clears the earlier login item error")
    func loginItemErrorCleared() {
        let login = FakeLoginItem()
        login.failure = RegistrationFailure()
        let viewModel = makeViewModel(loginItem: login)
        viewModel.setOpensAtLogin(true)
        #expect(viewModel.loginItemError?.contains("Operation not permitted") == true)
        #expect(!viewModel.opensAtLogin)

        login.failure = nil
        viewModel.setOpensAtLogin(true)
        #expect(viewModel.loginItemError == nil)
        #expect(viewModel.opensAtLogin)
    }
}
