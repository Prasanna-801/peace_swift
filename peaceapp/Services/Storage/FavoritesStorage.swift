//
//  FavoritesStorage.swift
//  peaceapp
//
//  Created by Codex on 27/10/25.
//

import Foundation

protocol FavoritesStorageProtocol {
    func loadFavoriteIDs() throws -> Set<String>
    func saveFavoriteIDs(_ ids: Set<String>) throws
}

struct FavoritesStorage: FavoritesStorageProtocol {
    private let store: DataStore
    private let favoritesKey = "favorite_book_ids"

    init(store: DataStore = UserDefaultsStore()) {
        self.store = store
    }

    func loadFavoriteIDs() throws -> Set<String> {
        let stored = try store.load([String].self, key: favoritesKey) ?? []
        return Set(stored)
    }

    func saveFavoriteIDs(_ ids: Set<String>) throws {
        try store.save(Array(ids), key: favoritesKey)
    }
}
