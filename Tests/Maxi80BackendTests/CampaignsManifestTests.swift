import Foundation
import Testing

@Suite("Seasonal campaigns manifest")
struct CampaignsManifestTests {

    private struct Manifest: Decodable {
        struct Campaign: Decodable {
            let id: String
            let enabled: Bool
            let start: String?
            let end: String?
            let covers: [String]
        }
        let campaigns: [Campaign]
    }

    private static func load() throws -> Manifest {
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("campaigns/campaigns.json")
        return try JSONDecoder().decode(Manifest.self, from: Data(contentsOf: url))
    }

    @Test("Christmas and New Year are separate campaigns with their own date windows")
    func christmasAndNewYearWindows() throws {
        let campaigns = try Self.load().campaigns
        let noel = try #require(campaigns.first { $0.id == "noel-2026" })
        let newYear = try #require(campaigns.first { $0.id == "nouvel-an-2027" })

        #expect(noel.enabled && newYear.enabled)
        #expect(noel.end == "2026-12-27")
        #expect(newYear.start == "2026-12-31")
        #expect(newYear.end == "2027-01-15")
        #expect(noel.covers == ["images/fetes-2026/noel.png"])
        #expect(newYear.covers == ["images/fetes-2026/bonne-annee-2027.png"])
        // ISO dates compare lexicographically; the windows must not overlap.
        #expect(try #require(noel.end) < #require(newYear.start))
    }
}
