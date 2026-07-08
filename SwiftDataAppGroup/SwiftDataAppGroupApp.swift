//
//  SwiftDataAppGroupApp.swift
//  SwiftDataAppGroup
//
//  Created by Gene Bogdanovich on 08.07.2026.
//

import SwiftUI
import SwiftData

@main
struct SwiftDataAppGroupApp: App {
    

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(DataModel.shared.container)
    }
}
