//
//  ResourcesView.swift
//  SerenityMap Most
//
//  Created by Вячеслав on 10/23/25.
//

import SwiftUI

struct ResourcesView: View {
    @State private var selectedCategory: ResourceCategory = .all
    @State private var searchText = ""
    
    var filteredResources: [Resource] {
        var resources = Resource.sampleResources
        
        if selectedCategory != .all {
            resources = resources.filter { $0.category == selectedCategory }
        }
        
        if !searchText.isEmpty {
            resources = resources.filter { resource in
                resource.title.localizedCaseInsensitiveContains(searchText) ||
                resource.description.localizedCaseInsensitiveContains(searchText) ||
                resource.tags.contains { $0.localizedCaseInsensitiveContains(searchText) }
            }
        }
        
        return resources
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search bar
                SearchBar(text: $searchText)
                    .padding(.horizontal)
                    .padding(.bottom, 10)
                
                // Category filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(ResourceCategory.allCases, id: \.self) { category in
                            CategoryButton(
                                category: category,
                                isSelected: selectedCategory == category
                            ) {
                                selectedCategory = category
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom, 16)
                
                // Resources list
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(filteredResources) { resource in
                            ResourceCard(resource: resource)
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .background(Color(UIColor.systemGroupedBackground))
            .navigationTitle("Resources")
        }
    }
}

struct ResourceCard: View {
    let resource: Resource
    @State private var showingDetail = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Image(systemName: resource.type.icon)
                    .font(.title2)
                    .foregroundColor(resource.type.color)
                    .frame(width: 24, height: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(resource.type.rawValue)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .textCase(.uppercase)
                    
                    Text(resource.category.rawValue)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(Color(hex: "#f65505"))
                }
                
                Spacer()
                
                if let duration = resource.duration {
                    Text(duration)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(6)
                }
            }
            
            // Title and description
            VStack(alignment: .leading, spacing: 8) {
                Text(resource.title)
                    .font(.headline)
                    .foregroundColor(.primary)
                    .lineLimit(2)
                
                Text(resource.description)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .lineLimit(3)
            }
            
            // Tags
            if !resource.tags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(resource.tags, id: \.self) { tag in
                            Text(tag)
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
            
            // Action button
            Button(action: {
                showingDetail = true
            }) {
                HStack {
                    Text("View \(resource.type.rawValue)")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Spacer()
                    
                    Image(systemName: "arrow.up.right")
                        .font(.caption)
                }
                .foregroundColor(Color(hex: "#f65505"))
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(hex: "#f65505").opacity(0.1))
                .cornerRadius(10)
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
        .sheet(isPresented: $showingDetail) {
            ResourceDetailView(resource: resource)
        }
    }
}

struct ResourceDetailView: View {
    let resource: Resource
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: resource.type.icon)
                                .font(.title)
                                .foregroundColor(resource.type.color)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(resource.type.rawValue)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .textCase(.uppercase)
                                
                                Text(resource.category.rawValue)
                                    .font(.headline)
                                    .foregroundColor(Color(hex: "#f65505"))
                            }
                            
                            Spacer()
                        }
                        
                        Text(resource.title)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                    }
                    
                    // Description
                    Text(resource.description)
                        .font(.body)
                        .foregroundColor(.secondary)
                        .lineSpacing(4)
                    
                    // Content
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Content")
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        Text(resource.content)
                            .font(.body)
                            .foregroundColor(.primary)
                            .lineSpacing(6)
                    }
                    
                    // Tags
                    if !resource.tags.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Tags")
                                .font(.headline)
                                .foregroundColor(.primary)
                            
                            LazyVGrid(columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ], spacing: 8) {
                                ForEach(resource.tags, id: \.self) { tag in
                                    Text(tag)
                                        .font(.caption)
                                        .foregroundColor(Color(hex: "#003265"))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(Color(hex: "#003265").opacity(0.1))
                                        .cornerRadius(8)
                                }
                            }
                        }
                    }
                    
                    Spacer(minLength: 20)
                }
                .padding()
            }
            .background(Color(UIColor.systemGroupedBackground))
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        // Share functionality
                    }) {
                        Image(systemName: "square.and.arrow.up")
                            .foregroundColor(Color(hex: "#f65505"))
                    }
                }
            }
        }
    }
}

