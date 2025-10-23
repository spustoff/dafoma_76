//
//  Tip.swift
//  SerenityMap Most
//
//  Created by Вячеслав on 10/23/25.
//

import Foundation

struct Tip: Identifiable, Codable {
    let id = UUID()
    let title: String
    let content: String
    let category: TipCategory
    let date: Date
    
    enum TipCategory: String, CaseIterable, Codable {
        case mindfulness = "Mindfulness"
        case productivity = "Productivity"
        case wellness = "Wellness"
        case motivation = "Motivation"
        case relationships = "Relationships"
        
        var icon: String {
            switch self {
            case .mindfulness: return "leaf.fill"
            case .productivity: return "target"
            case .wellness: return "heart.fill"
            case .motivation: return "flame.fill"
            case .relationships: return "person.2.fill"
            }
        }
    }
}

extension Tip {
    static let sampleTips: [Tip] = [
        Tip(title: "Morning Mindfulness", content: "Start your day with 5 minutes of deep breathing. Focus on your breath and set a positive intention for the day ahead.", category: .mindfulness, date: Date()),
        Tip(title: "Productivity Boost", content: "Use the 2-minute rule: if a task takes less than 2 minutes, do it immediately instead of adding it to your to-do list.", category: .productivity, date: Date()),
        Tip(title: "Wellness Check", content: "Take a moment to check in with your body. Notice any tension and gently stretch or adjust your posture.", category: .wellness, date: Date()),
        Tip(title: "Daily Motivation", content: "Remember: progress, not perfection. Every small step forward is a victory worth celebrating.", category: .motivation, date: Date()),
        Tip(title: "Connection Matters", content: "Reach out to someone you care about today. A simple message can brighten both your day and theirs.", category: .relationships, date: Date())
    ]
}
