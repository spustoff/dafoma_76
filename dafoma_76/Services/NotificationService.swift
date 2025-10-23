//
//  NotificationService.swift
//  SerenityMap Most
//
//  Created by Вячеслав on 10/23/25.
//

import Foundation
import UserNotifications
import SwiftUI

class NotificationService: ObservableObject {
    @Published var isAuthorized = false
    
    init() {
        checkAuthorizationStatus()
    }
    
    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            DispatchQueue.main.async {
                self.isAuthorized = granted
            }
            
            if granted {
                self.scheduleDefaultNotifications()
            }
        }
    }
    
    private func checkAuthorizationStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.isAuthorized = settings.authorizationStatus == .authorized
            }
        }
    }
    
    func scheduleDefaultNotifications() {
        // Morning motivation
        scheduleDailyNotification(
            identifier: "morning_motivation",
            title: "Good Morning! 🌅",
            body: "Start your day with intention. Check your daily tip!",
            hour: 8,
            minute: 0
        )
        
        // Evening reflection
        scheduleDailyNotification(
            identifier: "evening_reflection",
            title: "Time to Reflect 🌙",
            body: "How was your day? Take a moment to journal your thoughts.",
            hour: 20,
            minute: 0
        )
        
        // Midday mindfulness
        scheduleDailyNotification(
            identifier: "midday_mindfulness",
            title: "Mindful Moment 🧘‍♀️",
            body: "Take a deep breath and center yourself.",
            hour: 14,
            minute: 0
        )
    }
    
    private func scheduleDailyNotification(identifier: String, title: String, body: String, hour: Int, minute: Int) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        
        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error.localizedDescription)")
            }
        }
    }
    
    func scheduleCustomNotification(title: String, body: String, date: Date) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: date.timeIntervalSinceNow, repeats: false)
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling custom notification: \(error.localizedDescription)")
            }
        }
    }
    
    func cancelNotification(identifier: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
    }
    
    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}
