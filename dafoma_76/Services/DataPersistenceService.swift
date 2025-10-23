//
//  DataPersistenceService.swift
//  SerenityMap Most
//
//  Created by Вячеслав on 10/23/25.
//

import Foundation
import SwiftUI

class DataPersistenceService: ObservableObject {
    
    // MARK: - Onboarding
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding: Bool = false
    @AppStorage("onboardingStep") var onboardingStep: Int = 0
    @AppStorage("userName") var userName: String = ""
    @AppStorage("userGoals") var userGoalsData: Data = Data()
    
    // MARK: - Settings
    @AppStorage("notificationsEnabled") var notificationsEnabled: Bool = true
    @AppStorage("morningNotificationTime") var morningNotificationTime: Double = 8.0 * 3600 // 8:00 AM in seconds
    @AppStorage("eveningNotificationTime") var eveningNotificationTime: Double = 20.0 * 3600 // 8:00 PM in seconds
    @AppStorage("selectedTheme") var selectedTheme: String = "default"
    
    // MARK: - Journal Entries
    @AppStorage("journalEntries") private var journalEntriesData: Data = Data()
    
    var journalEntries: [JournalEntry] {
        get {
            if let decoded = try? JSONDecoder().decode([JournalEntry].self, from: journalEntriesData) {
                return decoded.sorted { $0.createdDate > $1.createdDate }
            }
            return []
        }
        set {
            if let encoded = try? JSONEncoder().encode(newValue) {
                journalEntriesData = encoded
            }
        }
    }
    
    // MARK: - Tasks
    @AppStorage("userTasks") private var userTasksData: Data = Data()
    
    var userTasks: [UserTask] {
        get {
            if let decoded = try? JSONDecoder().decode([UserTask].self, from: userTasksData) {
                return decoded.sorted { !$0.isCompleted && $1.isCompleted }
            }
            return []
        }
        set {
            if let encoded = try? JSONEncoder().encode(newValue) {
                userTasksData = encoded
            }
        }
    }
    
    // MARK: - Tips
    @AppStorage("dailyTips") private var dailyTipsData: Data = Data()
    
    var dailyTips: [Tip] {
        get {
            if let decoded = try? JSONDecoder().decode([Tip].self, from: dailyTipsData) {
                return decoded
            }
            return Tip.sampleTips
        }
        set {
            if let encoded = try? JSONEncoder().encode(newValue) {
                dailyTipsData = encoded
            }
        }
    }
    
    // MARK: - User Goals
    var userGoals: [String] {
        get {
            if let decoded = try? JSONDecoder().decode([String].self, from: userGoalsData) {
                return decoded
            }
            return []
        }
        set {
            if let encoded = try? JSONEncoder().encode(newValue) {
                userGoalsData = encoded
            }
        }
    }
    
    // MARK: - Methods
    func addJournalEntry(_ entry: JournalEntry) {
        var entries = journalEntries
        entries.append(entry)
        journalEntries = entries
    }
    
    func updateJournalEntry(_ entry: JournalEntry) {
        var entries = journalEntries
        if let index = entries.firstIndex(where: { $0.id == entry.id }) {
            entries[index] = entry
            journalEntries = entries
        }
    }
    
    func deleteJournalEntry(_ entry: JournalEntry) {
        var entries = journalEntries
        entries.removeAll { $0.id == entry.id }
        journalEntries = entries
    }
    
    func addTask(_ task: UserTask) {
        var tasks = userTasks
        tasks.append(task)
        userTasks = tasks
    }
    
    func updateTask(_ task: UserTask) {
        var tasks = userTasks
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[index] = task
            userTasks = tasks
        }
    }
    
    func deleteTask(_ task: UserTask) {
        var tasks = userTasks
        tasks.removeAll { $0.id == task.id }
        userTasks = tasks
    }
    
    func toggleTaskCompletion(_ task: UserTask) {
        var updatedTask = task
        updatedTask.isCompleted.toggle()
        updatedTask.completedDate = updatedTask.isCompleted ? Date() : nil
        updateTask(updatedTask)
    }
    
    func resetApp() {
        // Reset all app storage values
        hasCompletedOnboarding = false
        onboardingStep = 0
        userName = ""
        userGoalsData = Data()
        notificationsEnabled = true
        morningNotificationTime = 8.0 * 3600
        eveningNotificationTime = 20.0 * 3600
        selectedTheme = "default"
        journalEntriesData = Data()
        userTasksData = Data()
        dailyTipsData = Data()
    }
    
    func getTodaysTip() -> Tip {
        let tips = dailyTips
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        let index = (dayOfYear - 1) % tips.count
        return tips[index]
    }
}
