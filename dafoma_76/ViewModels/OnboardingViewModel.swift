//
//  OnboardingViewModel.swift
//  SerenityMap Most
//
//  Created by Вячеслав on 10/23/25.
//

import Foundation
import SwiftUI

class OnboardingViewModel: ObservableObject {
    @Published var currentStep: Int = 0
    @Published var userName: String = ""
    @Published var selectedGoals: Set<String> = []
    @Published var isCompleted: Bool = false
    
    private let dataService = DataPersistenceService()
    
    let totalSteps = 4
    
    let availableGoals = [
        "Improve mindfulness",
        "Build better habits",
        "Reduce stress",
        "Increase productivity",
        "Better sleep",
        "Exercise regularly",
        "Practice gratitude",
        "Learn new skills",
        "Strengthen relationships",
        "Find work-life balance"
    ]
    
    let onboardingSteps = [
        OnboardingStep(
            title: "Welcome to SerenityMap",
            subtitle: "Your journey to mindful living starts here",
            description: "Discover daily inspiration, track your progress, and build meaningful habits that enhance your well-being.",
            imageName: "leaf.fill",
            color: Color(hex: "#f65505")
        ),
        OnboardingStep(
            title: "What's Your Name?",
            subtitle: "Let's personalize your experience",
            description: "We'll use your name to create a more personal and engaging experience throughout the app.",
            imageName: "person.fill",
            color: Color(hex: "#003265")
        ),
        OnboardingStep(
            title: "Set Your Goals",
            subtitle: "What would you like to focus on?",
            description: "Choose the areas you'd like to improve. We'll tailor your daily tips and tasks accordingly.",
            imageName: "target",
            color: Color(hex: "#f65505")
        ),
        OnboardingStep(
            title: "You're All Set!",
            subtitle: "Ready to begin your journey?",
            description: "Everything is configured. Let's start building a more mindful and fulfilling daily routine together.",
            imageName: "checkmark.circle.fill",
            color: Color(hex: "#003265")
        )
    ]
    
    init() {
        loadOnboardingState()
    }
    
    func nextStep() {
        if currentStep < totalSteps - 1 {
            currentStep += 1
            saveOnboardingState()
        } else {
            completeOnboarding()
        }
    }
    
    func previousStep() {
        if currentStep > 0 {
            currentStep -= 1
            saveOnboardingState()
        }
    }
    
    func completeOnboarding() {
        dataService.hasCompletedOnboarding = true
        dataService.userName = userName
        dataService.userGoals = Array(selectedGoals)
        isCompleted = true
        
        // Initialize with sample data
        if dataService.userTasks.isEmpty {
            for task in UserTask.sampleTasks {
                dataService.addTask(task)
            }
        }
        
        if dataService.journalEntries.isEmpty {
            for entry in JournalEntry.sampleEntries {
                dataService.addJournalEntry(entry)
            }
        }
    }
    
    func toggleGoal(_ goal: String) {
        if selectedGoals.contains(goal) {
            selectedGoals.remove(goal)
        } else {
            selectedGoals.insert(goal)
        }
    }
    
    private func loadOnboardingState() {
        currentStep = dataService.onboardingStep
        userName = dataService.userName
        selectedGoals = Set(dataService.userGoals)
        isCompleted = dataService.hasCompletedOnboarding
    }
    
    private func saveOnboardingState() {
        dataService.onboardingStep = currentStep
        dataService.userName = userName
        dataService.userGoals = Array(selectedGoals)
    }
    
    var canProceed: Bool {
        switch currentStep {
        case 1: return !userName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case 2: return !selectedGoals.isEmpty
        default: return true
        }
    }
    
    var currentOnboardingStep: OnboardingStep {
        return onboardingSteps[currentStep]
    }
}

struct OnboardingStep {
    let title: String
    let subtitle: String
    let description: String
    let imageName: String
    let color: Color
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
