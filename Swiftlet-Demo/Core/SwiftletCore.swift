//
//  SwiftletCore.swift
//  Swiftlet-Demo
//
//  Created by LZY on 2025/11/10.
//

import ECMASwift
import SwiftUI
import JavaScriptCore

public class SwiftletCore {
    func getRootView() -> SwiftletView? {
        guard let code = Self.readCompiledCode() else { return nil }
        
        print(code)
        let runtime = JSRuntime()
        let ctx = runtime.context

        let renderer = Renderer()
        renderer.injectRenderer(context: ctx)
        Self.injectRequest(to: ctx)
        
        ctx.evaluateScript(code)
        return renderer.rootView
    }
    
    static private func makeShareFolderExists(folderName: String) -> URL? {
        let documentsDirectory = FileManager().containerURL(forSecurityApplicationGroupIdentifier: "group.com.layzble.swiftlet-demo")
        guard let folderURL = documentsDirectory?.appendingPathComponent(folderName) else { return nil}
        
        var isDir : ObjCBool = false
        var isExists = FileManager.default.fileExists(atPath: folderURL.path, isDirectory: &isDir)
        if isExists && !isDir.boolValue {
            do {
                try FileManager.default.removeItem(at: folderURL)
                isExists = false;
            } catch {
                return nil
            }
        }
        if !isExists {
            do {
                try FileManager.default.createDirectory(atPath: folderURL.path, withIntermediateDirectories: true, attributes: nil)
            } catch {
                return nil
            }
        }
        return folderURL
    }
    
    static func writeCompiledCode(_ code: String) {
        guard let file = makeShareFolderExists(folderName: "swiftlet-widgets")?.appending(component: "widget.js") else { return }
        try? code.write(to: file, atomically: true, encoding: .utf8)
    }
    
    static func readCompiledCode() -> String? {
        guard let file = makeShareFolderExists(folderName: "swiftlet-widgets")?.appending(component: "widget.js") else { return nil }
        return try? String(contentsOf: file, encoding: .utf8)
    }
    
    static func injectRequest(to context: JSContext) {
        // 定义同步的 $request 函数
        let requestBlock: @convention(block) (String) -> JSValue = { urlString in
            guard let url = URL(string: urlString) else {
                return JSValue(object: ["error": "invalid url"], in: context)!
            }

            var responseData: Data?
            var responseError: Error?
            var statusCode: Int = 0

            // 使用信号量阻塞等待请求完成
            let semaphore = DispatchSemaphore(value: 0)

            let task = URLSession.shared.dataTask(with: url) { data, response, error in
                responseData = data
                responseError = error
                if let http = response as? HTTPURLResponse {
                    statusCode = http.statusCode
                }
                semaphore.signal()
            }

            task.resume()
            semaphore.wait() // 同步等待请求完成

            // 构建返回结果
            if let error = responseError {
                return JSValue(object: ["status": statusCode, "error": error.localizedDescription], in: context)!
            } else {
                let body = String(data: responseData ?? Data(), encoding: .utf8) ?? ""
                return JSValue(object: ["status": statusCode, "body": body], in: context)!
            }
        }

        // 注入到 JSContext
        context.setObject(requestBlock, forKeyedSubscript: "$request" as NSString)
    }
}
