//
//  Global.swift
//  Swiftlet-Demo
//
//  Created by LZY on 2025/11/10.
//

import Foundation

let babel = URL(
    string: "https://cdn.jsdelivr.net/npm/@babel/standalone/babel.min.js"
)!
let babelCache = FileManager.default.urls(
    for: .documentDirectory,
    in: .userDomainMask
).first!.appending(component: "babel.js")

let compiledJS = FileManager.default.urls(
    for: .documentDirectory,
    in: .userDomainMask
).first!.appending(component: "widget.js")
