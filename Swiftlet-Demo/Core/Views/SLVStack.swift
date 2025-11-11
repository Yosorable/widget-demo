//
//  VStack.swift
//  Swiftlet-Demo
//
//  Created by LZY on 2025/11/10.
//

import SwiftUI
import JavaScriptCore

class SLVStack: SwiftletView {
    static var name: String = "vstack"

    let id = UUID().uuidString

    var props: [String: JSValue?]

    var children: [SwiftletView]

    required init(props: [String: JSValue?], children: [SwiftletView]) {
        self.props = props
        self.children = children
    }

    func render() -> AnyView {
        return AnyView(
            VStack {
                ForEach(self.children, id: \.id) { child in
                    child.render()
                }
            }
        )
    }

}
