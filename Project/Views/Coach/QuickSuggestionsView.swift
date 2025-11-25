//
//  QuickSuggestionsView.swift
//  Project
//
//  Created by Senior Developer on 25/11/2025.
//

import SwiftUI

struct QuickSuggestionsView: View {
    let suggestions: [String]
    let onSelect: (String) -> Void
    
    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            // Titre de la section
            HStack(spacing: 8) {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(.yellow)
                    .font(.subheadline)
                
                Text("Questions suggérées")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white.opacity(0.9))
            }
            .padding(.horizontal, 4)
            
            // Grille de suggestions
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(suggestions, id: \.self) { suggestion in
                    SuggestionCard(
                        text: suggestion,
                        onTap: {
                            onSelect(suggestion)
                        }
                    )
                }
            }
        }
        .padding(.horizontal, 4)
    }
}

// MARK: - Suggestion Card
struct SuggestionCard: View {
    let text: String
    let onTap: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            let impact = UIImpactFeedbackGenerator(style: .light)
            impact.impactOccurred()
            onTap()
        }) {
            HStack(spacing: 8) {
                Image(systemName: iconForSuggestion(text))
                    .font(.system(size: 16))
                    .foregroundColor(.blue.opacity(0.8))
                    .frame(width: 24)
                
                Text(text)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.leading)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
                
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(isPressed ? 0.15 : 0.1),
                                Color.white.opacity(isPressed ? 0.1 : 0.05)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.white.opacity(0.15), lineWidth: 1)
            )
            .shadow(
                color: Color.black.opacity(0.1),
                radius: isPressed ? 2 : 5,
                x: 0,
                y: isPressed ? 1 : 3
            )
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isPressed ? 0.97 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isPressed)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    isPressed = true
                }
                .onEnded { _ in
                    isPressed = false
                }
        )
    }
    
    // Fonction helper pour déterminer l'icône selon le contenu
    private func iconForSuggestion(_ text: String) -> String {
        let lowercased = text.lowercased()
        
        if lowercased.contains("programme") || lowercased.contains("plan") {
            return "calendar"
        } else if lowercased.contains("exercice") || lowercased.contains("mouvement") {
            return "figure.strengthtraining.traditional"
        } else if lowercased.contains("nutrition") || lowercased.contains("manger") || lowercased.contains("alimentation") {
            return "fork.knife"
        } else if lowercased.contains("perdre") || lowercased.contains("poids") {
            return "scalemass"
        } else if lowercased.contains("muscle") || lowercased.contains("prendre") {
            return "figure.arms.open"
        } else if lowercased.contains("conseil") || lowercased.contains("astuce") {
            return "star.fill"
        } else if lowercased.contains("repos") || lowercased.contains("récupération") {
            return "moon.stars.fill"
        } else if lowercased.contains("cardio") || lowercased.contains("course") {
            return "heart.fill"
        } else if lowercased.contains("force") || lowercased.contains("muscu") {
            return "dumbbell.fill"
        } else if lowercased.contains("étirement") || lowercased.contains("souplesse") {
            return "figure.flexibility"
        } else {
            return "bubble.left.fill"
        }
    }
}

// MARK: - Preview
#Preview {
    ZStack {
        LinearGradient(
            colors: [
                Color(red: 0.1, green: 0.1, blue: 0.2),
                Color(red: 0.05, green: 0.05, blue: 0.15)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
        
        VStack {
            Spacer()
            
            QuickSuggestionsView(
                suggestions: [
                    "Comment perdre du poids ?",
                    "Quel programme pour débutant ?",
                    "Conseils nutrition",
                    "Exercices pour les abdos"
                ],
                onSelect: { suggestion in
                    print("Selected: \(suggestion)")
                }
            )
            .padding()
            
            Spacer()
        }
    }
}
