//
//  ViewProtocol.swift
//  Swiftlet-Demo
//
//  Created by LZY on 2025/11/10.
//

import SwiftUI
import JavaScriptCore

public protocol SwiftletView {
    static var name: String { get }
    var id: String { get }

    var props: [String: JSValue?] { get set }
    var children: [SwiftletView] { get set }

    init(props: [String: JSValue?], children: [any SwiftletView])

    func render() -> AnyView
}
