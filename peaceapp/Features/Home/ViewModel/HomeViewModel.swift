//
//  HomeViewModel.swift
//  peaceapp
//
//  Created by Prasanna on 27/10/25.
//


import Combine
import Foundation
import SwiftUI

@MainActor
final class HomeViewModel: ObservableObject {
    struct BookCard: Identifiable, Hashable {
        let book: Book
        let isFavorite: Bool

        var id: String { book.id }
    }

    @Published private(set) var displayedBooks: [BookCard] = []
    @Published private(set) var isLoading: Bool = false
    @Published var hasError: Bool = false
    @Published var errorMessage: String = ""
    @Published var searchQuery: String = "" {
        didSet { applyFilters() }
    }
    @Published var showFavoritesOnly: Bool = false {
        didSet { applyFilters() }
    }
    @Published private(set) var favoritesCount: Int = 0

    private let network: NetworkServiceProtocol
    private let favoritesStorage: FavoritesStorageProtocol
    private var allBooks: [Book] = []
    private var favoriteIDs: Set<String> = [] {
        didSet {
            favoritesCount = favoriteIDs.count
            applyFilters()
            try? favoritesStorage.saveFavoriteIDs(favoriteIDs)
        }
    }

    init(
        network: NetworkServiceProtocol = NetworkService(),
        favoritesStorage: FavoritesStorageProtocol = FavoritesStorage()
    ) {
        self.network = network
        self.favoritesStorage = favoritesStorage
        loadFavorites()
    }

    private func loadFavorites() {
        if let stored = try? favoritesStorage.loadFavoriteIDs() {
            favoriteIDs = stored
        }
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }

        do {
            allBooks = try await network.fetchBooks()
            hasError = false
            errorMessage = ""
            applyFilters()
        } catch {
            hasError = true
            errorMessage = error.localizedDescription
            displayedBooks = []
        }
    }

    func refresh() async {
        await load()
    }

    func toggleFavorite(for bookID: String) {
        if favoriteIDs.contains(bookID) {
            favoriteIDs.remove(bookID)
        } else {
            favoriteIDs.insert(bookID)
        }
    }

    private func applyFilters() {
        guard !allBooks.isEmpty else {
            displayedBooks = []
            return
        }

        let query = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        var cards = allBooks.map { book in
            BookCard(book: book, isFavorite: favoriteIDs.contains(book.id))
        }

        if !query.isEmpty {
            cards = cards.filter { card in
                card.book.title.lowercased().contains(query) ||
                (card.book.subtitle?.lowercased().contains(query) ?? false) ||
                (card.book.faithGroup?.lowercased().contains(query) ?? false)
            }
        }

        if showFavoritesOnly {
            cards = cards.filter { $0.isFavorite }
        }

        displayedBooks = cards
    }
}




