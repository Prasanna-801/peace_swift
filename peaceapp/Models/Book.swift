//
//  Book.swift
//  peaceapp
//
//  Created by Prasanna on 27/10/25.
//


import Foundation

struct Book: Identifiable, Hashable, Codable {
    let id: String
    let title: String
    let subtitle: String?
    let author: String?
    let description: String
    let coverURL: URL?
    let symbolName: String?
    let faithGroup: String?
    let audioURL: URL?
    let pdfURL: URL?
    let externalLink: URL?

    init(
        id: String,
        title: String,
        subtitle: String? = nil,
        author: String? = nil,
        description: String = "",
        coverURL: URL? = nil,
        symbolName: String? = nil,
        faithGroup: String? = nil,
        audioURL: URL? = nil,
        pdfURL: URL? = nil,
        externalLink: URL? = nil
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.author = author
        self.description = description
        self.coverURL = coverURL
        self.symbolName = symbolName
        self.faithGroup = faithGroup
        self.audioURL = audioURL
        self.pdfURL = pdfURL
        self.externalLink = externalLink
    }
}
