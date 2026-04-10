import Orion
import UIKit

struct Prefs {
    static var enable = true
    static var dateFormat = "MM/dd"
    static var dateRowStyle = 0
    static var dayOfWeekStyle = 0

    static func load() {
        CFPreferencesAppSynchronize("com.tuan.weatherplus15" as CFString)
        let path = "/var/jb/var/mobile/Library/Preferences/com.tuan.weatherplus15.plist"
        guard let dict = NSDictionary(contentsOfFile: path) as? [String: Any] else { return }

        enable = dict["enable"] as? Bool ?? true
        dateFormat = dict["dateFormat"] as? String ?? "MM/dd"
        dateRowStyle = dict["dateRowStyle"] as? Int ?? 0
        dayOfWeekStyle = dict["dayOfWeekStyle"] as? Int ?? 0
    }
}

let dayOfWeekStrings = [
    ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"],
    ["Sun.", "Mon.", "Tue.", "Wed.", "Thu.", "Fri.", "Sat."],
    ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]
]

class DayForecastViewHook: ClassHook<UIView> {
    static let targetName = "WADayForecastView"

    func setForecast(_ forecast: AnyObject, temperatureUnit: Int32) {
        orig.setForecast(forecast, temperatureUnit: temperatureUnit) 
        
        guard Prefs.enable else { return }
        
        // --- BỘ LỌC BỌC GIÁP CHỐNG CRASH ---
        // Ép kiểu về NSObject để dùng hàm kiểm tra
        guard let nsForecast = forecast as? NSObject else { return }
        
        // Kiểm tra xem Apple có còn giữ lại các biến này trên iOS 15 không?
        let hasDayNumber = nsForecast.responds(to: Selector("dayNumber"))
        let hasDayOfWeek = nsForecast.responds(to: Selector("dayOfWeek"))
        let hasLabel = target.responds(to: Selector("dayNameLabel"))
        
        // NẾU APPLE ĐÃ XÓA (Như trên iOS 15), THÌ THOÁT NGAY LẬP TỨC ĐỂ KHÔNG BỊ VĂNG APP!
        guard hasDayNumber, hasDayOfWeek, hasLabel else { 
            return 
        }
        
        // Nếu an toàn (như trên iOS 14 trở xuống) thì mới bắt đầu xử lý móc dữ liệu
        let dayNumber = nsForecast.value(forKey: "dayNumber") as? Int ?? 0
        let dayOfWeek = nsForecast.value(forKey: "dayOfWeek") as? Int ?? 1
        guard let dayNameLabel = target.value(forKey: "dayNameLabel") as? UILabel else { return }

        var dayComponent = DateComponents()
        dayComponent.day = dayNumber
        guard let nextDate = Calendar.current.date(byAdding: dayComponent, to: Date()) else { return }

        let formatter = DateFormatter()
        formatter.dateFormat = Prefs.dateFormat
        let stringFromDate = formatter.string(from: nextDate)

        var dayOfWeekText = dayNameLabel.text ?? ""
        if Prefs.dayOfWeekStyle != 0 {
            let arrayIndex = min(max(Prefs.dayOfWeekStyle, 0), 2)
            let dayIndex = min(max(dayOfWeek - 1, 0), 6)
            dayOfWeekText = dayOfWeekStrings[arrayIndex][dayIndex]
        }

        switch Prefs.dateRowStyle {
        case 0: dayOfWeekText = "\(dayOfWeekText) \(stringFromDate)"
        case 1: dayOfWeekText = "\(dayOfWeekText) - \(stringFromDate)"
        case 2: dayOfWeekText = "\(dayOfWeekText) (\(stringFromDate))"
        default: dayOfWeekText = "\(dayOfWeekText) \(stringFromDate)"
        }

        dayNameLabel.text = dayOfWeekText
    }
}

struct WeatherPlus15: Tweak {
    init() {
        Prefs.load()
        let name = CFNotificationName("com.tuan.weatherplus15/ReloadPrefs" as CFString)
        CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(), nil, { _, _, _, _, _ in Prefs.load() }, name.rawValue, nil, .deliverImmediately)
    }
}
