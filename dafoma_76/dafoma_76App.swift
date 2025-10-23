//
//  SerenityMapApp.swift
//  SerenityMap Most
//
//  Created by Вячеслав on 10/23/25.
//

import SwiftUI

@main
struct SerenityMapApp: App {
    @StateObject private var notificationService = NotificationService()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(notificationService)
                .onAppear {
                    // Initialize services
                    notificationService.requestPermission()
                }
        }
    }
}
