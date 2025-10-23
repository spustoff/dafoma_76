//
//  JournalView.swift
//  SerenityMap Most
//
//  Created by Вячеслав on 10/23/25.
//

import SwiftUI

struct JournalView: View {
    @StateObject private var dataService = DataPersistenceService()
    @State private var showingNewEntry = false
    @State private var selectedEntry: JournalEntry?
    @State private var searchText = ""
    
    var filteredEntries: [JournalEntry] {
        if searchText.isEmpty {
            return dataService.journalEntries
        } else {
            return dataService.journalEntries.filter { entry in
                entry.title.localizedCaseInsensitiveContains(searchText) ||
                entry.content.localizedCaseInsensitiveContains(searchText) ||
                entry.tags.contains { $0.localizedCaseInsensitiveContains(searchText) }
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search bar
                SearchBar(text: $searchText)
                    .padding(.horizontal)
                    .padding(.bottom, 10)
                
                if filteredEntries.isEmpty {
                    emptyStateView
                } else {
                    // Entries list
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(filteredEntries) { entry in
                                JournalEntryCard(entry: entry) {
                                    selectedEntry = entry
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
            }
            .background(Color(UIColor.systemGroupedBackground))
            .navigationTitle("Journal")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingNewEntry = true
                    }) {
                        Image(systemName: "plus")
                            .foregroundColor(Color(hex: "#f65505"))
                    }
                }
            }
        }
        .sheet(isPresented: $showingNewEntry) {
            JournalEntryEditor(entry: nil) { newEntry in
                dataService.addJournalEntry(newEntry)
            }
        }
        .sheet(item: $selectedEntry) { entry in
            JournalEntryEditor(entry: entry) { updatedEntry in
                dataService.updateJournalEntry(updatedEntry)
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: "book.closed")
                .font(.system(size: 60))
                .foregroundColor(Color(hex: "#f65505").opacity(0.6))
            
            VStack(spacing: 8) {
                Text("Start Your Journal")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text("Capture your thoughts, feelings, and daily reflections")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            Button(action: {
                showingNewEntry = true
            }) {
                Text("Write First Entry")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 30)
                    .padding(.vertical, 12)
                    .background(Color(hex: "#f65505"))
                    .cornerRadius(25)
            }
            
            Spacer()
        }
    }
}

struct JournalEntryCard: View {
    let entry: JournalEntry
    let onTap: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    if !entry.title.isEmpty {
                        Text(entry.title)
                            .font(.headline)
                            .foregroundColor(.primary)
                            .lineLimit(1)
                    }
                    
                    Text(formatDate(entry.createdDate))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Mood indicator
                HStack(spacing: 4) {
                    Text(entry.mood.emoji)
                        .font(.title3)
                    
                    Text(entry.mood.rawValue)
                        .font(.caption)
                        .foregroundColor(Color(entry.mood.color))
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color(entry.mood.color).opacity(0.1))
                .cornerRadius(8)
            }
            
            // Content preview
            if !entry.content.isEmpty {
                Text(entry.content)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)
            }
            
            // Prompt if available
            if let prompt = entry.prompt {
                HStack {
                    Image(systemName: "lightbulb.fill")
                        .font(.caption)
                        .foregroundColor(Color(hex: "#f65505"))
                    
                    Text("Prompt: \(prompt)")
                        .font(.caption)
                        .foregroundColor(Color(hex: "#f65505"))
                        .lineLimit(2)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color(hex: "#f65505").opacity(0.1))
                .cornerRadius(8)
            }
            
            // Tags
            if !entry.tags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(entry.tags, id: \.self) { tag in
                            Text("#\(tag)")
                                .font(.caption)
                                .foregroundColor(Color(hex: "#003265"))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color(hex: "#003265").opacity(0.1))
                                .cornerRadius(6)
                        }
                    }
                    .padding(.horizontal, 1)
                }
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
        .contentShape(Rectangle())
        .onTapGesture {
            onTap()
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        let calendar = Calendar.current
        if calendar.isDate(date, inSameDayAs: Date()) {
            formatter.dateFormat = "'Today at' h:mm a"
        } else if calendar.isDate(date, inSameDayAs: calendar.date(byAdding: .day, value: -1, to: Date()) ?? Date()) {
            formatter.dateFormat = "'Yesterday at' h:mm a"
        } else if calendar.isDate(date, equalTo: Date(), toGranularity: .weekOfYear) {
            formatter.dateFormat = "EEEE 'at' h:mm a"
        } else {
            formatter.dateFormat = "MMM d, yyyy 'at' h:mm a"
        }
        return formatter.string(from: date)
    }
}

