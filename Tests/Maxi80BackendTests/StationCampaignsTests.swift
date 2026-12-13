import Foundation
import Testing

@testable import Maxi80Backend

@Suite("Station campaigns manifest URL")
struct StationCampaignsTests {

    private static let manifest = "https://d123.cloudfront.net/campaigns/campaigns.json"

    @Test("A configured manifest URL is served as campaignsUrl")
    func testEncodesCampaignsUrl() throws {
        let station = Station.default.withCampaignsURL(Self.manifest)

        let json = try #require(
            JSONSerialization.jsonObject(with: JSONEncoder().encode(station)) as? [String: Any]
        )

        #expect(json["campaignsUrl"] as? String == Self.manifest)
        #expect(json["name"] as? String == "Maxi 80")
    }

    @Test("Without a manifest URL the key is absent, as older apps expect")
    func testOmitsCampaignsUrlWhenUnset() throws {
        for url in [nil, ""] as [String?] {
            let data = try JSONEncoder().encode(Station.default.withCampaignsURL(url))
            #expect(!String(decoding: data, as: UTF8.self).contains("campaignsUrl"))
        }
    }

    @Test("Adding feature flags keeps the manifest URL, and the reverse")
    func testFlagsAndCampaignsCompose() {
        let station = Station.default
            .withCampaignsURL(Self.manifest)
            .withFeatures(FeatureFlags(environmentValue: "sleep_timer=true"))

        #expect(station.campaignsUrl == Self.manifest)
        #expect(station.features == ["sleep_timer": true])
        #expect(Station.default.withFeatures(.none).withCampaignsURL(Self.manifest).campaignsUrl == Self.manifest)
    }
}
