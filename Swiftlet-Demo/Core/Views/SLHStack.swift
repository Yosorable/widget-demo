//
//  SLHStack.swift
//  Swiftlet-Demo
//
//  Created by LZY on 2025/11/11.
//

import SwiftUI
import JavaScriptCore

class SLHStack: SwiftletView {
    static var name: String = "hstack"

    let id = UUID().uuidString

    var props: [String: JSValue?]

    var children: [SwiftletView]

    required init(props: [String: JSValue?], children: [SwiftletView]) {
        self.props = props
        self.children = children
    }

    func render() -> AnyView {
        return AnyView(
            HStack {
                ForEach(self.children, id: \.id) { child in
                    child.render()
                }
            }
        )
    }

}
