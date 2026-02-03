import SwiftUI

struct WeatherView: View {
    // Get the shared settings
    @EnvironmentObject var appSettings: AppSettings
    @EnvironmentObject var favoritesManager: FavoritesManager  // Add this
    
    // Weather service
    @StateObject private var weatherService = WeatherService()
    
    // Variables to store weather data (always store in Fahrenheit from API)
    @State private var cityName = "Barcelona"
    @State private var country = "Spain"
    @State private var temperature = 48.0
    @State private var feelsLike = 45.0
    @State private var condition = "Rain"
    @State private var weatherIcon = "cloud.rain.fill"
    @State private var humidity = 53
    @State private var windSpeed = 9.0
    @State private var uvIndex = 5
    @State private var isFirstLoad = true
    
    // For navigation to search view
    @State private var navigateToSearch = false
    @State private var searchText = ""
    
    // 5-day forecast data (temperatures in Fahrenheit)
    @State private var forecast: [(String, String, Double, Double)] = [
        ("Today", "cloud.rain.fill", 88, 79),
        ("Mon", "cloud.fill", 85, 75),
        ("Tue", "sun.max.fill", 90, 78),
        ("Wed", "cloud.rain.fill", 82, 72),
        ("Thu", "cloud.sun.fill", 86, 76)
    ]
    
    // Computed property to check if current city is favorite
    private var isFavorite: Bool {
        favoritesManager.isFavorite(cityName: cityName)
    }
    
    var body: some View {
        NavigationStack {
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
                            // Top section with city name and buttons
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
                                
                                // Search button with NavigationLink
                                NavigationLink(destination: SearchView(onSearch: { city in
                                    loadWeather(for: city)
                                })) {
                                    Image(systemName: "magnifyingglass")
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
            .onAppear {
                // Only load Barcelona on first launch
                if isFirstLoad {
                    loadWeather(for: "Barcelona")
                    isFirstLoad = false
                }
            }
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
    func loadWeather(for city: String) {
        // Fetch current weather
        weatherService.fetchWeather(for: city) { response in
            guard let response = response else { return }
            
            // Update UI with real data (store in Fahrenheit) - ON MAIN THREAD
            DispatchQueue.main.async {
                cityName = response.name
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
        weatherService.fetchForecast(for: city) { forecastResponse in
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

struct SearchView: View {
    @State private var searchText = ""
    var onSearch: (String) -> Void
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(spacing: 20) {
            TextField("Enter city name", text: $searchText)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding()
            
            Button(action: {
                if !searchText.isEmpty {
                    onSearch(searchText)  // Fixed: was just (searchText)
                    dismiss()
                }
            }) {
                Text("Search")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(12)
            }
            .padding(.horizontal)
            
            Spacer()
        }
        .navigationTitle("Search City")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    WeatherView()
        .environmentObject(AppSettings())
}
