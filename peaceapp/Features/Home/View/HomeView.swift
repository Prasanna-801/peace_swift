//
//  HomeView.swift
//  peaceapp
//
//  Created by Prasanna on 27/10/25.
//


import SwiftUI

struct HomeView: View {
    @ObservedObject var viewModel: HomeViewModel

private let gridColumns: [GridItem] = {
    let spacing: CGFloat = 14
    return Array(repeating: GridItem(.flexible(), spacing: spacing), count: 3)
}()

    var body: some View {
        VStack(spacing: 0) {
            HomeTopBar()

            FilterBar(
                showFavorites: $viewModel.showFavoritesOnly,
                favoritesCount: viewModel.favoritesCount,
                searchText: $viewModel.searchQuery
            )
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 8)
            .background(Color(.systemGroupedBackground))

            content
                .frame(maxWidth: .infinity)
                .background(Color(.systemGroupedBackground))
        }
        .ignoresSafeArea(edges: .top)
        .task {
            if viewModel.displayedBooks.isEmpty {
                await viewModel.load()
            }
        }
        .alert(isPresented: $viewModel.hasError) {
            Alert(
                title: Text("Error"),
                message: Text(viewModel.errorMessage),
                dismissButton: .default(Text("OK"))
            )
        }
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.isLoading {
            VStack {
                Spacer()
                ProgressView()
                Spacer()
            }
        } else if viewModel.displayedBooks.isEmpty {
            VStack(spacing: 12) {
                Spacer()
                Image(systemName: "books.vertical")
                    .font(.system(size: 40))
                    .foregroundStyle(.secondary)
                Text("No books found.")
                    .font(.headline)
                    .foregroundStyle(.secondary)
                Spacer()
            }
            .padding(.horizontal, 24)
        } else {
            ScrollView {
                LazyVGrid(columns: gridColumns, spacing: 16) {
                    ForEach(viewModel.displayedBooks) { card in
                        NavigationLink(value: Route.bookAudio(card.book)) {
                            BookCardView(
                                card: card,
                                onToggleFavorite: { viewModel.toggleFavorite(for: card.book.id) }
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 16)
                .padding(.bottom, 90)
            }
            .refreshable {
                await viewModel.refresh()
            }
        }
    }
}

private struct HomeTopBar: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack(alignment: .leading) {
            LinearGradient(
                colors: gradientColors,
                startPoint: .topTrailing,
                endPoint: .bottom
            )
            .frame(height: 110)
            .overlay(Color.black.opacity(colorScheme == .dark ? 0.25 : 0.1))

            HStack(spacing: 12) {
                Button(action: {}) {
                    Image(systemName: "line.3.horizontal")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                }

                Text("World Peace")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(.white)
                    .lineLimit(1)

                Spacer()
            }
            .padding(.top, 30)
            .padding(.horizontal, 16)
        }
        .frame(height: 110)
    }

    private var gradientColors: [Color] {
        if colorScheme == .dark {
            return [
                Color(red: 40/255, green: 80/255, blue: 112/255),
                Color(red: 35/255, green: 72/255, blue: 104/255),
                Color(red: 30/255, green: 64/255, blue: 96/255),
                Color(red: 24/255, green: 54/255, blue: 84/255),
                Color(red: 18/255, green: 44/255, blue: 72/255)
            ]
        } else {
            return [
                Color(red: 91/255, green: 155/255, blue: 187/255),
                Color(red: 112/255, green: 177/255, blue: 210/255),
                Color(red: 217/255, green: 230/255, blue: 237/255),
                Color(red: 92/255, green: 176/255, blue: 218/255),
                Color(red: 48/255, green: 136/255, blue: 180/255)
            ]
        }
    }
}

private struct FilterBar: View {
    @Binding var showFavorites: Bool
    let favoritesCount: Int
    @Binding var searchText: String

    var body: some View {
        HStack(spacing: 12) {
            FavoritesToggle(showFavorites: $showFavorites, favoritesCount: favoritesCount)

            SearchField(text: $searchText)
        }
    }
}

