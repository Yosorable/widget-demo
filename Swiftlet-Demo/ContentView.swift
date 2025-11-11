//
//  ContentView.swift
//  Swiftlet-Demo
//
//  Created by LZY on 2025/11/9.
//

import Combine
import ECMASwift
import JavaScriptCore
import SwiftUI

struct ContentView: View {
    @StateObject var vm = ContentViewViewModel()

    var body: some View {
        VStack(spacing: 16) {
            VStack(alignment: .leading) {
                Text("代码输入")
                    .font(.headline)
                TextEditor(text: $vm.inputCode)
                    .font(.system(.body, design: .monospaced))
                    .frame(height: 200)
                    .padding(4)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                    )
            }

            HStack {
                Button(action: {
                    vm.downloadBabel()
                }) {
                    Text("下载Babel")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(
                            Color.blue.opacity(
                                (vm.downloadingBabel || vm.transformingCode)
                                    ? 0.5 : 1
                            )
                        )
                        .cornerRadius(8)
                }.disabled(vm.downloadingBabel || vm.transformingCode)

                Button(action: {
                    vm.transformCode()
                }) {
                    Text("编译代码")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(
                            Color.blue.opacity(
                                (vm.downloadingBabel || vm.transformingCode)
                                    ? 0.5 : 1
                            )
                        )
                        .cornerRadius(8)
                }.disabled(vm.downloadingBabel || vm.transformingCode)
                
                Button(action: {
                    vm.transformCode()
                    vm.runCode()
                }) {
                    Text("运行代码")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(
                            Color.green.opacity(
                                (vm.downloadingBabel || vm.transformingCode)
                                    ? 0.5 : 1
                            )
                        )
                        .cornerRadius(8)
                }.disabled(vm.downloadingBabel || vm.transformingCode)
            }

            HStack {
                Text("编译结果")
                    .font(.headline)
                Spacer()
            }
            ScrollView {
                if let root = vm.rootView {
                    VStack {
                        root.render()
                    }
                    .frame(width: 350, height: 380)
                    .background(Color.orange)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                } else {
                    Text(vm.resCode + (vm.resCode.count > 0 ? "\n" : "") + vm.msg)
                        .font(.system(.body, design: .monospaced))
                        .padding(4)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding([.horizontal, .top])
    }
}

class ContentViewViewModel: ObservableObject {
    @Published var downloadingBabel = false
    @Published var transformingCode = false
    @Published var msg = ""
    @Published var inputCode = """
        render(
            <VStack spacing={10}>
                {[1,2].map(i => i)}
                <Button onPress={() => console.log("Tapped")}>
                    <Text value="Tap me" />
                </Button>
            </VStack>
        )
        """
    @Published var resCode = ""
    
    @Published var rootView: SwiftletView? = nil

    private var jsRuntime: JSRuntime!

    init() {
        if !FileManager.default.fileExists(atPath: babelCache.path()) {
            self.downloadBabel()
        }
        if let demo1 = getDemoCode() {
            inputCode = demo1
        }
    }

    func downloadBabel() {
        downloadFile(from: babel, dest: babelCache)
    }

    func transformCode() {
        guard !downloadingBabel, !transformingCode else {
            msg = "Please wait"
            return
        }
        self.rootView = nil
        if jsRuntime == nil {
            jsRuntime = JSRuntime()
            jsRuntime.context.exceptionHandler = { _, val in
                self.msg = "JS Error: " + val!.toString()! + "\n"
                self.msg +=
                    "stack: \(val?.objectForKeyedSubscript("stack").toString() ?? "")"
                print(self.msg)
            }
            guard
                let babelCode = try? String(
                    contentsOf: babelCache,
                    encoding: .utf8
                )
            else {
                msg = "Cannot load babel"
                return
            }
            jsRuntime.context.evaluateScript(babelCode)
        }
        transformingCode = true
        defer { transformingCode = false }
        jsRuntime.context.setObject(
            inputCode,
            forKeyedSubscript: "jsx" as NSString
        )
        resCode =
            jsRuntime.context.evaluateScript(
                """
                Babel.transform(jsx, {
                    presets: ["react"]
                }).code
                """
            )?.toString() ?? ""
        print(resCode)
        let core = readCoreJS() ?? ""
        let finalCode = core + resCode
        try? finalCode.write(to: compiledJS, atomically: true, encoding: .utf8)
        SwiftletCore.writeCompiledCode(finalCode)
    }
    
    func runCode() {
        let runtime = JSRuntime()
        runtime.context.exceptionHandler = { _, val in
            self.msg = "JS Error: " + val!.toString()! + "\n"
            self.msg +=
            "stack: \(val?.objectForKeyedSubscript("stack").toString() ?? "")"
            print(self.msg)
        }

        let renderer = Renderer()
        renderer.injectRenderer(context: runtime.context)
        SwiftletCore.injectRequest(to: runtime.context)
        
        runtime.context.evaluateScript(readCoreJS() ?? "")

        runtime.context.evaluateScript(resCode)
        self.rootView = renderer.rootView
    }

    private func downloadFile(from url: URL, dest: URL) {
        let task = URLSession.shared.downloadTask(with: url) {
            tempLocalURL,
            response,
            error in

            defer {
                DispatchQueue.main.async { self.downloadingBabel = false }
            }

            if let error {
                DispatchQueue.main.async {
                    self.msg = error.localizedDescription
                }
                return
            }

            guard let tempLocalURL else {
                DispatchQueue.main.async { self.msg = "No file URL" }
                return
            }

            let fileManager = FileManager.default
            do {
                if fileManager.fileExists(atPath: dest.path()) {
                    try fileManager.removeItem(at: dest)
                }

                try fileManager.moveItem(at: tempLocalURL, to: dest)
            } catch {
                DispatchQueue.main.async {
                    self.msg = "File error:" + error.localizedDescription
                }
            }
        }

        self.downloadingBabel = true
        task.resume()
    }
    
    private func readCoreJS() -> String? {
        guard let filePath = Bundle.main.path(forResource: "core", ofType: "js") else {
            print("文件未找到")
            return nil
        }
        
        do {
            let content = try String(contentsOfFile: filePath, encoding: .utf8)
            return content
        } catch {
            print("读取文件失败: \(error)")
            return nil
        }
    }
    
    private func getDemoCode() -> String? {
        guard let filePath = Bundle.main.path(forResource: "demo1", ofType: "js") else {
            print("文件未找到")
            return nil
        }
        
        do {
            let content = try String(contentsOfFile: filePath, encoding: .utf8)
            return content
        } catch {
            print("读取文件失败: \(error)")
            return nil
        }
    }
}
