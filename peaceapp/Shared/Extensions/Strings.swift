//
//  Strings.swift
//  peaceapp
//
//  Created by Prasanna on 27/10/25.
//

import Foundation

extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
    var nilIfBlank: String? { trimmed.isEmpty ? nil : trimmed }
}
