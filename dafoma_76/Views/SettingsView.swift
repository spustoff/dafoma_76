//
//  SettingsView.swift
//  SerenityMap Most
//
//  Created by Вячеслав on 10/23/25.
//

import SwiftUI

struct SettingsView: View {
    @StateObject private var dataService = DataPersistenceService()
    @EnvironmentObject var notificationService: NotificationService
    @State private var showingDeleteAlert = false
    @State private var showingAbout = false
    
    var body: some View {
        NavigationView {
            List {
                // Profile Section
                profileSection
                
                // Notifications Section
                notificationsSection
                
                // Data & Privacy Section
                dataPrivacySection
                
                // About Section
                aboutSection
            }
            .navigationTitle("Settings")
        }
        .alert("Reset App Data", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                resetAppData()
            }
        } message: {
            Text("This will delete all your journal entries, tasks, and reset your preferences. This action cannot be undone.")
        }
        .sheet(isPresented: $showingAbout) {
            AboutView()
        }
    }
    
    private var profileSection: some View {
        Section("Profile") {
            HStack {
                Image(systemName: "person.circle.fill")
                    .font(.title2)
                    .foregroundColor(Color(hex: "#f65505"))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(dataService.userName.isEmpty ? "User" : dataService.userName)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text("SerenityMap Member")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            .padding(.vertical, 4)
            
            NavigationLink(destination: ProfileEditView()) {
                Label("Edit Profile", systemImage: "pencil")
            }
            
            NavigationLink(destination: GoalsView()) {
                Label("My Goals", systemImage: "target")
            }
        }
    }
    
    private var notificationsSection: some View {
        Section("Notifications") {
            HStack {
                Label("Enable Notifications", systemImage: "bell")
                
                Spacer()
                
                Toggle("", isOn: $dataService.notificationsEnabled)
                    .onChange(of: dataService.notificationsEnabled) { enabled in
                        if enabled {
                            notificationService.requestPermission()
                        } else {
                            notificationService.cancelAllNotifications()
                        }
                    }
            }
            
            if dataService.notificationsEnabled {
                NavigationLink(destination: NotificationSettingsView()) {
                    Label("Notification Times", systemImage: "clock")
                }
            }
        }
    }
    
    private var dataPrivacySection: some View {
        Section("Data & Privacy") {
            NavigationLink(destination: DataExportView()) {
                Label("Export Data", systemImage: "square.and.arrow.up")
            }
            
            Button(action: {
                showingDeleteAlert = true
            }) {
                Label("Reset App Data", systemImage: "trash")
                    .foregroundColor(.red)
            }
        }
    }
    
    private var aboutSection: some View {
        Section("About") {
            Button(action: {
                showingAbout = true
            }) {
                Label("About SerenityMap", systemImage: "info.circle")
                    .foregroundColor(.primary)
            }
            
            HStack {
                Label("Version", systemImage: "number")
                Spacer()
                Text("1.0.0")
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private func resetAppData() {
        dataService.resetApp()
        notificationService.cancelAllNotifications()
        
        // Show success feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
    }
}

struct ProfileEditView: View {
    @StateObject private var dataService = DataPersistenceService()
    @State private var userName: String = ""
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            Form {
                Section("Personal Information") {
                    HStack {
                        Text("Name")
                        TextField("Enter your name", text: $userName)
                            .multilineTextAlignment(.trailing)
                    }
                }
                
                Section("Preferences") {
                    // Add more profile preferences here
                }
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        dataService.userName = userName
                        dismiss()
                    }
                    .foregroundColor(Color(hex: "#f65505"))
                }
            }
        }
        .onAppear {
            userName = dataService.userName
        }
    }
}

struct GoalsView: View {
    @StateObject private var dataService = DataPersistenceService()
    @State private var selectedGoals: Set<String> = []
    @Environment(\.dismiss) private var dismiss
    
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
    
    var body: some View {
        NavigationView {
            List {
                Section("Select Your Goals") {
                    ForEach(availableGoals, id: \.self) { goal in
                        HStack {
                            Button(action: {
                                toggleGoal(goal)
                            }) {
                                HStack {
                                    Image(systemName: selectedGoals.contains(goal) ? "checkmark.circle.fill" : "circle")
                                        .foregroundColor(selectedGoals.contains(goal) ? Color(hex: "#f65505") : .gray)
                                    
                                    Text(goal)
                                        .foregroundColor(.primary)
                                    
                                    Spacer()
                                }
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                }
            }
            .navigationTitle("My Goals")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        dataService.userGoals = Array(selectedGoals)
                        dismiss()
                    }
                    .foregroundColor(Color(hex: "#f65505"))
                }
            }
        }
        .onAppear {
            selectedGoals = Set(dataService.userGoals)
        }
    }
    
