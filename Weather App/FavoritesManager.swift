//
//  FavoritesManager.swift
//  Weather App
//
//  Created by Admin on 03/02/2026.
//

import Foundation

struct FavoriteCity: Identifiable, Codable {
    let id: UUID
    let name: String
    let country: String
    let temperature: Double
    let condition: String
    let weatherIcon: String
    
    init(id: UUID = UUID(), name: String, country: String, temperature: Double, condition: String, weatherIcon: String) {
        self.id = id
        self.name = name
        self.country = country
        self.temperature = temperature
        self.condition = condition
        self.weatherIcon = weatherIcon
    }
}

class FavoritesManager: ObservableObject {
    @Published var favorites: [FavoriteCity] = []
    
    private let saveKey = "SavedFavorites"
    
    init() {
        loadFavorites()
    }
    
    func addFavorite(_ city: FavoriteCity) {
        // Check if city already exists
        if !favorites.contains(where: { $0.name == city.name }) {
            favorites.append(city)
            saveFavorites()
        }
    }
    
    func removeFavorite(_ city: FavoriteCity) {
        favorites.removeAll { $0.id == city.id }
        saveFavorites()
    }
    
    func isFavorite(cityName: String) -> Bool {
        return favorites.contains { $0.name == cityName }
    }
    
    private func saveFavorites() {
        if let encoded = try? JSONEncoder().encode(favorites) {
            UserDefaults.standard.set(encoded, forKey: saveKey)
        }
    }
    
    private func loadFavorites() {
        if let data = UserDefaults.standard.data(forKey: saveKey),
           let decoded = try? JSONDecoder().decode([FavoriteCity].self, from: data) {
            favorites = decoded
        }
    }
}
