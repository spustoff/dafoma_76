//
//  JournalEntry.swift
//  SerenityMap Most
//
//  Created by Вячеслав on 10/23/25.
//

import Foundation

struct JournalEntry: Identifiable, Codable {
    let id = UUID()
    var title: String
    var content: String
    var mood: Mood
    var tags: [String]
    var createdDate: Date
    var lastModified: Date
    var prompt: String?
    
    enum Mood: String, CaseIterable, Codable {
        case excellent = "Excellent"
        case good = "Good"
        case neutral = "Neutral"
        case challenging = "Challenging"
        case difficult = "Difficult"
        
        var emoji: String {
            switch self {
            case .excellent: return "😊"
            case .good: return "🙂"
            case .neutral: return "😐"
            case .challenging: return "😔"
            case .difficult: return "😢"
            }
        }
        
        var color: String {
            switch self {
            case .excellent: return "green"
            case .good: return "blue"
            case .neutral: return "gray"
            case .challenging: return "orange"
            case .difficult: return "red"
            }
        }
    }
    
    init(title: String = "", content: String = "", mood: Mood = .neutral, tags: [String] = [], prompt: String? = nil) {
        self.title = title
        self.content = content
        self.mood = mood
        self.tags = tags
        self.createdDate = Date()
        self.lastModified = Date()
        self.prompt = prompt
    }
    
    mutating func updateContent(_ newContent: String) {
        self.content = newContent
        self.lastModified = Date()
    }
    
    mutating func updateMood(_ newMood: Mood) {
        self.mood = newMood
        self.lastModified = Date()
    }
}

extension JournalEntry {
    static let samplePrompts: [String] = [
        "What are three things you're grateful for today?",
        "Describe a moment when you felt truly peaceful.",
        "What challenge did you overcome recently, and how did it make you grow?",
        "Write about someone who inspires you and why.",
        "What would you tell your younger self?",
        "Describe your ideal day from start to finish.",
        "What are you most excited about right now?",
        "How did you show kindness to yourself or others today?",
        "What lesson did you learn this week?",
        "Write about a goal you're working towards and your progress."
    ]
    
    static let sampleEntries: [JournalEntry] = [
        JournalEntry(
            title: "Morning Reflections",
            content: "Started the day with meditation and felt centered. The sunrise was beautiful and reminded me to appreciate simple moments.",
            mood: .good,
            tags: ["morning", "meditation", "gratitude"],
            prompt: "What are three things you're grateful for today?"
        ),
        JournalEntry(
            title: "Challenging Day",
            content: "Work was stressful today, but I managed to stay calm and find solutions. Proud of how I handled the pressure.",
            mood: .challenging,
            tags: ["work", "stress", "growth"],
            prompt: "What challenge did you overcome recently, and how did it make you grow?"
        )
    ]
}
