import SwiftUI

struct FavoritesView: View {
    @EnvironmentObject var appSettings: AppSettings
    @EnvironmentObject var favoritesManager: FavoritesManager
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.97, green: 0.98, blue: 0.99)
                    .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    Text("Favorites")
                        .font(.system(size: 34, weight: .bold))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)
                        .padding(.top, 50)
                    
                    if favoritesManager.favorites.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "heart.slash")
                                .font(.system(size: 60))
                                .foregroundColor(.gray.opacity(0.5))
                            Text("No favorites yet")
                                .font(.system(size: 18))
                                .foregroundColor(.gray)
                            Text("Tap the heart icon on any city to add it here")
                                .font(.system(size: 14))
                                .foregroundColor(.gray.opacity(0.7))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 40)
                        }
                        .frame(maxHeight: .infinity)
                    } else {
                        ScrollView {
                            VStack(spacing: 12) {
                                ForEach(favoritesManager.favorites) { favorite in
                                    NavigationLink(destination: WeatherDetailView(cityName: favorite.name)) {
                                        HStack(spacing: 16) {
                                            Image(systemName: favorite.weatherIcon)
                                                .font(.system(size: 40))
                                                .foregroundColor(.blue)
                                            
                                            VStack(alignment: .leading, spacing: 4) {
                                                Text(favorite.name)
                                                    .font(.system(size: 18, weight: .medium))
                                                    .foregroundColor(.primary)
                                                Text(favorite.condition)
                                                    .font(.system(size: 14))
                                                    .foregroundColor(.gray)
                                            }
                                            
                                            Spacer()
                                            
                                            Text("\(Int(appSettings.convertTemp(favorite.temperature)))°")
                                                .font(.system(size: 32, weight: .light))
                                                .foregroundColor(.primary)
                                            
                                            Button(action: {
                                                favoritesManager.removeFavorite(favorite)
                                            }) {
                                                Image(systemName: "trash")
                                                    .foregroundColor(.red)
                                                    .font(.system(size: 20))
                                            }
                                            .buttonStyle(BorderlessButtonStyle()) // Prevents NavigationLink from capturing tap
                                        }
                                        .padding()
                                        .background(Color.white)
                                        .cornerRadius(12)
                                        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    
                    Spacer()
                }
            }
        }
    }
}

// New separate view for showing weather details
struct WeatherDetailView: View {
    let cityName: String
    
    @EnvironmentObject var appSettings: AppSettings
    @EnvironmentObject var favoritesManager: FavoritesManager
    @StateObject private var weatherService = WeatherService()
    
    @State private var country = ""
    @State private var temperature = 0.0
    @State private var feelsLike = 0.0
    @State private var condition = ""
    @State private var weatherIcon = "cloud.fill"
    @State private var humidity = 0
    @State private var windSpeed = 0.0
    @State private var uvIndex = 0
    
    @State private var forecast: [(String, String, Double, Double)] = []
    
