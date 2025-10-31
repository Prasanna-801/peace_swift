//
//  TopicsView.swift
//  peaceapp
//
//  Created by Codex on 21/05/24.
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct TopicsView: View {
    private let questions: [TopicQuestion] = [
        TopicQuestion(title: "Where did we come from?"),
        TopicQuestion(title: "Why are we here?"),
        TopicQuestion(title: "Where do we go after we die?")
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                header

                illustration
                    .frame(maxWidth: .infinity)

                VStack(spacing: 16) {
                    ForEach(questions) { question in
                        TopicQuestionButton(title: question.title)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 140)
            }
        }
        .background(Color(.systemBackground))
        .ignoresSafeArea(edges: .top)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Circle()
                    .fill(Color.white.opacity(0.35))
                    .frame(width: 42, height: 42)
                    .overlay(
                        Image(systemName: "line.3.horizontal")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.white)
                    )

                Spacer()
            }

            Text("Find Answers to the Most Common Questions in Life")
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(.white)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 24)
        .padding(.top, 20)
        .padding(.bottom, 28)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [
                    Color(red: 0.06, green: 0.45, blue: 0.86),
                    Color(red: 0.54, green: 0.80, blue: 0.95)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
    }

    @ViewBuilder
    private var illustration: some View {
#if canImport(UIKit)
        if let uiImage = UIImage(named: "topics_illustration") {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 280)
        } else {
            defaultIllustration
        }
#else
        defaultIllustration
#endif
    }

    private var defaultIllustration: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28)
                .fill(Color(red: 0.87, green: 0.97, blue: 0.93))
                .frame(width: 260, height: 200)

            Image(systemName: "questionmark.circle.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 90, height: 90)
                .foregroundStyle(Color(red: 0.05, green: 0.53, blue: 0.77))
        }
        .padding(.top, 8)
    }
}

private struct TopicQuestion: Identifiable {
    let id = UUID()
    let title: String
}

private struct TopicQuestionButton: View {
    let title: String

    private let gradient = LinearGradient(
        colors: [
            Color(red: 0.03, green: 0.32, blue: 0.55),
            Color(red: 0.02, green: 0.47, blue: 0.71)
        ],
        startPoint: .leading,
        endPoint: .trailing
    )

    var body: some View {
        Button(action: {}) {
            Text(title)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 66)
                .background(
                    RoundedRectangle(cornerRadius: 32)
                        .fill(gradient)
                        .shadow(color: Color.black.opacity(0.18), radius: 8, x: 0, y: 4)
                )
        }
        .buttonStyle(.plain)
    }
}
