import Testing

@testable import Kaasu

struct MailConnectingTests {
    /// The sample never makes up an address.
    @Test func theSampleConnectsWithNoAddress() async {
        #expect(await SampleMailConnector(wait: .zero).connect() == .connected(address: nil))
    }

    @Test(arguments: [MailOutcome.cancelled, .permissionMissing, .failed])
    func theSampleGivesTheAnswerItIsAskedFor(outcome: MailOutcome) async {
        #expect(await SampleMailConnector(outcome: outcome, wait: .zero).connect() == outcome)
    }

    /// Signing out while it connects stops it.
    @Test func stoppingTheSampleIsACancel() async {
        let task = Task { await SampleMailConnector(wait: .seconds(60)).connect() }
        task.cancel()
        #expect(await task.value == .cancelled)
    }

    @Test func onlyConnectedHasNoProblem() {
        #expect(MailOutcome.connected(address: nil).problem == nil)
        let problems = [MailOutcome.cancelled, .permissionMissing, .failed].compactMap(\.problem)
        #expect(Set(problems).count == 3)
    }
}
