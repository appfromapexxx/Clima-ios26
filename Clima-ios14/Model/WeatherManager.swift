//
//  WeatherManager.swift
//  Clima-ios14
//
//  Created by 程式猿 on 2021/2/28.
//

import Foundation
import CoreLocation

protocol WeatherManagerDelegate: AnyObject {
    func didUpdateWeather(_ weatherManager: WeatherManager, weather: WeatherModel)
    func didFailWithError(_ error: WeatherManagerError)
}

enum WeatherManagerError: Error {
    case missingAPIKey
    case invalidURL
    case invalidResponse
    case requestFailed(Error)
    case decodingFailed(Error)
}

final class WeatherManager {
    
    private let session: URLSession
    private let apiKey: String
    private let baseURL = URL(string: "https://api.openweathermap.org/data/2.5/weather")!
    
    weak var delegate: WeatherManagerDelegate?
    
    init(session: URLSession = .shared, apiKey: String = WeatherManager.readAPIKey()) {
        self.session = session
        self.apiKey = apiKey
    }
    
    func fetchWeather(cityName: String) {
        requestWeather(queryItems: [URLQueryItem(name: "q", value: cityName)])
    }
    
    func fetchWeather(lat: CLLocationDegrees, lon: CLLocationDegrees) {
        requestWeather(queryItems: [
            URLQueryItem(name: "lat", value: String(lat)),
            URLQueryItem(name: "lon", value: String(lon))
        ])
    }
    
    private func requestWeather(queryItems: [URLQueryItem]) {
        guard !apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            delegate?.didFailWithError(.missingAPIKey)
            return
        }
        
        var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false)
        components?.queryItems = [
            URLQueryItem(name: "appid", value: apiKey),
            URLQueryItem(name: "units", value: "metric")
        ] + queryItems
        
        guard let url = components?.url else {
            delegate?.didFailWithError(.invalidURL)
            return
        }
        
        let task = session.dataTask(with: url) { [weak self] data, response, error in
            guard let self = self else { return }
            
            if let error = error {
                self.delegate?.didFailWithError(.requestFailed(error))
                return
            }
            
            guard
                let httpResponse = response as? HTTPURLResponse,
                (200..<300).contains(httpResponse.statusCode),
                let data = data
            else {
                self.delegate?.didFailWithError(.invalidResponse)
                return
            }
            
            do {
                let weather = try self.parseJSON(data)
                self.delegate?.didUpdateWeather(self, weather: weather)
            } catch {
                self.delegate?.didFailWithError(.decodingFailed(error))
            }
        }
        task.resume()
    }
    
    private func parseJSON(_ weatherData: Data) throws -> WeatherModel {
        let decoder = JSONDecoder()
        let decodedData = try decoder.decode(WeatherData.self, from: weatherData)
        let temp = decodedData.main.temp
        let id = decodedData.weather.first?.id ?? 0
        let name = decodedData.name
        
        return WeatherModel(conditionId: id, cityName: name, temp: temp)
    }
    
    private static func readAPIKey() -> String {
        (Bundle.main.infoDictionary?["OPEN_WEATHER_API_KEY"] as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }
    
}
