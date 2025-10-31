//
//  SplashView.swift
//  peaceapp
//
//  Created by Codex on 27/10/25.
//

import SwiftUI

struct SplashView: View {
    let onFinish: () -> Void
    private let displayDuration: TimeInterval = 3

    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            Image("splash_logo")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

        }
        .task {
            try? await Task.sleep(for: .seconds(displayDuration))
            guard !Task.isCancelled else { return }
            await MainActor.run {
                onFinish()
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Peace splash screen")
    }
}

