import SwiftUI

// This class manages app settings and shares them across all views
class AppSettings: ObservableObject {
    // @Published means: when this changes, update all views using it
    @Published var useFahrenheit: Bool {
        didSet {
            // Save to device storage whenever it changes
            UserDefaults.standard.set(useFahrenheit, forKey: "useFahrenheit")
        }
    }
    
    @Published var useLocation: Bool {
        didSet {
            UserDefaults.standard.set(useLocation, forKey: "useLocation")
        }
    }
    
    // Initialize - load saved settings when app starts
    init() {
        // Load saved value, or default to true (Fahrenheit)
        self.useFahrenheit = UserDefaults.standard.object(forKey: "useFahrenheit") as? Bool ?? true
        self.useLocation = UserDefaults.standard.bool(forKey: "useLocation")
    }
    
    // Helper function to convert temperature
    func convertTemp(_ fahrenheit: Double) -> Double {
        if useFahrenheit {
            return fahrenheit
        } else {
            // Convert F to C: (F - 32) × 5/9
            return (fahrenheit - 32) * 5 / 9
        }
    }
    
    // Get the temperature unit symbol
    var tempUnit: String {
        useFahrenheit ? "°F" : "°C"
    }
}