private struct FavoritesToggle: View {
    @Binding var showFavorites: Bool
    let favoritesCount: Int
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack(spacing: 0) {
            Button(action: {
                if showFavorites { showFavorites = false }
            }) {
                Text("All")
                    .font(.system(size: 14, weight: .semibold))
                    .frame(width: 60, height: 36)
            }
            .buttonStyle(.borderless)
            .background(showFavorites ? inactiveBackground : activeBackground)
            .foregroundStyle(showFavorites ? inactiveForeground : activeForeground)

            Button(action: {
                if !showFavorites { showFavorites = true }
            }) {
                HStack(spacing: 6) {
                    Image(systemName: showFavorites ? "heart.fill" : "heart")
                        .foregroundStyle(.red)
                    Text("\(favoritesCount)")
                        .font(.system(size: 14, weight: .semibold))
                }
                .frame(width: 70, height: 36)
            }
            .buttonStyle(.borderless)
            .background(showFavorites ? activeBackground : inactiveBackground)
            .foregroundStyle(showFavorites ? activeForeground : inactiveForeground)
        }
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(activeBackground, lineWidth: 1)
        )
    }

    private var activeBackground: Color {
        colorScheme == .dark
            ? Color(red: 11/255, green: 24/255, blue: 38/255)
            : Color(red: 3/255, green: 32/255, blue: 55/255)
    }

    private var inactiveBackground: Color {
        Color(.secondarySystemBackground)
    }

    private var activeForeground: Color {
        Color.white
    }

    private var inactiveForeground: Color {
        Color(.label)
    }
}

private struct SearchField: View {
    @Binding var text: String
    @FocusState private var isFocused: Bool

    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField("Search", text: $text)
                .focused($isFocused)
                .textInputAutocapitalization(.never)
                .disableAutocorrection(true)
        }
        .padding(.horizontal, 10)
        .frame(minHeight: 36)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
    }
}

private struct BookCardView: View {
    let card: HomeViewModel.BookCard
    let onToggleFavorite: () -> Void
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .topTrailing) {
                cover
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .shadow(color: shadowColor, radius: 8, x: 0, y: 4)

                favoriteButton
                    .padding(12)
            }
            .aspectRatio(0.68, contentMode: .fit)

            // VStack(alignment: .leading, spacing: 4) {
            //     Text(card.book.title)
            //         .font(.headline)
            //         .foregroundStyle(.primary)
            //         .lineLimit(2)

            //     if let subtitle = card.book.subtitle, !subtitle.isEmpty {
            //         Text(subtitle)
            //             .font(.footnote)
            //             .foregroundStyle(.secondary)
            //             .lineLimit(2)
            //     }
            // }
            .padding(.horizontal, 4)
            .padding(.bottom, 6)
        }
    }

    @ViewBuilder
    private var cover: some View {
        if let url = card.book.coverURL {
            AsyncImage(url: url) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .clipped()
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
        ZStack {
            Color(.secondarySystemBackground)
            if let symbol = card.book.symbolName {
                Image(systemName: symbol)
                    .font(.system(size: 34))
                    .foregroundStyle(.secondary)
            } else {
                Image(systemName: "book")
                    .font(.system(size: 30))
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var favoriteButton: some View {
        Button(action: onToggleFavorite) {
            Image(systemName: card.isFavorite ? "heart.fill" : "heart")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(card.isFavorite ? Color.red : Color.gray)
                .padding(4)
                .background(opacity(colorScheme == .dark ? 0.6 : 0.9))
                .clipShape(Circle())
        }
        .buttonStyle(.plain)
    }

    private var shadowColor: Color {
        colorScheme == .dark
            ? Color.black.opacity(0.4)
            : Color.black.opacity(0.08)
    }
    private var inactiveColor: Color {
        Color(.secondaryLabel)
    }
}
#Preview(){}
