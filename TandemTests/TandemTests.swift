import Testing
@testable import Tandem

// Placeholder so the target builds and CI proves the test setup works.
// Delete it when the first real view model test lands.
@Test func appModuleLoads() {
    #expect(String(describing: TandemApp.self) == "TandemApp")
}
