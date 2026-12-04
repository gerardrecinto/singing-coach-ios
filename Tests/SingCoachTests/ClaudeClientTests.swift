import XCTest
@testable import SingCoach

final class ClaudeClientTests: XCTestCase {
    private let analysis = VocalAnalysis(
        durationSeconds: 12.5,
        pitchHz: 220,
        pitchStability: 0.8,
        voicedRatio: 0.6,
        meanLoudnessDB: -18,
        dynamicRangeDB: 12,
        spectralCentroidHz: 1200
    )

    func testParsesCoachingJSONAndRetainsAnalysis() {
        let text = """
        {"score": 72, "highlights": ["Steady pitch"], "improvements": ["Breathe lower"]}
        """

        let result = ClaudeClient(apiKey: "test-key").parseCoaching(text, analysis: analysis)

        XCTAssertEqual(result.score, 72)
        XCTAssertEqual(result.highlights, ["Steady pitch"])
        XCTAssertEqual(result.improvements, ["Breathe lower"])
        XCTAssertEqual(result.analysis.durationSeconds, 12.5)
    }

    func testStripsJSONFencesAndClampsScore() {
        let client = ClaudeClient(apiKey: "test-key")
        let fenced = """
        ```json
        {"score": 140, "highlights": ["Clear tone"], "improvements": ["Relax jaw"]}
        ```
        """

        XCTAssertEqual(client.parseCoaching(fenced, analysis: analysis).score, 100)

        let negative = """
        {"score": -5, "highlights": [], "improvements": []}
        """
        XCTAssertEqual(client.parseCoaching(negative, analysis: analysis).score, 0)
    }

    func testMalformedJSONUsesDeterministicFallback() {
        let result = ClaudeClient(apiKey: "test-key").parseCoaching("not JSON", analysis: analysis)

        XCTAssertEqual(result.score, 50)
        XCTAssertEqual(result.highlights, ["Recording captured successfully."])
        XCTAssertEqual(result.improvements.count, 3)
    }
}
