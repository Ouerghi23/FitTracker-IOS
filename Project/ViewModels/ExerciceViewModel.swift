//
//  ExerciseViewModel.swift
//  Project
//
//  Created by Tekup-mac-9 on 12/11/2025.
//

import Foundation

class ExerciseViewModel: ObservableObject {
    @Published var exercises: [Exercise] = []
    @Published var isLoading = false
    @Published var errorMessage = ""
    
    private let apiService = ExerciseAPIService()
    
    // Cache pour éviter de refetch à chaque fois
    private var hasFetchedOnce = false
    
    func fetchExercises() {
        // Si déjà chargé, ne pas refetch
        if hasFetchedOnce && !exercises.isEmpty {
            debugLog("✅ Exercices déjà en cache:", exercises.count)
            return
        }
        
        isLoading = true
        errorMessage = ""
        
        debugLog("🔄 Chargement des exercices depuis l'API...")
        
        Task {
            do {
                let fetchedExercises = try await apiService.fetchExercises()
                
                await MainActor.run {
                    self.exercises = fetchedExercises
                    self.isLoading = false
                    self.hasFetchedOnce = true
                    
                    successLog("✅ Exercices chargés:", fetchedExercises.count)
                    
                    // Log des premiers exercices pour debugging
                    if let first = fetchedExercises.first {
                        debugLog("📋 Premier exercice:", first.name)
                    }
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "Erreur de chargement: \(error.localizedDescription)"
                    self.isLoading = false
                    
                    errorLog("❌ Erreur fetch exercices:", error.localizedDescription)
                    
                    // Charger des exercices de fallback
                    self.loadFallbackExercises()
                }
            }
        }
    }
    
    func searchExercises(by name: String) -> [Exercise] {
        if name.isEmpty {
            return exercises
        }
        
        let filtered = exercises.filter {
            $0.name.localizedCaseInsensitiveContains(name) ||
            $0.cleanDescription.localizedCaseInsensitiveContains(name)
        }
        
        debugLog("🔍 Recherche '\(name)': \(filtered.count) résultats")
        return filtered
    }
    
    // MARK: - Fallback Exercises
    // En cas d'échec de l'API, charger des exercices par défaut
    private func loadFallbackExercises() {
        debugLog("⚠️ Chargement des exercices de secours...")
        
        let fallbackExercises = [
            Exercise(id: 1, name: "Pompes", description: "Exercice de base pour le haut du corps", category: 1, muscles: nil, equipment: nil),
            Exercise(id: 2, name: "Squats", description: "Exercice pour les jambes et fessiers", category: 2, muscles: nil, equipment: nil),
            Exercise(id: 3, name: "Planche", description: "Exercice de gainage pour les abdominaux", category: 3, muscles: nil, equipment: nil),
            Exercise(id: 4, name: "Tractions", description: "Exercice pour le dos et les bras", category: 1, muscles: nil, equipment: nil),
            Exercise(id: 5, name: "Burpees", description: "Exercice cardio complet", category: 4, muscles: nil, equipment: nil),
            Exercise(id: 6, name: "Fentes", description: "Exercice pour les jambes", category: 2, muscles: nil, equipment: nil),
            Exercise(id: 7, name: "Dips", description: "Exercice pour les triceps et pectoraux", category: 1, muscles: nil, equipment: nil),
            Exercise(id: 8, name: "Mountain Climbers", description: "Exercice cardio et abdominaux", category: 3, muscles: nil, equipment: nil),
            Exercise(id: 9, name: "Jumping Jacks", description: "Échauffement cardio", category: 4, muscles: nil, equipment: nil),
            Exercise(id: 10, name: "Crunch", description: "Exercice pour les abdominaux", category: 3, muscles: nil, equipment: nil),
            Exercise(id: 11, name: "Développé couché", description: "Exercice pour les pectoraux avec haltères", category: 1, muscles: nil, equipment: nil),
            Exercise(id: 12, name: "Soulevé de terre", description: "Exercice complet pour le corps", category: 2, muscles: nil, equipment: nil),
            Exercise(id: 13, name: "Curl biceps", description: "Exercice pour les biceps", category: 1, muscles: nil, equipment: nil),
            Exercise(id: 14, name: "Extension triceps", description: "Exercice pour les triceps", category: 1, muscles: nil, equipment: nil),
            Exercise(id: 15, name: "Élévation latérale", description: "Exercice pour les épaules", category: 1, muscles: nil, equipment: nil),
            Exercise(id: 16, name: "Gainage latéral", description: "Exercice de gainage pour les obliques", category: 3, muscles: nil, equipment: nil),
            Exercise(id: 17, name: "Leg Press", description: "Exercice pour les jambes à la machine", category: 2, muscles: nil, equipment: nil),
            Exercise(id: 18, name: "Rowing", description: "Exercice pour le dos", category: 1, muscles: nil, equipment: nil),
            Exercise(id: 19, name: "Abdos vélo", description: "Exercice dynamique pour les abdominaux", category: 3, muscles: nil, equipment: nil),
            Exercise(id: 20, name: "Box Jump", description: "Exercice pliométrique pour les jambes", category: 4, muscles: nil, equipment: nil)
        ]
        
        self.exercises = fallbackExercises
        successLog("✅ Exercices de secours chargés:", fallbackExercises.count)
    }
}
