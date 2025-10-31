//
//  MyApp.swift
//  peaceapp
//
//  Created by Prasanna on 27/10/25.
//


import SwiftUI
import FirebaseCore

@main
struct MyApp: App {
    init() {
        FirebaseApp.configure()
        print("✅ Firebase configured successfully before NetworkService")
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

