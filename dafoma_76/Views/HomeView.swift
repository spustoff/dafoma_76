//
//  HomeView.swift
//  SerenityMap Most
//
//  Created by Вячеслав on 10/23/25.
//

import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @State private var showingTaskDetail = false
    @State private var selectedTask: UserTask?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    headerSection
                    
                    // Daily Tip Card
                    dailyTipCard
                    
                    // Progress Section
                    progressSection
                    
                    // Today's Tasks
                    todaysTasksSection
                    
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
            }
            .background(Color(UIColor.systemGroupedBackground))
            .navigationTitle("")
            .navigationBarHidden(true)
            .refreshable {
                viewModel.refreshData()
            }
        }
        .sheet(item: $selectedTask) { task in
            TaskDetailView(task: task) { updatedTask in
                viewModel.toggleTaskCompletion(updatedTask)
            }
        }
        .onAppear {
            viewModel.refreshData()
        }
    }
    
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(viewModel.greetingMessage)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Text("Ready to make today amazing?")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding(.horizontal, 4)
    }
    
    private var dailyTipCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: viewModel.todaysTip.category.icon)
                    .font(.title2)
                    .foregroundColor(Color(hex: "#f65505"))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Daily Inspiration")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .textCase(.uppercase)
                    
                    Text(viewModel.todaysTip.category.rawValue)
                        .font(.headline)
                        .foregroundColor(.primary)
                }
                
                Spacer()
                
                Button(action: {
                    viewModel.showingTipDetail = true
                }) {
                    Image(systemName: "arrow.up.right")
                        .font(.caption)
                        .foregroundColor(Color(hex: "#f65505"))
                        .padding(8)
                        .background(Color(hex: "#f65505").opacity(0.1))
                        .clipShape(Circle())
                }
            }
            
            Text(viewModel.todaysTip.title)
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            Text(viewModel.todaysTip.content)
                .font(.body)
                .foregroundColor(.secondary)
                .lineLimit(3)
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 2)
    }
    
    private var progressSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Today's Progress")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Text("\(viewModel.completedTasksCount)/\(viewModel.totalTasksCount)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 8)
                        .cornerRadius(4)
                    
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: "#f65505"), Color(hex: "#ff8c42")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * viewModel.completionPercentage, height: 8)
                        .cornerRadius(4)
                        .animation(.easeInOut(duration: 0.5), value: viewModel.completionPercentage)
                }
            }
            .frame(height: 8)
            
            Text(viewModel.motivationalMessage)
                .font(.subheadline)
                .foregroundColor(Color(hex: "#f65505"))
                .multilineTextAlignment(.center)
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 2)
    }
    
    private var todaysTasksSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Today's Focus")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Button("View All") {
                    // Navigate to tasks view
                }
                .font(.subheadline)
                .foregroundColor(Color(hex: "#f65505"))
            }
            
            if viewModel.todaysTasks.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 40))
                        .foregroundColor(Color(hex: "#f65505"))
                    
                    Text("All caught up!")
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text("You've completed all your tasks for today. Great job!")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.vertical, 20)
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.todaysTasks) { task in
                        TaskRowView(task: task) {
                            viewModel.toggleTaskCompletion(task)
                        } onTap: {
                            selectedTask = task
                        }
                    }
                }
            }
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 2)
    }
    
    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Quick Actions")
                .font(.headline)
                .foregroundColor(.primary)
            
            HStack(spacing: 12) {
                QuickActionButton(
                    title: "Add Task",
                    icon: "plus.circle.fill",
                    color: Color(hex: "#f65505")
                ) {
                    viewModel.showingAddTask = true
                }
                
                QuickActionButton(
                    title: "Journal",
                    icon: "book.fill",
                    color: Color(hex: "#003265")
                ) {
                    // Navigate to journal
                }
                
                QuickActionButton(
                    title: "Resources",
                    icon: "lightbulb.fill",
                    color: Color.orange
                ) {
                    // Navigate to resources
                }
            }
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 2)
    }
}

struct TaskRowView: View {
    let task: UserTask
    let onToggle: () -> Void
    let onTap: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            Button(action: onToggle) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundColor(task.isCompleted ? Color(hex: "#f65505") : .gray)
            }
            .buttonStyle(PlainButtonStyle())
            
            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundColor(task.isCompleted ? .secondary : .primary)
                    .strikethrough(task.isCompleted)
                
                if !task.description.isEmpty {
                    Text(task.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                
                HStack(spacing: 8) {
                    Label(task.category.rawValue, systemImage: task.category.icon)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    
                    if let dueDate = task.dueDate {
                        Label(formatDate(dueDate), systemImage: "clock")
                            .font(.caption2)
                            .foregroundColor(dueDate < Date() ? .red : .secondary)
                    }
                }
            }
            
            Spacer()
            
            Image(systemName: task.priority.icon)
                .font(.caption)
                .foregroundColor(Color(task.priority.color))
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
        .onTapGesture {
            onTap()
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        let calendar = Calendar.current
        if calendar.isDate(date, inSameDayAs: Date()) {
            return "Today"
        } else if calendar.isDate(date, equalTo: Date(), toGranularity: .weekOfYear) {
            formatter.dateFormat = "EEEE"
        } else {
            formatter.dateFormat = "MMM d"
        }
        return formatter.string(from: date)
    }
}

struct QuickActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                
                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(color.opacity(0.1))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct TaskDetailView: View {
    let task: UserTask
    let onToggle: (UserTask) -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 20) {
                Text(task.title)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                if !task.description.isEmpty {
                    Text(task.description)
                        .font(.body)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("Task Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(task.isCompleted ? "Mark Incomplete" : "Mark Complete") {
                        onToggle(task)
                        dismiss()
                    }
                    .foregroundColor(Color(hex: "#f65505"))
                }
            }
        }
    }
}

#Preview {
    HomeView()
}
