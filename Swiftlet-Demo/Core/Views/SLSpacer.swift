//
//  SLSpacer.swift
//  Swiftlet-Demo
//
//  Created by LZY on 2025/11/11.
//

import SwiftUI
import JavaScriptCore

class SLSpacer: SwiftletView {
    static var name: String = "spacer"

    let id = UUID().uuidString

    var props: [String: JSValue?]

    var children: [SwiftletView]

    required init(props: [String: JSValue?], children: [SwiftletView]) {
        self.props = props
        self.children = children
    }

    func render() -> AnyView {
        return AnyView(
            Spacer()
        )
    }

}