struct CategoryButton: View {
    let category: ResourceCategory
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 6) {
                Image(systemName: category.icon)
                    .font(.caption)
                
                Text(category.rawValue)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            .foregroundColor(isSelected ? .white : Color(hex: "#f65505"))
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(isSelected ? Color(hex: "#f65505") : Color(hex: "#f65505").opacity(0.1))
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Resource Models

enum ResourceCategory: String, CaseIterable {
    case all = "All"
    case mindfulness = "Mindfulness"
    case productivity = "Productivity"
    case wellness = "Wellness"
    case relationships = "Relationships"
    case personal = "Personal Growth"
    
    var icon: String {
        switch self {
        case .all: return "square.grid.2x2"
        case .mindfulness: return "leaf.fill"
        case .productivity: return "target"
        case .wellness: return "heart.fill"
        case .relationships: return "person.2.fill"
        case .personal: return "arrow.up.right.circle.fill"
        }
    }
}

enum ResourceType: String, CaseIterable {
    case article = "Article"
    case podcast = "Podcast"
    case video = "Video"
    case exercise = "Exercise"
    
    var icon: String {
        switch self {
        case .article: return "doc.text.fill"
        case .podcast: return "waveform"
        case .video: return "play.rectangle.fill"
        case .exercise: return "figure.walk"
        }
    }
    
    var color: Color {
        switch self {
        case .article: return Color(hex: "#003265")
        case .podcast: return Color.purple
        case .video: return Color.red
        case .exercise: return Color(hex: "#f65505")
        }
    }
}

struct Resource: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let content: String
    let type: ResourceType
    let category: ResourceCategory
    let duration: String?
    let tags: [String]
    let url: String?
}

