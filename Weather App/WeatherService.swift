import SwiftUI

// This class handles fetching weather data from the API
class WeatherService: ObservableObject {
    // IMPORTANT: Replace with your actual API key from OpenWeatherMap
    private let apiKey = "7fcd9306a86e57865a6611fbe671a97e"
    
    // Published means: when this changes, update the UI
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    // Function to fetch weather for a city
    func fetchWeather(for city: String, completion: @escaping (WeatherResponse?) -> Void) {
        // Start loading
        isLoading = true
        errorMessage = nil
        
        // Build the API URL
        let cityEncoded = city.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? city
        let urlString = "https://api.openweathermap.org/data/2.5/weather?q=\(cityEncoded)&appid=\(apiKey)&units=imperial"
        
        // Check if URL is valid
        guard let url = URL(string: urlString) else {
            print("Invalid URL")
            isLoading = false
            errorMessage = "Invalid city name"
            completion(nil)
            return
        }
        
        // Make the network request
        URLSession.shared.dataTask(with: url) { data, response, error in
            // Move back to main thread to update UI
            DispatchQueue.main.async {
                self.isLoading = false
                
                // Check for errors
                if let error = error {
                    print("Network error: \(error.localizedDescription)")
                    self.errorMessage = "Network error. Please check your connection."
                    completion(nil)
                    return
                }
                
                // Check if we got data
                guard let data = data else {
                    print("No data received")
                    self.errorMessage = "No data received from server"
                    completion(nil)
                    return
                }
                
                // Try to decode the JSON response
                do {
                    let decoder = JSONDecoder()
                    let weatherResponse = try decoder.decode(WeatherResponse.self, from: data)
                    print("Weather fetched successfully for \(weatherResponse.name)")
                    completion(weatherResponse)
                } catch {
                    print("Decoding error: \(error)")
                    self.errorMessage = "City not found or invalid response"
                    completion(nil)
                }
            }
        }.resume() // Don't forget this - it starts the request!
    }
    
    // Function to fetch 5-day forecast
    func fetchForecast(for city: String, completion: @escaping (ForecastResponse?) -> Void) {
        let cityEncoded = city.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? city
        let urlString = "https://api.openweathermap.org/data/2.5/forecast?q=\(cityEncoded)&appid=\(apiKey)&units=imperial"
        
        guard let url = URL(string: urlString) else {
            completion(nil)
            return
        }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                guard let data = data, error == nil else {
                    completion(nil)
                    return
                }
                
                do {
                    let decoder = JSONDecoder()
                    let forecastResponse = try decoder.decode(ForecastResponse.self, from: data)
                    completion(forecastResponse)
                } catch {
                    print("Forecast decoding error: \(error)")
                    completion(nil)
                }
            }
        }.resume()
    }
}

// MARK: - Data Models (matching OpenWeatherMap API structure)

// Main weather response
struct WeatherResponse: Codable {
    let name: String // City name
    let sys: Sys
    let main: Main
    let weather: [Weather]
    let wind: Wind
}

struct Sys: Codable {
    let country: String
}

struct Main: Codable {
    let temp: Double
    let feels_like: Double
    let humidity: Int
}

struct Weather: Codable {
    let main: String // "Rain", "Clear", etc.
    let description: String
    let icon: String
}

struct Wind: Codable {
    let speed: Double
}

// Forecast response
struct ForecastResponse: Codable {
    let list: [ForecastItem]
}

struct ForecastItem: Codable {
    let dt: Int // Unix timestamp
    let main: Main
    let weather: [Weather]
    let dt_txt: String
}

// Helper to convert weather condition to SF Symbol icon
func weatherIconName(for condition: String) -> String {
    switch condition.lowercased() {
    case "clear":
        return "sun.max.fill"
    case "clouds":
        return "cloud.fill"
    case "rain", "drizzle":
        return "cloud.rain.fill"
    case "thunderstorm":
        return "cloud.bolt.fill"
    case "snow":
        return "cloud.snow.fill"
    case "mist", "fog", "haze":
        return "cloud.fog.fill"
    default:
        return "cloud.sun.fill"
    }
}
