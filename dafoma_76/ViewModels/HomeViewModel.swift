//
//  HomeViewModel.swift
//  SerenityMap Most
//
//  Created by Вячеслав on 10/23/25.
//

import Foundation
import SwiftUI

class HomeViewModel: ObservableObject {
    @Published var todaysTip: Tip
    @Published var todaysTasks: [UserTask] = []
    @Published var completedTasksCount: Int = 0
    @Published var totalTasksCount: Int = 0
    @Published var showingAddTask = false
    @Published var showingTipDetail = false
    
    private let dataService = DataPersistenceService()
    
    init() {
        self.todaysTip = dataService.getTodaysTip()
        loadTodaysTasks()
    }
    
    func loadTodaysTasks() {
        let allTasks = dataService.userTasks
        let today = Calendar.current.startOfDay(for: Date())
        
        // Get tasks due today or overdue
        todaysTasks = allTasks.filter { task in
            if let dueDate = task.dueDate {
                return Calendar.current.startOfDay(for: dueDate) <= today
            }
            return !task.isCompleted // Include tasks without due dates if not completed
        }.prefix(5).map { $0 } // Limit to 5 tasks for home view
        
        updateTaskCounts()
    }
    
    func refreshData() {
        todaysTip = dataService.getTodaysTip()
        loadTodaysTasks()
    }
    
    func toggleTaskCompletion(_ task: UserTask) {
        dataService.toggleTaskCompletion(task)
        loadTodaysTasks()
        
        // Add a small haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
    }
    
    func addNewTask(_ task: UserTask) {
        dataService.addTask(task)
        loadTodaysTasks()
    }
    
    private func updateTaskCounts() {
        let allTasks = dataService.userTasks
        totalTasksCount = allTasks.count
        completedTasksCount = allTasks.filter { $0.isCompleted }.count
    }
    
    var completionPercentage: Double {
        guard totalTasksCount > 0 else { return 0 }
        return Double(completedTasksCount) / Double(totalTasksCount)
    }
    
    var motivationalMessage: String {
        let percentage = completionPercentage
        let userName = dataService.userName.isEmpty ? "there" : dataService.userName
        
        switch percentage {
        case 0.8...1.0:
            return "Amazing work, \(userName)! You're crushing your goals! 🎉"
        case 0.6..<0.8:
            return "Great progress, \(userName)! Keep up the momentum! 💪"
        case 0.4..<0.6:
            return "You're doing well, \(userName)! Stay focused! 🎯"
        case 0.2..<0.4:
            return "Every step counts, \(userName)! Keep going! 🌱"
        default:
            return "Ready to start your day, \(userName)? Let's do this! ✨"
        }
    }
    
    var greetingMessage: String {
        let hour = Calendar.current.component(.hour, from: Date())
        let userName = dataService.userName.isEmpty ? "" : ", \(dataService.userName)"
        
        switch hour {
        case 5..<12:
            return "Good Morning\(userName)"
        case 12..<17:
            return "Good Afternoon\(userName)"
        case 17..<21:
            return "Good Evening\(userName)"
        default:
            return "Good Night\(userName)"
        }
    }
    
    func getTasksForCategory(_ category: UserTask.TaskCategory) -> [UserTask] {
        return dataService.userTasks.filter { $0.category == category && !$0.isCompleted }
    }
    
    func getUpcomingTasks() -> [UserTask] {
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
        return dataService.userTasks.filter { task in
            if let dueDate = task.dueDate {
                return dueDate > Date() && dueDate <= tomorrow && !task.isCompleted
            }
            return false
        }.sorted { task1, task2 in
            guard let date1 = task1.dueDate, let date2 = task2.dueDate else { return false }
            return date1 < date2
        }
    }
}
