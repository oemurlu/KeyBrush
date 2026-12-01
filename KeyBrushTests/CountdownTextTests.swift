import Testing
@testable import KeyBrush

struct CountdownTextTests {
    @Test(arguments: [
        (0.0, "0:00"),
        (9.0, "0:09"),
        (8.2, "0:09"),
        (60.0, "1:00"),
        (245.0, "4:05"),
        (-3.0, "0:00"),
    ])
    func formatsMinutesAndSeconds(_ seconds: Double, _ expected: String) {
        #expect(CountdownText.string(for: seconds) == expected)
    }
}
