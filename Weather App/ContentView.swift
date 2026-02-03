import SwiftUI

// This is the ENTRY POINT - the first screen that loads
struct ContentView: View {
    // Create settings that will be shared across all tabs
    @StateObject private var appSettings = AppSettings()
    @StateObject private var favoritesManager = FavoritesManager()
    
    var body: some View {
        TabView {
            // Tab 1: Weather Screen
            WeatherView()
                .environmentObject(appSettings) // Share settings with WeatherView
                .environmentObject(favoritesManager) // Share favorites with WeatherView
                .tabItem {
                    Image(systemName: "cloud.fill")
                    Text("Weather")
                }
            
            // Tab 2: Favorites Screen
            FavoritesView()
                .environmentObject(appSettings) // Share settings with FavoritesView
                .environmentObject(favoritesManager) // Share favorites with FavoritesView
                .tabItem {
                    Image(systemName: "heart.fill")
                    Text("Favorites")
                }
            
            // Tab 3: Settings Screen
            SettingsView()
                .environmentObject(appSettings) // Share settings with SettingsView
                .tabItem {
                    Image(systemName: "gearshape.fill")
                    Text("Settings")
                }
        }
        .accentColor(.blue) // Color of selected tab
        .preferredColorScheme(.light) // Force light mode for entire app
    }
}

#Preview {
    ContentView()
}
