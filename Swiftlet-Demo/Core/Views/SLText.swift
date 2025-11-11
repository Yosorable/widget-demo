//
//  TextView.swift
//  Swiftlet-Demo
//
//  Created by LZY on 2025/11/10.
//

import SwiftUI
import JavaScriptCore

class SLText: SwiftletView {
    static var name: String = "text"

    let id = UUID().uuidString

    var props: [String: JSValue?]

    var children: [SwiftletView]

    required init(props: [String: JSValue?], children: [SwiftletView]) {
        self.props = props
        self.children = children
    }

    func render() -> AnyView {
        print("text:", props["value"]??.toString() ?? "nil")
        return AnyView(
            Text(props["value"]??.toString() ?? "")
        )
    }

}
