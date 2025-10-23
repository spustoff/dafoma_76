//
//  OnboardingView.swift
//  SerenityMap Most
//
//  Created by Вячеслав on 10/23/25.
//

import SwiftUI

struct OnboardingView: View {
    @StateObject private var viewModel = OnboardingViewModel()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [Color(hex: "#003265"), Color(hex: "#ffffff")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Progress indicator
                HStack {
                    ForEach(0..<viewModel.totalSteps, id: \.self) { step in
                        Rectangle()
                            .fill(step <= viewModel.currentStep ? Color(hex: "#f65505") : Color.gray.opacity(0.3))
                            .frame(height: 4)
                            .animation(.easeInOut(duration: 0.3), value: viewModel.currentStep)
                    }
                }
                .padding(.horizontal)
                .padding(.top, 20)
                
                Spacer()
                
                // Content
                VStack(spacing: 30) {
                    // Icon
                    Image(systemName: viewModel.currentOnboardingStep.imageName)
                        .font(.system(size: 80, weight: .light))
                        .foregroundColor(viewModel.currentOnboardingStep.color)
                        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: viewModel.currentStep)
                    
                    // Text content
                    VStack(spacing: 16) {
                        Text(viewModel.currentOnboardingStep.title)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                            .multilineTextAlignment(.center)
                        
                        Text(viewModel.currentOnboardingStep.subtitle)
                            .font(.title2)
                            .fontWeight(.medium)
                            .foregroundColor(Color(hex: "#f65505"))
                            .multilineTextAlignment(.center)
                        
                        Text(viewModel.currentOnboardingStep.description)
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                    }
                    
                    // Step-specific content
                    stepSpecificContent
                }
                .padding(.horizontal, 30)
                
                Spacer()
                
                // Navigation buttons
                HStack(spacing: 20) {
                    if viewModel.currentStep > 0 {
                        Button("Back") {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                viewModel.previousStep()
                            }
                        }
                        .foregroundColor(Color(hex: "#003265"))
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(25)
                    }
                    
                    Button(viewModel.currentStep == viewModel.totalSteps - 1 ? "Get Started" : "Continue") {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            viewModel.nextStep()
                        }
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(
                        viewModel.canProceed ? Color(hex: "#f65505") : Color.gray.opacity(0.5)
                    )
                    .cornerRadius(25)
                    .disabled(!viewModel.canProceed)
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 50)
            }
        }
        .onChange(of: viewModel.isCompleted) { completed in
            if completed {
                dismiss()
            }
        }
    }
    
    @ViewBuilder
    private var stepSpecificContent: some View {
        switch viewModel.currentStep {
        case 1:
            nameInputStep
        case 2:
            goalsSelectionStep
        default:
            EmptyView()
        }
    }
    
    private var nameInputStep: some View {
        VStack(spacing: 20) {
            TextField("Enter your name", text: $viewModel.userName)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .font(.title3)
                .padding(.horizontal, 20)
                .submitLabel(.done)
        }
    }
    
    private var goalsSelectionStep: some View {
        VStack(spacing: 20) {
            Text("Select 3-5 goals that resonate with you:")
                .font(.headline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(viewModel.availableGoals, id: \.self) { goal in
                    goalButton(goal)
                }
            }
            .padding(.horizontal, 10)
        }
    }
    
    private func goalButton(_ goal: String) -> some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                viewModel.toggleGoal(goal)
            }
        }) {
            HStack {
                Image(systemName: viewModel.selectedGoals.contains(goal) ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(viewModel.selectedGoals.contains(goal) ? Color(hex: "#f65505") : .gray)
                
                Text(goal)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.primary)
                
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(viewModel.selectedGoals.contains(goal) ? Color(hex: "#f65505").opacity(0.1) : Color.gray.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(viewModel.selectedGoals.contains(goal) ? Color(hex: "#f65505") : Color.gray.opacity(0.3), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    OnboardingView()
}
