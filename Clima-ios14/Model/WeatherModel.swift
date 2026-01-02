//
//  WeatherModel.swift
//  Clima-ios14
//
//  Created by 程式猿 on 2021/2/28.
//

import Foundation

struct WeatherModel {
    let conditionId: Int
    let cityName: String
    let temp: Double
    
    var formattedTemperature: String {
        String(format: "%.1f", temp)
    }
    
    var conditionName: String {
        switch conditionId {
        case 200...232:
            return "cloud.bolt.rain.fill"
        case 300...321:
            return "cloud.drizzle"
        case 500...531:
            return "cloud.rain.fill"
        case 600...622:
            return "snow"
        case 701...781:
            return "cloud.fog"
        case 800:
            return "sun.max.fill"
        case 801...804:
            return "cloud.fill"
        default:
            return "questionmark.circle"
        }
    }
    
//    func getConditionName(weatherId: Int) -> String {
//        if weatherId < 233 {
//            return "cloud.bolt.fill"
//        } else if weatherId < 322 {
//            return "cloud.drizzle"
//        } else if weatherId < 532 {
//            return "cloud.rain.fill"
//        } else if weatherId < 623 {
//            return "snow"
//        } else if weatherId < 782 {
//            return "aqi.medium"
//        } else if weatherId == 800 {
//            return "sun.min"
//        } else {
//            return "smoke.fill"
//        }
//    }
}
