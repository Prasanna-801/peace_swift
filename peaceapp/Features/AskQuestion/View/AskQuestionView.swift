//
//  AskQuestionView.swift
//  peaceapp
//
//  Created by Codex on 21/05/24.
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct AskQuestionView: View {
    @State private var questionText: String = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header

                VStack(alignment: .leading, spacing: 12) {
                    Text("Have a question you'd like us to answer?")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(.primary)

                    Text("Send us your question and our team will research the best possible answer. We’ll notify you once it’s ready.")
                        .font(.system(size: 16))
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Your Question")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.secondary)

                    TextEditor(text: $questionText)
                        .frame(minHeight: 160)
                        .padding(12)
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }

                Button(action: {}) {
                    Text("Submit Question")
                        .font(.system(size: 18, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .foregroundStyle(.white)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(Color(red: 0.03, green: 0.32, blue: 0.55))
                        )
                }
                .buttonStyle(.plain)

                Spacer(minLength: 24)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 140)
        }
        .background(Color(.systemGroupedBackground))
        .ignoresSafeArea(edges: .top)
    }

    private var header: some View {
        ZStack(alignment: .leading) {
            LinearGradient(
                colors: [
                    Color(red: 0.03, green: 0.32, blue: 0.55),
                    Color(red: 0.36, green: 0.70, blue: 0.93)
                ],
                startPoint: .topTrailing,
                endPoint: .bottomLeading
            )
            .frame(height: 160)
            .clipShape(RoundedCorner(radius: 32, corners: [.bottomLeft, .bottomRight]))

            VStack(alignment: .leading, spacing: 12) {
                Circle()
                    .fill(Color.white.opacity(0.3))
                    .frame(width: 42, height: 42)
                    .overlay(
                        Image(systemName: "questionmark.circle.fill")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(.white)
                    )

                Text("Ask a Question")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 24)
            .padding(.top, 32)
        }
    }
}

#if canImport(UIKit)
private struct RoundedCorner: Shape {
    var radius: CGFloat
    var corners: UIRectCorner

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}
#endif
