//
//  EmptyStateView.swift
//  peaceapp
//
//  Created by Prasanna on 27/10/25.
//


import SwiftUI

struct EmptyStateView: View {
    let title: String
    let message: String
    var body: some View {
        VStack(spacing: 8) {
            Text(title).font(.title3).bold()
            Text(message).font(.subheadline).foregroundStyle(.secondary)
        }
        .multilineTextAlignment(.center)
        .padding()
    }
}
