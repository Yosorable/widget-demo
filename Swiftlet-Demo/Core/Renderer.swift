//
//  Render.swift
//  Swiftlet-Demo
//
//  Created by LZY on 2025/11/10.
//

import JavaScriptCore

class Renderer {
    private var registeredViews = [String: SwiftletView.Type]()
    
    var rootView: SwiftletView?
    
    init() {
        registeredViews[SLVStack.name] = SLVStack.self
        registeredViews[SLText.name] = SLText.self
        registeredViews[SLButton.name] = SLButton.self
        registeredViews[SLHStack.name] = SLHStack.self
        registeredViews[SLAsyncImage.name] = SLAsyncImage.self
        registeredViews[SLSpacer.name] = SLSpacer.self
    }

    func injectRenderer(context: JSContext) {
        let _render: @convention(block) (JSValue) -> Bool = { jsValue in
            self.rootView = nil
            if let v = self.buildView(jsValue) {
                self.rootView = v
                return true
            }
            
            return false
        }

        context.setObject(_render, forKeyedSubscript: "$render" as NSString)
    }
    
    private func buildView(_ val: JSValue) -> SwiftletView? {
        guard let tp = val.forProperty("type"), tp.isString, let tp = tp.toString() else { return nil }
        guard let tp = registeredViews[tp] else { fatalError("Cannot find this view \(tp)") }
        
        var props = [String: JSValue?]()
        if let jsValue = val.forProperty("props"), jsValue.isObject {
            if let context = jsValue.context {
                let keys = context.evaluateScript("Object.keys")?.call(withArguments: [jsValue])
                let keyArray = keys?.toArray() as? [String] ?? []

                for key in keyArray {
                    if let subValue = jsValue.forProperty(key) {
                        props[key] = subValue
                    }
                }
            }

        }

        var children = [SwiftletView]()
        if let jsValue = val.forProperty("children"), jsValue.isArray {
            for i in 0..<jsValue.toArray().count {
                if let child = buildView(jsValue.atIndex(i)) {
                    children.append(child)
                }
            }
        }

        return tp.init(props: props, children: children)
    }
}
