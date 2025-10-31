//
//  DataStore.swift
//  peaceapp
//
//  Created by Prasanna on 27/10/25.
//


import Foundation

protocol DataStore {
    func save<T: Codable>(_ value: T, key: String) throws
    func load<T: Codable>(_ type: T.Type, key: String) throws -> T?
}

struct UserDefaultsStore: DataStore {
    func save<T: Codable>(_ value: T, key: String) throws {
        let data = try JSONEncoder().encode(value)
        UserDefaults.standard.set(data, forKey: key)
    }
    func load<T: Codable>(_ type: T.Type, key: String) throws -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try JSONDecoder().decode(type, from: data)
    }
}
