import SwiftUI

struct SettingsView: View {
    // Get the shared settings from ContentView
    @EnvironmentObject var appSettings: AppSettings
    
    var body: some View {
        ZStack {
            Color(red: 0.97, green: 0.98, blue: 0.99)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Text("Settings")
                    .font(.system(size: 34, weight: .bold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    .padding(.top, 50)
                
                // Temperature Unit
                VStack(alignment: .leading, spacing: 12) {
                    Text("Temperature Unit")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    HStack(spacing: 12) {
                        // Celsius button
                        Button(action: {
                            appSettings.useFahrenheit = false
                        }) {
                            Text("Celsius (°C)")
                                .font(.system(size: 16))
                                .foregroundColor(appSettings.useFahrenheit ? .gray : .white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(appSettings.useFahrenheit ? Color.gray.opacity(0.2) : Color.blue)
                                .cornerRadius(12)
                        }
                        
                        // Fahrenheit button
                        Button(action: {
                            appSettings.useFahrenheit = true
                        }) {
                            Text("Fahrenheit (°F)")
                                .font(.system(size: 16))
                                .foregroundColor(appSettings.useFahrenheit ? .white : .gray)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(appSettings.useFahrenheit ? Color.blue : Color.gray.opacity(0.2))
                                .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal)
                }
                
                // Use My Location
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Use My Location")
                            .font(.headline)
                        Text("Automatically detect your location")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    
                    Spacer()
                    
                    Toggle("", isOn: $appSettings.useLocation)
                        .labelsHidden()
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)
                .padding(.horizontal)
                
                Spacer()
                
                // App info
                VStack(spacing: 8) {
                    Text("Weather App")
                        .font(.system(size: 16))
                        .foregroundColor(.gray)
                    Text("Version 1.0.0")
                        .font(.system(size: 14))
                        .foregroundColor(.gray.opacity(0.7))
                }
                .padding(.bottom, 40)
            }
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(AppSettings()) // Needed for preview
}