extension Resource {
    static let sampleResources: [Resource] = [
        Resource(
            title: "The Power of Present Moment Awareness",
            description: "Learn how to cultivate mindfulness in your daily life through simple breathing techniques and awareness practices.",
            content: """
            Mindfulness is the practice of being fully present in the moment, aware of where you are and what you're doing, without being overly reactive or overwhelmed by what's happening around you.

            Here are some key principles to get started:

            1. **Start with your breath**: Focus on the sensation of breathing in and out. This anchors you to the present moment.

            2. **Observe without judgment**: Notice your thoughts and feelings without trying to change them or judge them as good or bad.

            3. **Use your senses**: Engage with what you can see, hear, smell, taste, and touch right now.

            4. **Practice regularly**: Even 5 minutes a day can make a significant difference in your overall well-being.

            5. **Be patient with yourself**: Mindfulness is a skill that develops over time. Don't expect perfection immediately.

            Remember, the goal isn't to empty your mind or stop thinking entirely. It's about developing a different relationship with your thoughts and experiences.
            """,
            type: .article,
            category: .mindfulness,
            duration: "5 min read",
            tags: ["meditation", "breathing", "awareness", "beginner"],
            url: nil
        ),
        Resource(
            title: "Morning Routine for Peak Performance",
            description: "Discover how successful people structure their mornings to maximize productivity and set a positive tone for the day.",
            content: """
            A well-designed morning routine can transform your entire day. Here's a framework for creating your own peak performance morning:

            **The Foundation (30-60 minutes)**
            
            1. **Wake up early**: Give yourself time without rushing
            2. **Hydrate**: Start with a large glass of water
            3. **Move your body**: Light exercise or stretching
            4. **Mindfulness practice**: Meditation, journaling, or gratitude
            5. **Fuel properly**: Nutritious breakfast
            6. **Plan your day**: Review priorities and set intentions

            **Customization Tips:**
            - Start small: Begin with just 2-3 elements
            - Be consistent: Same time, same order
            - Prepare the night before: Lay out clothes, prep breakfast
            - Avoid screens for the first hour if possible
            - Listen to your body: Adjust based on your natural rhythms

            The key is consistency over perfection. A simple routine done daily is more powerful than a complex one done occasionally.
            """,
            type: .article,
            category: .productivity,
            duration: "7 min read",
            tags: ["morning routine", "habits", "productivity", "planning"],
            url: nil
        ),
        Resource(
            title: "Guided Body Scan Meditation",
            description: "A 15-minute guided meditation to help you relax, release tension, and connect with your body.",
            content: """
            This guided body scan meditation will help you develop awareness of physical sensations and promote deep relaxation.

            **Instructions:**
            
            Find a comfortable position lying down or sitting. Close your eyes and take three deep breaths.

            **The Practice:**
            
            1. **Start at the top of your head**: Notice any sensations - warmth, coolness, tingling, or tension
            
            2. **Move to your forehead**: Relax the muscles around your eyes and temples
            
            3. **Continue down your face**: Jaw, cheeks, and neck - let everything soften
            
            4. **Shoulders and arms**: Notice if you're holding tension here. Let your shoulders drop
            
            5. **Chest and heart area**: Feel your breath naturally rising and falling
            
            6. **Abdomen**: Notice the gentle expansion and contraction with each breath
            
            7. **Lower back and hips**: Send breath to any areas of tightness
            
            8. **Legs and feet**: From thighs to toes, notice and release

            **Closing:**
            Take a moment to feel your whole body. Notice the sense of relaxation and peace you've created. When ready, gently open your eyes.

            Practice this regularly to develop body awareness and stress relief.
            """,
            type: .exercise,
            category: .mindfulness,
            duration: "15 min",
            tags: ["meditation", "relaxation", "body awareness", "stress relief"],
            url: nil
        ),
        Resource(
            title: "Building Emotional Intelligence",
            description: "Learn practical strategies for understanding and managing your emotions while improving your relationships with others.",
            content: """
            Emotional intelligence (EQ) is the ability to recognize, understand, and manage our own emotions while effectively recognizing and responding to others' emotions.

            **The Four Components of EQ:**

            1. **Self-Awareness**
               - Recognize your emotions as they happen
               - Understand your emotional triggers
               - Know your strengths and limitations

            2. **Self-Management**
               - Control impulsive behaviors
               - Manage stress effectively
               - Adapt to change

            3. **Social Awareness**
               - Read others' emotions accurately
               - Understand social dynamics
               - Show empathy and compassion

            4. **Relationship Management**
               - Communicate clearly and effectively
               - Manage conflict constructively
               - Build and maintain healthy relationships

            **Practical Exercises:**

            - **Emotion journaling**: Write down what you're feeling and why
            - **Pause practice**: Take a breath before reacting
            - **Active listening**: Focus completely on understanding others
            - **Empathy building**: Try to see situations from others' perspectives

            Developing emotional intelligence is a lifelong journey that significantly improves both personal well-being and professional success.
            """,
            type: .article,
            category: .relationships,
            duration: "8 min read",
            tags: ["emotional intelligence", "relationships", "communication", "empathy"],
            url: nil
        ),
        Resource(
            title: "The Science of Habit Formation",
            description: "Understanding the psychology behind habits and how to build positive ones that stick.",
            content: """
            Habits are the brain's way of increasing efficiency. Understanding how they work helps us build better ones and break bad ones.

            **The Habit Loop:**

            1. **Cue**: The trigger that initiates the behavior
            2. **Routine**: The behavior itself
            3. **Reward**: The benefit you gain from the behavior

            **Building New Habits:**

            **Start Small**: Begin with habits so small they seem almost trivial
            - Want to exercise? Start with 2 push-ups
            - Want to meditate? Start with 1 minute
            - Want to read more? Start with 1 page

            **Stack Habits**: Attach new habits to existing ones
            - "After I pour my coffee, I will write in my gratitude journal"
            - "After I brush my teeth, I will do 10 squats"

            **Design Your Environment**: Make good habits obvious and bad habits invisible
            - Put your workout clothes next to your bed
            - Keep healthy snacks at eye level
            - Remove tempting apps from your phone's home screen

            **Track Your Progress**: What gets measured gets managed
            - Use a simple habit tracker
            - Celebrate small wins
            - Focus on consistency over perfection

            **The 2-Minute Rule**: When starting a new habit, it should take less than 2 minutes to complete.

            Remember: You don't rise to the level of your goals, you fall to the level of your systems.
            """,
            type: .article,
            category: .personal,
            duration: "10 min read",
            tags: ["habits", "psychology", "behavior change", "systems"],
            url: nil
        )
    ]
}

#Preview {
    ResourcesView()
}