    // Computed property to check if current city is favorite
    private var isFavorite: Bool {
        favoritesManager.isFavorite(cityName: cityName)
    }
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [Color.blue.opacity(0.8), Color.blue.opacity(0.6)]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            // Loading indicator
            if weatherService.isLoading {
                VStack {
                    ProgressView()
                        .scaleEffect(1.5)
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    Text("Loading weather...")
                        .foregroundColor(.white)
                        .padding(.top)
                }
            } else {
                // Make it scrollable
                ScrollView {
                    VStack(spacing: 20) {
                        // Top section with city name and favorite button
                        HStack {
                            // Location icon and city name
                            HStack(spacing: 8) {
                                Image(systemName: "location.fill")
                                    .foregroundColor(.white.opacity(0.7))
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(cityName)
                                        .font(.system(size: 32, weight: .medium))
                                        .foregroundColor(.white)
                                    Text(country)
                                        .font(.system(size: 16))
                                        .foregroundColor(.white.opacity(0.7))
                                }
                            }
                            
                            Spacer()
                            
                            // Heart button
                            Button(action: {
                                toggleFavorite()
                            }) {
                                Image(systemName: isFavorite ? "heart.fill" : "heart")
                                    .font(.system(size: 24))
                                    .foregroundColor(.white)
                                    .frame(width: 50, height: 50)
                                    .background(Color.white.opacity(0.2))
                                    .clipShape(Circle())
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top, 20)
                        
                        Spacer()
                            .frame(height: 40)
                        
                        // Weather icon
                        Image(systemName: weatherIcon)
                            .font(.system(size: 100))
                            .foregroundColor(.white)
                        
                        // Big temperature (converted based on settings)
                        Text("\(Int(appSettings.convertTemp(temperature)))°")
                            .font(.system(size: 80, weight: .thin))
                            .foregroundColor(.white)
                        
                        // Weather condition
                        Text(condition)
                            .font(.system(size: 24))
                            .foregroundColor(.white)
                        
                        // Feels like temperature (converted)
                        Text("Feels like \(Int(appSettings.convertTemp(feelsLike)))\(appSettings.tempUnit)")
                            .font(.system(size: 16))
                            .foregroundColor(.white.opacity(0.7))
                        
                        Spacer()
                            .frame(height: 40)
                        
                        // Weather details box
                        HStack(spacing: 0) {
                            // Humidity
                            VStack(spacing: 8) {
                                Text("Humidity")
                                    .font(.system(size: 14))
                                    .foregroundColor(.white.opacity(0.7))
                                Text("\(humidity)%")
                                    .font(.system(size: 20, weight: .medium))
                                    .foregroundColor(.white)
                            }
                            .frame(maxWidth: .infinity)
                            
                            Rectangle()
                                .fill(Color.white.opacity(0.3))
                                .frame(width: 1, height: 40)
                            
                            // Wind
                            VStack(spacing: 8) {
                                Text("Wind")
                                    .font(.system(size: 14))
                                    .foregroundColor(.white.opacity(0.7))
                                Text("\(Int(windSpeed)) mph")
                                    .font(.system(size: 20, weight: .medium))
                                    .foregroundColor(.white)
                            }
                            .frame(maxWidth: .infinity)
                            
                            Rectangle()
                                .fill(Color.white.opacity(0.3))
                                .frame(width: 1, height: 40)
                            
                            // UV Index
                            VStack(spacing: 8) {
                                Text("UV Index")
                                    .font(.system(size: 14))
                                    .foregroundColor(.white.opacity(0.7))
                                Text("\(uvIndex)")
                                    .font(.system(size: 20, weight: .medium))
                                    .foregroundColor(.white)
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .padding()
                        .background(Color.white.opacity(0.15))
                        .cornerRadius(16)
                        .padding(.horizontal)
                        
                        // 5-Day Forecast Section
                        if !forecast.isEmpty {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("5-Day Forecast")
                                    .font(.system(size: 20, weight: .medium))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 20)
                                
                                // Forecast rows
                                ForEach(0..<forecast.count, id: \.self) { index in
                                    let day = forecast[index]
                                    
                                    HStack {
                                        // Day name
                                        Text(day.0)
                                            .font(.system(size: 16))
                                            .foregroundColor(.white)
                                            .frame(width: 60, alignment: .leading)
                                        
                                        // Weather icon
                                        Image(systemName: day.1)
                                            .font(.system(size: 24))
                                            .foregroundColor(.white)
                                            .frame(width: 40)
                                        
                                        Spacer()
                                        
                                        // High temperature (converted)
                                        Text("\(Int(appSettings.convertTemp(day.2)))°")
                                            .font(.system(size: 18, weight: .medium))
                                            .foregroundColor(.white)
                                            .frame(width: 50, alignment: .trailing)
                                        
                                        // Low temperature (converted)
                                        Text("\(Int(appSettings.convertTemp(day.3)))°")
                                            .font(.system(size: 18))
                                            .foregroundColor(.white.opacity(0.6))
                                            .frame(width: 50, alignment: .trailing)
                                    }
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 8)
                                }
                            }
                            .padding(.vertical, 16)
                            .background(Color.white.opacity(0.15))
                            .cornerRadius(16)
                            .padding(.horizontal)
                        }
                        
                        // Show error message if any
                        if let error = weatherService.errorMessage {
                            Text(error)
                                .foregroundColor(.red)
                                .padding()
                                .background(Color.white.opacity(0.2))
                                .cornerRadius(8)
                                .padding(.horizontal)
                        }
                        
                        Spacer()
                            .frame(height: 20)
                    }
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            loadWeather()
        }
    }
    
    // Function to toggle favorite
    func toggleFavorite() {
        if isFavorite {
            // Remove from favorites
            if let favorite = favoritesManager.favorites.first(where: { $0.name == cityName }) {
                favoritesManager.removeFavorite(favorite)
            }
        } else {
            // Add to favorites
            let favorite = FavoriteCity(
                name: cityName,
                country: country,
                temperature: temperature,
                condition: condition,
                weatherIcon: weatherIcon
            )
            favoritesManager.addFavorite(favorite)
        }
    }
    
    // Function to load weather from API
    func loadWeather() {
        // Fetch current weather
        weatherService.fetchWeather(for: cityName) { response in
            guard let response = response else { return }
            
            // Update UI with real data (store in Fahrenheit) - ON MAIN THREAD
            DispatchQueue.main.async {
                country = response.sys.country
                temperature = response.main.temp
                feelsLike = response.main.feels_like
                condition = response.weather.first?.main ?? "Unknown"
                weatherIcon = weatherIconName(for: condition)
                humidity = response.main.humidity
                windSpeed = response.wind.speed
                uvIndex = 5
            }
        }
        
        // Fetch forecast
        weatherService.fetchForecast(for: cityName) { forecastResponse in
            guard let forecastResponse = forecastResponse else { return }
            
            // Process forecast data
            var dailyForecasts: [(String, String, Double, Double)] = []
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "EEEE"
            
            var processedDays: Set<String> = []
            
            for item in forecastResponse.list {
                let date = Date(timeIntervalSince1970: TimeInterval(item.dt))
                let dayName = dateFormatter.string(from: date)
                
                if !processedDays.contains(dayName) && item.dt_txt.contains("12:00:00") {
                    processedDays.insert(dayName)
                    
                    let high = item.main.temp
                    let low = item.main.temp - 10
                    let icon = weatherIconName(for: item.weather.first?.main ?? "Clear")
                    
                    dailyForecasts.append((dayName, icon, high, low))
                    
                    if dailyForecasts.count >= 5 { break }
                }
            }
            
            // Update forecast ON MAIN THREAD
            if !dailyForecasts.isEmpty {
                DispatchQueue.main.async {
                    forecast = dailyForecasts
                }
            }
        }
    }
}

#Preview {
    FavoritesView()
        .environmentObject(AppSettings())
        .environmentObject(FavoritesManager())
}
