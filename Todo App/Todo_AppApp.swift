//
//  Todo_AppApp.swift
//  Todo App
//
//  Created by rentamac on 1/28/26.
//

import SwiftUI
import CoreData

@main
struct Todo_AppApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
