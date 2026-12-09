// Copyright (c) Tailscale Inc & contributors
// SPDX-License-Identifier: BSD-3-Clause

import Foundation
import XCTest
@testable import TailcatKit

@MainActor
final class ServerConfigurationTests: XCTestCase {
    func testTunnelPortJSON() throws {
        let identity = try Identity.generate()

        let withPort = ServerConfiguration(relay: .automatic, tunnelPort: 41641)
        let withPortJSON = try withPort.json(identity: identity)
        let withPortData = Data(withPortJSON.utf8)
        let object = try XCTUnwrap(JSONSerialization.jsonObject(with: withPortData) as? [String: Any])
        XCTAssertEqual(object["tunnel_port"] as? Int, 41641)

        let withoutPort = ServerConfiguration(relay: .automatic)
        let withoutPortJSON = try withoutPort.json(identity: identity)
        let withoutPortData = Data(withoutPortJSON.utf8)
        let objectWithoutPort = try XCTUnwrap(JSONSerialization.jsonObject(with: withoutPortData) as? [String: Any])
        XCTAssertNil(objectWithoutPort["tunnel_port"])
    }
}
