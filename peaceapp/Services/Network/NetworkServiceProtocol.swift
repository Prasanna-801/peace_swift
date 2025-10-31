//
//  NetworkServiceProtocol.swift
//  peaceapp
//
//  Created by Prasanna on 27/10/25.
//

import Foundation
import FirebaseFirestore
import FirebaseCore

protocol NetworkServiceProtocol {
    func fetchBooks() async throws -> [Book]
}

struct NetworkService: NetworkServiceProtocol {
                           
    private var database: Firestore {
        guard FirebaseApp.app() != nil else {
            fatalError("🔥 Firebase has not been configured yet. Make sure FirebaseApp.configure() runs before using Firestore.")
        }
        return Firestore.firestore()
    }

    func fetchBooks() async throws -> [Book] {
        print("📡 Fetching books from Firestore...")
        let snapshot = try await database.collection("books").getDocuments()

        let books: [Book] = snapshot.documents.compactMap { document in
            let data = document.data()

            let isActiveFlag = data["active"] as? Bool ?? true
            let statusValue = (data["status"] as? String)?.lowercased()
            guard isActiveFlag || statusValue == "active" || statusValue == nil else {
                return nil
            }

            let title = (data["title"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
                ?? "Untitled"
            let subtitle = (data["subtitle"] as? String)?.nilIfBlank
            let faithGroup = (data["faithGroup"] as? String)?.nilIfBlank
            let description = (data["description"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            let author = (data["author"] as? String)?.nilIfBlank
            let symbolName = (data["symbol"] as? String)?.nilIfBlank

            return Book(
                id: document.documentID,
                title: title,
                subtitle: subtitle ?? faithGroup,
                author: author,
                description: description,
                coverURL: Self.makeURL(from: data["cover"]),
                symbolName: symbolName,
                faithGroup: faithGroup,
                audioURL: Self.makeURL(from: data["audio"]),
                pdfURL: Self.makeURL(from: data["pdf"]),
                externalLink: Self.makeURL(from: data["externalLink"])
            )
        }

        return books.sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }

    private static func makeURL(from value: Any?) -> URL? {
        guard let string = value as? String else { return nil }
        let trimmed = string.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        return URL(string: trimmed)
    }
}
