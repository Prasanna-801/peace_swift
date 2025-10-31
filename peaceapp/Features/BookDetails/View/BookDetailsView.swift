//
//  BookDetailsView.swift
//  peaceapp
//
//  Created by Prasanna on 27/10/25.
//


import SwiftUI

struct BookDetailsView: View {
    let book: Book

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                cover

                VStack(alignment: .leading, spacing: 8) {
                    Text(book.title)
                        .font(.title)
                        .bold()

                    if let subtitle = book.subtitle, !subtitle.isEmpty {
                        Text(subtitle)
                            .font(.title3)
                            .foregroundStyle(.secondary)
                    }

                    if let author = book.author, !author.isEmpty {
                        Text(author)
                            .font(.headline)
                            .foregroundStyle(.secondary)
                    }

                    if let faith = book.faithGroup, !faith.isEmpty {
                        Text(faith)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }

                Text(book.description.isEmpty ? "No description available." : book.description)
                    .font(.body)
                    .foregroundStyle(.primary)
            }
            .padding()
        }
        .navigationTitle("Details")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private var cover: some View {
        let content = coverContent
            .overlay(alignment: .bottomTrailing) {
                if book.audioURL != nil {
                    playBadge
                }
            }

        if book.audioURL != nil {
            NavigationLink(value: Route.bookAudio(book)) {
                content
            }
            .buttonStyle(.plain)
        } else {
            content
        }
    }

    @ViewBuilder
    private var coverContent: some View {
        if let url = book.coverURL {
            AsyncImage(url: url) { phase in
                switch phase {
                case .empty:
                    ZStack {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(.secondarySystemBackground))
                        ProgressView()
                    }
                    .frame(height: 220)
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity, minHeight: 220, maxHeight: 320)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                case .failure:
                    placeholder
                @unknown default:
                    placeholder
                }
            }
        } else {
            placeholder
        }
    }

    private var placeholder: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(Color(.secondarySystemBackground))
            .frame(height: 220)
            .overlay {
                Image(systemName: "book")
                    .font(.system(size: 48))
                    .foregroundStyle(.secondary)
            }
    }

    private var playBadge: some View {
        Image(systemName: "play.circle.fill")
            .font(.system(size: 36))
            .foregroundStyle(.white)
            .shadow(color: .black.opacity(0.4), radius: 4, x: 0, y: 2)
            .padding(12)
    }
}