struct JournalEntryEditor: View {
    let entry: JournalEntry?
    let onSave: (JournalEntry) -> Void
    
    @State private var title: String = ""
    @State private var content: String = ""
    @State private var selectedMood: JournalEntry.Mood = .neutral
    @State private var tags: String = ""
    @State private var currentPrompt: String?
    
    @Environment(\.dismiss) private var dismiss
    
    var isEditing: Bool { entry != nil }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Prompt section (for new entries)
                    if !isEditing {
                        promptSection
                    }
                    
                    // Title
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Title (Optional)")
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        TextField("Give your entry a title...", text: $title)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    }
                    
                    // Mood selector
                    VStack(alignment: .leading, spacing: 8) {
                        Text("How are you feeling?")
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(JournalEntry.Mood.allCases, id: \.self) { mood in
                                    MoodButton(
                                        mood: mood,
                                        isSelected: selectedMood == mood
                                    ) {
                                        selectedMood = mood
                                    }
                                }
                            }
                            .padding(.horizontal, 1)
                        }
                    }
                    
                    // Content
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Your Thoughts")
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        if let prompt = currentPrompt {
                            Text("💭 \(prompt)")
                                .font(.subheadline)
                                .foregroundColor(Color(hex: "#f65505"))
                                .padding(.bottom, 8)
                        }
                        
                        TextEditor(text: $content)
                            .frame(minHeight: 200)
                            .padding(8)
                            .background(Color(UIColor.systemGray6))
                            .cornerRadius(8)
                    }
                    
                    // Tags
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Tags (comma separated)")
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        TextField("gratitude, reflection, goals...", text: $tags)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    }
                }
                .padding()
            }
            .background(Color(UIColor.systemGroupedBackground))
            .navigationTitle(isEditing ? "Edit Entry" : "New Entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveEntry()
                    }
                    .foregroundColor(Color(hex: "#f65505"))
                    .disabled(content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .onAppear {
            if let entry = entry {
                title = entry.title
                content = entry.content
                selectedMood = entry.mood
                tags = entry.tags.joined(separator: ", ")
                currentPrompt = entry.prompt
            } else {
                // Set random prompt for new entries
                currentPrompt = JournalEntry.samplePrompts.randomElement()
            }
        }
    }
    
    private var promptSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Today's Prompt")
                .font(.headline)
                .foregroundColor(.primary)
            
            if let prompt = currentPrompt {
                HStack {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(prompt)
                            .font(.body)
                            .foregroundColor(Color(hex: "#f65505"))
                        
                        Text("Feel free to use this prompt or write about anything on your mind.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        currentPrompt = JournalEntry.samplePrompts.randomElement()
                    }) {
                        Image(systemName: "arrow.clockwise")
                            .foregroundColor(Color(hex: "#f65505"))
                    }
                }
                .padding(16)
                .background(Color(hex: "#f65505").opacity(0.1))
                .cornerRadius(12)
            }
        }
    }
    
    private func saveEntry() {
        let tagArray = tags.split(separator: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        
        if let existingEntry = entry {
            var updatedEntry = existingEntry
            updatedEntry.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
            updatedEntry.updateContent(content)
            updatedEntry.updateMood(selectedMood)
            updatedEntry.tags = tagArray
            onSave(updatedEntry)
        } else {
            let newEntry = JournalEntry(
                title: title.trimmingCharacters(in: .whitespacesAndNewlines),
                content: content,
                mood: selectedMood,
                tags: tagArray,
                prompt: currentPrompt
            )
            onSave(newEntry)
        }
        
        dismiss()
    }
}

struct MoodButton: View {
    let mood: JournalEntry.Mood
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Text(mood.emoji)
                    .font(.title2)
                
                Text(mood.rawValue)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color(mood.color).opacity(0.2) : Color.clear)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isSelected ? Color(mood.color) : Color.gray.opacity(0.3), lineWidth: 1.5)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("Search entries...", text: $text)
                .textFieldStyle(PlainTextFieldStyle())
            
            if !text.isEmpty {
                Button(action: {
                    text = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color(UIColor.systemGray6))
        .cornerRadius(10)
    }
}

#Preview {
    JournalView()
}
