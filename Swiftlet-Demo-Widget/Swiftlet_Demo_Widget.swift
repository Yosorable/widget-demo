//
//  Swiftlet_Demo_Widget.swift
//  Swiftlet-Demo-Widget
//
//  Created by LZY on 2025/11/10.
//

import WidgetKit
import SwiftUI
import WebKit

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), emoji: "😀", root: SwiftletCore().getRootView())
    }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> ()) {
        let entry = SimpleEntry(date: Date(), emoji: "😀", root: SwiftletCore().getRootView())
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        var entries: [SimpleEntry] = []
        let root = SwiftletCore().getRootView()
        print(root?.id)

        // Generate a timeline consisting of five entries an hour apart, starting from the current date.
        let currentDate = Date()
        for hourOffset in 0 ..< 1 {
            let entryDate = Calendar.current.date(byAdding: .hour, value: hourOffset, to: currentDate)!
            let entry = SimpleEntry(date: entryDate, emoji: "😀", root: root)
            entries.append(entry)
        }

        let timeline = Timeline(entries: entries, policy: .atEnd)
        completion(timeline)
    }

//    func relevances() async -> WidgetRelevances<Void> {
//        // Generate a list containing the contexts this widget is relevant in.
//    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let emoji: String
    let root: SwiftletView?
}

struct Swiftlet_Demo_WidgetEntryView : View {
    var entry: Provider.Entry

    var body: some View {
        VStack {
            if let root = entry.root {
                root.render()
            } else {
                Text("not content")
            }
        }.containerBackground(.red.gradient, for: .widget)
    }
}

struct Swiftlet_Demo_Widget: Widget {
    let kind: String = "Swiftlet_Demo_Widget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            if #available(iOS 17.0, *) {
                Swiftlet_Demo_WidgetEntryView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                Swiftlet_Demo_WidgetEntryView(entry: entry)
                    .padding()
                    .background()
            }
        }
        .configurationDisplayName("My Widget")
        .description("This is an example widget.")
    }
}
