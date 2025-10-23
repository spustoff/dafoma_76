//
//  Task.swift
//  SerenityMap Most
//
//  Created by Вячеслав on 10/23/25.
//

import Foundation

struct UserTask: Identifiable, Codable {
    let id = UUID()
    var title: String
    var description: String
    var isCompleted: Bool
    var priority: Priority
    var category: TaskCategory
    var dueDate: Date?
    var createdDate: Date
    var completedDate: Date?
    
    enum Priority: String, CaseIterable, Codable {
        case low = "Low"
        case medium = "Medium"
        case high = "High"
        
        var color: String {
            switch self {
            case .low: return "green"
            case .medium: return "orange"
            case .high: return "red"
            }
        }
        
        var icon: String {
            switch self {
            case .low: return "arrow.down.circle.fill"
            case .medium: return "minus.circle.fill"
            case .high: return "arrow.up.circle.fill"
            }
        }
    }
    
    enum TaskCategory: String, CaseIterable, Codable {
        case personal = "Personal"
        case health = "Health"
        case career = "Career"
        case learning = "Learning"
        case relationships = "Relationships"
        
        var icon: String {
            switch self {
            case .personal: return "person.fill"
            case .health: return "heart.fill"
            case .career: return "briefcase.fill"
            case .learning: return "book.fill"
            case .relationships: return "person.2.fill"
            }
        }
    }
    
    init(title: String, description: String = "", priority: Priority = .medium, category: TaskCategory = .personal, dueDate: Date? = nil) {
        self.title = title
        self.description = description
        self.isCompleted = false
        self.priority = priority
        self.category = category
        self.dueDate = dueDate
        self.createdDate = Date()
        self.completedDate = nil
    }
}

extension UserTask {
    static let sampleTasks: [UserTask] = [
        UserTask(title: "Morning Meditation", description: "Practice 10 minutes of mindfulness meditation", priority: .high, category: .health, dueDate: Calendar.current.date(byAdding: .hour, value: 2, to: Date())),
        UserTask(title: "Read 20 Pages", description: "Continue reading personal development book", priority: .medium, category: .learning),
        UserTask(title: "Call Mom", description: "Check in with family", priority: .medium, category: .relationships),
        UserTask(title: "Exercise", description: "30 minutes of physical activity", priority: .high, category: .health),
        UserTask(title: "Journal Writing", description: "Reflect on today's experiences", priority: .low, category: .personal)
    ]
}
