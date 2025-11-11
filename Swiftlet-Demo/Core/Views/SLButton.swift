//
//  SLButton.swift
//  Swiftlet-Demo
//
//  Created by LZY on 2025/11/10.
//

import SwiftUI
import JavaScriptCore

class SLButton: SwiftletView {
    static var name: String = "button"

    let id = UUID().uuidString

    var props: [String: JSValue?]

    var children: [SwiftletView]

    required init(props: [String: JSValue?], children: [SwiftletView]) {
        self.props = props
        self.children = children
    }

    func render() -> AnyView {
        return AnyView(
            Button {
                print("tap button")
            } label: {
                ForEach(self.children, id: \.id) { child in
                    child.render()
                }
            }
        )
    }

}