    private func toggleGoal(_ goal: String) {
        if selectedGoals.contains(goal) {
            selectedGoals.remove(goal)
        } else {
            selectedGoals.insert(goal)
        }
    }
}

struct NotificationSettingsView: View {
    @StateObject private var dataService = DataPersistenceService()
    @State private var morningTime = Date()
    @State private var eveningTime = Date()
    
    var body: some View {
        Form {
            Section("Daily Reminders") {
                DatePicker("Morning Motivation", selection: $morningTime, displayedComponents: .hourAndMinute)
                    .onChange(of: morningTime) { time in
                        dataService.morningNotificationTime = time.timeIntervalSince1970
                    }
                
                DatePicker("Evening Reflection", selection: $eveningTime, displayedComponents: .hourAndMinute)
                    .onChange(of: eveningTime) { time in
                        dataService.eveningNotificationTime = time.timeIntervalSince1970
                    }
            }
            
            Section {
                Text("Notifications help you stay consistent with your mindfulness practice. You can adjust these times to fit your schedule.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .navigationTitle("Notification Times")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            morningTime = Date(timeIntervalSince1970: dataService.morningNotificationTime)
            eveningTime = Date(timeIntervalSince1970: dataService.eveningNotificationTime)
        }
    }
}

struct DataExportView: View {
    @StateObject private var dataService = DataPersistenceService()
    @State private var showingShareSheet = false
    @State private var exportData = ""
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "square.and.arrow.up")
                .font(.system(size: 60))
                .foregroundColor(Color(hex: "#f65505"))
            
            VStack(spacing: 8) {
                Text("Export Your Data")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Download a copy of your journal entries, tasks, and settings")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            Button(action: {
                generateExportData()
                showingShareSheet = true
            }) {
                Text("Export Data")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 30)
                    .padding(.vertical, 12)
                    .background(Color(hex: "#f65505"))
                    .cornerRadius(25)
            }
            
            Spacer()
        }
        .padding()
        .navigationTitle("Export Data")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingShareSheet) {
            ShareSheet(items: [exportData])
        }
    }
    
    private func generateExportData() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = .prettyPrinted
        
        let exportModel = ExportData(
            userName: dataService.userName,
            userGoals: dataService.userGoals,
            journalEntries: dataService.journalEntries,
            userTasks: dataService.userTasks,
            exportDate: Date()
        )
        
        if let data = try? encoder.encode(exportModel),
           let jsonString = String(data: data, encoding: .utf8) {
            exportData = jsonString
        }
    }
}

struct ExportData: Codable {
    let userName: String
    let userGoals: [String]
    let journalEntries: [JournalEntry]
    let userTasks: [UserTask]
    let exportDate: Date
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // App Icon and Name
                    VStack(spacing: 12) {
                        Image(systemName: "leaf.fill")
                            .font(.system(size: 80))
                            .foregroundColor(Color(hex: "#f65505"))
                        
                        Text("SerenityMap Most")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        Text("Version 1.0.0")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    // Description
                    VStack(alignment: .leading, spacing: 16) {
                        Text("About SerenityMap")
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        Text("SerenityMap Most is your companion for mindful living and personal growth. Our app helps you build meaningful habits, practice mindfulness, and track your journey toward a more fulfilling life.")
                            .font(.body)
                            .foregroundColor(.secondary)
                            .lineSpacing(4)
                        
                        Text("Features:")
                            .font(.headline)
                            .foregroundColor(.primary)
                            .padding(.top, 8)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            FeatureRow(icon: "lightbulb.fill", text: "Daily inspiration and tips")
                            FeatureRow(icon: "checkmark.circle.fill", text: "Task and goal tracking")
                            FeatureRow(icon: "book.fill", text: "Personal journaling")
                            FeatureRow(icon: "doc.text.fill", text: "Curated resources")
                            FeatureRow(icon: "bell.fill", text: "Mindful reminders")
                        }
                    }
                    
                    Spacer()
                }
                .padding()
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(Color(hex: "#f65505"))
                }
            }
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.body)
                .foregroundColor(Color(hex: "#f65505"))
                .frame(width: 20)
            
            Text(text)
                .font(.body)
                .foregroundColor(.secondary)
            
            Spacer()
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(NotificationService())
}
