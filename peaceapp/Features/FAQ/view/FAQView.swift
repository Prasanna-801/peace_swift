//
//  FAQView.swift
//  peaceapp
//
//  Created by Prasanna on 27/10/25.
//


import SwiftUI

struct FAQView: View {
    var body: some View {
        List {
            Section("General") {
                Text("Q: Example?").bold()
                Text("A: Replace with real content.")
            }
        }
        .navigationTitle("FAQ")
    }
}
