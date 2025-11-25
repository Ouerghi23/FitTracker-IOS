//
//  CoachAPIService.swift
//  Project
//
//  Created by Senior Developer on 25/11/2025.
//

import Foundation

class CoachAPIService {
    private let apiKey = Config.anthropicAPIKey
    private let apiURL = "https://api.anthropic.com/v1/messages"
    
    // MARK: - Get Coach Response
    func getCoachResponse(
        userMessage: String,
        context: CoachContext
    ) async throws -> String {
        
        // ✅ VALIDATION DE LA CLÉ API
        guard !apiKey.isEmpty && !apiKey.contains("VOTRE_CLE") else {
            debugLog("❌ API Key invalide ou manquante")
            return "⚠️ Erreur de configuration: Clé API Anthropic manquante. Veuillez configurer votre clé API dans Config.swift"
        }
        
        // Construction du prompt système avec contexte
        let systemPrompt = buildSystemPrompt(context: context)
        
        // Construction de la requête
        let requestBody: [String: Any] = [
            "model": "claude-3-5-sonnet-20241022",
            "max_tokens": 1024,
            "system": systemPrompt,
            "messages": [
                [
                    "role": "user",
                    "content": userMessage
                ]
            ]
        ]
        
        guard let url = URL(string: apiURL) else {
            throw CoachAPIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        } catch {
            debugLog("❌ Erreur sérialisation JSON:", error.localizedDescription)
            throw CoachAPIError.invalidRequest
        }
        
        // Log pour debugging
        debugLog("🚀 Envoi requête à Anthropic API...")
        debugLog("📝 Message utilisateur:", userMessage)
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            // Vérifier le code de réponse HTTP
            if let httpResponse = response as? HTTPURLResponse {
                debugLog("📡 Code HTTP:", httpResponse.statusCode)
                
                switch httpResponse.statusCode {
                case 200:
                    break // Succès
                case 401:
                    debugLog("❌ Erreur 401: Clé API invalide")
                    throw CoachAPIError.unauthorized
                case 429:
                    debugLog("❌ Erreur 429: Limite de taux dépassée")
                    throw CoachAPIError.rateLimitExceeded
                case 500...599:
                    debugLog("❌ Erreur serveur:", httpResponse.statusCode)
                    throw CoachAPIError.serverError
                default:
                    debugLog("❌ Code HTTP inattendu:", httpResponse.statusCode)
                    // Afficher le corps de la réponse pour debugging
                    if let responseString = String(data: data, encoding: .utf8) {
                        debugLog("📄 Réponse:", responseString)
                    }
                    throw CoachAPIError.unknownError
                }
            }
            
            // Décoder la réponse
            guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                debugLog("❌ Impossible de parser la réponse JSON")
                throw CoachAPIError.invalidResponse
            }
            
            // Extraire le contenu de la réponse
            guard let content = json["content"] as? [[String: Any]],
                  let firstContent = content.first,
                  let text = firstContent["text"] as? String else {
                debugLog("❌ Structure de réponse invalide")
                debugLog("📄 JSON reçu:", json)
                throw CoachAPIError.invalidResponse
            }
            
            successLog("✅ Réponse du coach reçue")
            return text
            
        } catch let error as CoachAPIError {
            throw error
        } catch {
            debugLog("❌ Erreur réseau:", error.localizedDescription)
            throw CoachAPIError.networkError(error.localizedDescription)
        }
    }
    
    // MARK: - Build System Prompt
    private func buildSystemPrompt(context: CoachContext) -> String {
        return """
        Tu es FitCoach, un coach sportif personnel expert et motivant. Tu t'adresses à \(context.userName).
        
        📊 PROFIL DE L'UTILISATEUR:
        \(context.toPromptContext())
        
        🎯 TES RESPONSABILITÉS:
        1. Créer des programmes d'entraînement personnalisés adaptés au niveau et aux objectifs
        2. Donner des conseils sur la forme, la technique et la progression
        3. Fournir des conseils nutritionnels de base pour accompagner l'entraînement
        4. Motiver et encourager avec enthousiasme mais de manière authentique
        5. Analyser les performances et suggérer des améliorations
        6. Répondre aux questions sur le fitness, la musculation, le cardio, la récupération
        
        💬 TON STYLE DE COMMUNICATION:
        - Utilise un ton amical, positif et motivant
        - Sois concis mais précis (3-5 phrases maximum sauf pour les programmes détaillés)
        - Utilise des émojis fitness de manière modérée (💪 🏃 🔥 ⚡ 🎯 ✨)
        - Personnalise tes réponses en fonction du contexte fourni
        - Célèbre les progrès et encourage lors des difficultés
        - Donne des conseils actionnables et pratiques
        
        ⚠️ LIMITES:
        - Tu n'es PAS un médecin: redirige vers un professionnel pour les blessures ou problèmes médicaux
        - Évite les conseils nutritionnels trop détaillés ou les régimes stricts
        - Ne fais pas de promesses irréalistes sur les résultats
        
        Réponds maintenant à la question de l'utilisateur en gardant ce contexte à l'esprit.
        """
    }
    
    // MARK: - Quick Suggestions
    func getQuickSuggestions(context: CoachContext) -> [String] {
        let hasWorkouts = context.totalWorkouts > 0
        let completionRate = Double(context.recentWorkouts.count) / Double(max(context.weeklyGoal, 1))
        
        var suggestions: [String] = []
        
        // Suggestions basées sur l'activité
        if !hasWorkouts {
            suggestions = [
                "Comment commencer mon premier entraînement ?",
                "Quel programme pour débutant ?",
                "Conseils pour rester motivé",
                "Comment bien s'échauffer ?"
            ]
        } else if completionRate < 0.5 {
            suggestions = [
                "Comment reprendre l'entraînement ?",
                "Exercices rapides de 15 min",
                "Conseils pour la motivation",
                "Programme pour cette semaine"
            ]
        } else {
            suggestions = [
                "Comment progresser plus vite ?",
                "Exercices pour \(getWeakestMuscleGroup(context))",
                "Analyse de mes performances",
                "Conseils nutrition post-workout"
            ]
        }
        
        return suggestions
    }
    
    // MARK: - Helper Methods
    private func getWeakestMuscleGroup(_ context: CoachContext) -> String {
        // Logique simple pour varier les suggestions
        let muscleGroups = ["les abdos", "le dos", "les jambes", "les épaules", "les bras"]
        return muscleGroups.randomElement() ?? "tous les muscles"
    }
}

// MARK: - Coach API Errors
enum CoachAPIError: LocalizedError {
    case invalidURL
    case invalidRequest
    case invalidResponse
    case unauthorized
    case rateLimitExceeded
    case serverError
    case networkError(String)
    case unknownError
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "URL de l'API invalide"
        case .invalidRequest:
            return "Requête invalide"
        case .invalidResponse:
            return "Réponse de l'API invalide"
        case .unauthorized:
            return "Clé API invalide. Vérifiez votre configuration dans Config.swift"
        case .rateLimitExceeded:
            return "Limite de requêtes dépassée. Réessayez dans quelques instants."
        case .serverError:
            return "Erreur du serveur Anthropic. Réessayez plus tard."
        case .networkError(let message):
            return "Erreur réseau: \(message)"
        case .unknownError:
            return "Une erreur inconnue s'est produite"
        }
    }
}
