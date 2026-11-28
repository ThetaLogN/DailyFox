//
//  FoxWidget.swift
//  FoxWidget - Versione Ottimizzata per Widget iOS
//
//  Created by Giorgio Martucci on 18/06/25.
//

import WidgetKit
import SwiftUI

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), rating: 7, animationPhase: 0)
    }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> ()) {
        let userDefaults = UserDefaults(suiteName: "group.com.giorgiomartucci.DailyFox")
        let ratingString = userDefaults?.string(forKey: "rating")
        let rating = Int(ratingString ?? "7") ?? 7
        let entry = SimpleEntry(date: Date(), rating: rating, animationPhase: 0)
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        let userDefaults = UserDefaults(suiteName: "group.com.giorgiomartucci.DailyFox")
        let ratingString = userDefaults?.string(forKey: "rating")
        let rating = Int(ratingString ?? "7") ?? 7
        
        var entries: [SimpleEntry] = []
        let currentDate = Date()
        
        // Crea più entry per simulare "animazione" tramite aggiornamenti
        for i in 0..<6 {
            let entryDate = Calendar.current.date(byAdding: .second, value: i * 5, to: currentDate)!
            let entry = SimpleEntry(date: entryDate, rating: rating, animationPhase: i % 8)
            entries.append(entry)
        }
        
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 1, to: currentDate)!
        let timeline = Timeline(entries: entries, policy: .after(nextUpdate))
        completion(timeline)
    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let rating: Int
    let animationPhase: Int // 0-3 per diversi stati di "animazione"
}

// Attivo automaticamente ogni anno dal 24 ottobre al 5 novembre (inclusi)
private var isHalloweenTheme: Bool {
    let components = Calendar.current.dateComponents([.month, .day], from: Date())
    guard let month = components.month, let day = components.day else { return false }
    return (month == 10 && day >= 24) || (month == 11 && day <= 5)
}

// Attivo automaticamente ogni anno dal 1° dicembre al 6 gennaio (inclusi)
private var isChristmasTheme: Bool {
    let components = Calendar.current.dateComponents([.month, .day], from: Date())
    guard let month = components.month, let day = components.day else { return false }
    return month == 12 || (month == 1 && day <= 6)
}

struct SantaHatView: View {
    let rotation: Double
    
    var body: some View {
        ZStack {
            // Ombra morbida sotto il bordo del cappello
            Ellipse()
                .fill(Color.black.opacity(0.28))
                .frame(width: 50, height: 11)
                .offset(y: 12)
            
            // Cono principale rosso velluto
            Triangle()
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.92, green: 0.16, blue: 0.20),
                            Color(red: 0.68, green: 0.08, blue: 0.12)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 36, height: 32)
                .offset(x: -1, y: -3)
            
            // Punta morbida piegata verso destra
            Triangle()
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.86, green: 0.13, blue: 0.17),
                            Color(red: 0.65, green: 0.07, blue: 0.11)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 18, height: 16)
                .rotationEffect(.degrees(52))
                .offset(x: 10, y: -13)
            
            // Pon-pon bianco soffice sulla punta
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.white,
                            Color(red: 0.91, green: 0.94, blue: 0.98)
                        ],
                        center: .topLeading,
                        startRadius: 1,
                        endRadius: 9
                    )
                )
                .frame(width: 11, height: 11)
                .shadow(color: Color.black.opacity(0.18), radius: 1.5, x: 0, y: 1)
                .offset(x: 18, y: -10)
            
            // Bordo soffice in pelliccia bianca sulla fronte
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white,
                            Color(red: 0.92, green: 0.94, blue: 0.97)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 44, height: 10)
                .overlay(
                    Capsule()
                        .stroke(Color(red: 0.82, green: 0.86, blue: 0.92), lineWidth: 0.6)
                )
                .offset(y: 9)
        }
        .rotationEffect(.degrees(rotation * 0.55))
    }
}

struct MiniChristmasTreeView: View {
    let rating: Int
    let animationPhase: Int
    
    private var glowOpacity: Double {
        let base = rating >= 7 ? 0.95 : 0.65
        return animationPhase % 2 == 0 ? base : base * 0.72
    }
    
    var body: some View {
        ZStack {
            // Alone caldo attorno all'alberello per giornate positive
            if rating >= 6 {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(red: 1.0, green: 0.85, blue: 0.35).opacity(0.32 * glowOpacity),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 2,
                            endRadius: 24
                        )
                    )
                    .frame(width: 46, height: 46)
                    .offset(y: -4)
            }
            
            // Ombra sulla neve
            Ellipse()
                .fill(Color(red: 0.15, green: 0.25, blue: 0.38).opacity(0.35))
                .frame(width: 26, height: 7)
                .offset(y: 15)
            
            // Tronco in legno
            RoundedRectangle(cornerRadius: 1.5)
                .fill(Color(red: 0.45, green: 0.27, blue: 0.15))
                .frame(width: 6, height: 8)
                .offset(y: 11)
            
            // Balza inferiore del pino
            Triangle()
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.13, green: 0.52, blue: 0.30),
                            Color(red: 0.07, green: 0.35, blue: 0.20)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 28, height: 16)
                .offset(y: 2)
            
            // Balza centrale del pino
            Triangle()
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.16, green: 0.58, blue: 0.34),
                            Color(red: 0.09, green: 0.40, blue: 0.23)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 22, height: 14)
                .offset(y: -5)
            
            // Balza superiore del pino
            Triangle()
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.20, green: 0.64, blue: 0.38),
                            Color(red: 0.11, green: 0.45, blue: 0.26)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 16, height: 12)
                .offset(y: -12)
            
            // Palline luminose sull'albero
            Circle()
                .fill(Color(red: 0.95, green: 0.22, blue: 0.25))
                .frame(width: 3.8, height: 3.8)
                .offset(x: -5, y: 4)
            Circle()
                .fill(Color(red: 1.0, green: 0.84, blue: 0.28).opacity(glowOpacity))
                .frame(width: 3.6, height: 3.6)
                .offset(x: 5, y: 1)
            Circle()
                .fill(Color(red: 0.95, green: 0.22, blue: 0.25))
                .frame(width: 3.4, height: 3.4)
                .offset(x: -2, y: -5)
            
            // Stellina dorata in punta
            StarShape()
                .fill(Color(red: 1.0, green: 0.86, blue: 0.28))
                .frame(width: 10, height: 10)
                .shadow(color: Color(red: 1.0, green: 0.85, blue: 0.30).opacity(glowOpacity), radius: 3)
                .offset(y: -19)
        }
    }
}

struct WitchHatView: View {
    let rotation: Double
    
    var body: some View {
        ZStack {
            // Ombra tesa
            Ellipse()
                .fill(Color.black.opacity(0.35))
                .frame(width: 56, height: 14)
                .offset(y: 12)
            
            // Tesa del cappello
            Ellipse()
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.22, green: 0.12, blue: 0.32),
                            Color(red: 0.12, green: 0.06, blue: 0.18)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 54, height: 13)
                .overlay(
                    Ellipse()
                        .stroke(Color(red: 0.45, green: 0.25, blue: 0.65).opacity(0.5), lineWidth: 0.8)
                )
                .offset(y: 10)
            
            // Cono del cappello
            Triangle()
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.28, green: 0.15, blue: 0.40),
                            Color(red: 0.14, green: 0.07, blue: 0.22)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 32, height: 34)
                .offset(y: -4)
            
            // Punta piegata del cappello
            Triangle()
                .fill(Color(red: 0.25, green: 0.13, blue: 0.36))
                .frame(width: 14, height: 12)
                .rotationEffect(.degrees(38))
                .offset(x: 6, y: -18)
            
            // Fascia arancione Halloween
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 1.0, green: 0.55, blue: 0.1),
                            Color(red: 0.85, green: 0.35, blue: 0.05)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: 28, height: 5)
                .offset(y: 8)
            
            // Fibbia dorata
            RoundedRectangle(cornerRadius: 1.5)
                .stroke(Color(red: 1.0, green: 0.82, blue: 0.25), lineWidth: 1.8)
                .frame(width: 7, height: 6)
                .offset(y: 8)
        }
        .rotationEffect(.degrees(rotation * 0.6))
    }
}

struct MiniPumpkinView: View {
    let rating: Int
    let animationPhase: Int
    
    private var glowColor: Color {
        rating >= 5
            ? Color(red: 1.0, green: 0.88, blue: 0.25)
            : Color(red: 0.9, green: 0.55, blue: 0.15)
    }
    
    private var glowOpacity: Double {
        let base = rating >= 7 ? 0.95 : 0.65
        return animationPhase % 2 == 0 ? base : base * 0.75
    }
    
    var body: some View {
        ZStack {
            // Bagliore esterno zucca
            if rating >= 6 {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.orange.opacity(0.35 * glowOpacity), Color.clear],
                            center: .center,
                            startRadius: 2,
                            endRadius: 22
                        )
                    )
                    .frame(width: 44, height: 44)
            }
            
            // Ombra a terra
            Ellipse()
                .fill(Color.black.opacity(0.35))
                .frame(width: 28, height: 8)
                .offset(y: 11)
            
            // Picciolo verde
            Capsule()
                .fill(Color(red: 0.25, green: 0.48, blue: 0.2))
                .frame(width: 4, height: 7)
                .rotationEffect(.degrees(-12))
                .offset(x: 1, y: -11)
            
            // Lobi laterali della zucca
            Ellipse()
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.95, green: 0.45, blue: 0.08),
                            Color(red: 0.78, green: 0.30, blue: 0.04)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 28, height: 21)
            
            // Lobo centrale della zucca
            Ellipse()
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 1.0, green: 0.55, blue: 0.12),
                            Color(red: 0.85, green: 0.36, blue: 0.05)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 16, height: 22)
            
            // Occhi intagliati a triangolo
            HStack(spacing: 5) {
                Triangle()
                    .fill(glowColor.opacity(glowOpacity))
                    .frame(width: 5, height: 5)
                Triangle()
                    .fill(glowColor.opacity(glowOpacity))
                    .frame(width: 5, height: 5)
            }
            .offset(y: -2)
            
            // Bocca intagliata della zucca
            Capsule()
                .fill(glowColor.opacity(glowOpacity))
                .frame(width: 11, height: 3)
                .offset(y: 5)
        }
    }
}

struct AnimeFoxView: View {
    let rating: Int
    let animationPhase: Int
    
    private var foxMainColor: Color {
        switch rating {
        case 1...2: return Color(red: 0.8, green: 0.5, blue: 0.3) // Marrone spento per tristezza
        case 3...4: return Color(red: 0.9, green: 0.6, blue: 0.35) // Marrone chiaro
        case 5...6: return Color(red: 0.95, green: 0.65, blue: 0.35) // Arancione naturale
        case 7...8: return Color(red: 0.98, green: 0.7, blue: 0.4) // Arancione caldo
        case 9...10: return Color(red: 1.0, green: 0.75, blue: 0.45) // Arancione dorato
        default: return Color(red: 0.95, green: 0.65, blue: 0.35)
        }
    }
    
    private var foxSecondaryColor: Color {
        foxMainColor.opacity(0.8)
    }
    
    private var foxBellyColor: Color {
        Color(red: 0.96, green: 0.94, blue: 0.88) // Bianco crema naturale
    }
    
    private var eyeType: String {
        // Blink occasionale basato sulla fase
        if animationPhase == 2 { return "closed" }
        
        switch rating {
        case 1...2: return "sad"
        case 3...4: return "neutral"
        case 5...6: return "normal"
        case 7...8: return "happy"
        case 9...10: return "sparkle"
        default: return "normal"
        }
    }
    
    private var tailPosition: Double {
        // Movimento coda basato sulla fase
        switch animationPhase {
        case 0: return -25
        case 1: return -15
        case 2: return 15
        case 3: return 25
        default: return 0
        }
    }
    
    private var earRotation: Double {
        // Movimento orecchie basato sulla fase
        animationPhase % 2 == 0 ? 5 : -5
    }
    
    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                // Corpo principale della volpe
                ZStack {
                    // Ombra
                    Ellipse()
                        .fill(Color.black.opacity((isHalloweenTheme || isChristmasTheme) ? 0.30 : 0.15))
                        .frame(width: 105, height: 80)
                        .offset(y: 5)
                    
                    // Corpo principale
                    Ellipse()
                        .fill(
                            LinearGradient(
                                colors: [foxMainColor, foxSecondaryColor, foxMainColor.opacity(0.9)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 95, height: 70)
                        .overlay(
                            Ellipse()
                                .fill(Color.white.opacity(0.3))
                                .frame(width: 35, height: 25)
                                .offset(x: -15, y: -15)
                        )
                    
                    // Pancia
                    Ellipse()
                        .fill(
                            RadialGradient(
                                colors: [foxBellyColor, foxBellyColor.opacity(0.8)],
                                center: .center,
                                startRadius: 5,
                                endRadius: 30
                            )
                        )
                        .frame(width: 55, height: 40)
                        .offset(y: 10)
                    
                    // Orecchie con movimento subtile
                    HStack(spacing: 45) {
                        // Orecchio sinistro
                        ZStack {
                            Triangle()
                                .fill(Color.black.opacity(0.1))
                                .frame(width: 24, height: 30)
                                .offset(x: 1, y: 1)
                                .rotationEffect(.degrees(earRotation))
                            
                            Triangle()
                                .fill(
                                    LinearGradient(
                                        colors: [foxMainColor, foxSecondaryColor],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .frame(width: 24, height: 30)
                                .rotationEffect(.degrees(earRotation))
                            
                            Triangle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color(red: 0.4, green: 0.2, blue: 0.15), Color(red: 0.3, green: 0.15, blue: 0.1)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .frame(width: 14, height: 18)
                                .offset(y: 3)
                                .rotationEffect(.degrees(earRotation))
                        }
                        
                        // Orecchio destro
                        ZStack {
                            Triangle()
                                .fill(Color.black.opacity(0.1))
                                .frame(width: 24, height: 30)
                                .offset(x: -1, y: 1)
                                .rotationEffect(.degrees(-earRotation))
                            
                            Triangle()
                                .fill(
                                    LinearGradient(
                                        colors: [foxMainColor, foxSecondaryColor],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .frame(width: 24, height: 30)
                                .rotationEffect(.degrees(-earRotation))
                            
                            Triangle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color(red: 0.4, green: 0.2, blue: 0.15), Color(red: 0.3, green: 0.15, blue: 0.1)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .frame(width: 14, height: 18)
                                .offset(y: 3)
                                .rotationEffect(.degrees(-earRotation))
                        }
                    }
                    .offset(y: -42)
                    
                    // Cappello stagionale sopra la testa (Halloween o Natale)
                    if isHalloweenTheme {
                        WitchHatView(rotation: earRotation)
                            .offset(y: -46)
                    } else if isChristmasTheme {
                        SantaHatView(rotation: earRotation)
                            .offset(y: -45)
                    }
                    
                    // Faccia
                    VStack(spacing: 6) {
                        // Occhi
                        HStack(spacing: 20) {
                            AnimeEye(type: eyeType, isLeft: true)
                            AnimeEye(type: eyeType, isLeft: false)
                        }
                        .offset(y: -5)
                        
                        // Naso
                        Triangle()
                            .fill(Color.black)
                            .frame(width: 6, height: 5)
                            .rotationEffect(.degrees(180))
                        
                        // Bocca
                        AnimeMouth(rating: rating, animationPhase: animationPhase)
                        
                        // Guance naturali per rating alto
                        if rating >= 8 {
                            HStack(spacing: 25) {
                                Circle()
                                    .fill(
                                        RadialGradient(
                                            colors: [Color(red: 0.9, green: 0.7, blue: 0.5).opacity(0.4), Color.clear],
                                            center: .center,
                                            startRadius: 2,
                                            endRadius: 8
                                        )
                                    )
                                    .frame(width: 10, height: 10)
                                    .opacity(animationPhase % 2 == 0 ? 0.6 : 0.3)
                                Circle()
                                    .fill(
                                        RadialGradient(
                                            colors: [Color(red: 0.9, green: 0.7, blue: 0.5).opacity(0.4), Color.clear],
                                            center: .center,
                                            startRadius: 2,
                                            endRadius: 8
                                        )
                                    )
                                    .frame(width: 10, height: 10)
                                    .opacity(animationPhase % 2 == 0 ? 0.6 : 0.3)
                            }
                            .offset(y: -12)
                        }
                    }
                    .offset(y: -5)
                }
                
                // Coda con movimento
                ZStack {
                    // Ombra coda
                    Ellipse()
                        .fill(Color.black.opacity(0.15))
                        .frame(width: 50, height: 22)
                        .rotationEffect(.degrees(tailPosition))
                        .offset(x: -45, y: 32)
                    
                    // Coda principale
                    Ellipse()
                        .fill(
                            LinearGradient(
                                colors: [foxMainColor, foxSecondaryColor, foxMainColor.opacity(0.9)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: 48, height: 20)
                        .rotationEffect(.degrees(tailPosition))
                        .offset(x: -45, y: 28)
                    
                    // Punta coda bianca
                    Ellipse()
                        .fill(
                            RadialGradient(
                                colors: [foxBellyColor, foxBellyColor.opacity(0.9)],
                                center: .center,
                                startRadius: 5,
                                endRadius: 15
                            )
                        )
                        .frame(width: 20, height: 14)
                        .rotationEffect(.degrees(tailPosition))
                        .offset(x: -58, y: 20)
                }
                
                // Elemento stagionale accanto alla volpe (zucca a Halloween, alberello a Natale)
                if isHalloweenTheme {
                    MiniPumpkinView(rating: rating, animationPhase: animationPhase)
                        .offset(x: 44, y: 26)
                } else if isChristmasTheme {
                    MiniChristmasTreeView(rating: rating, animationPhase: animationPhase)
                        .offset(x: 45, y: 22)
                }
            }
            .frame(height: 140) // Aumentato per dare più spazio senza i cuori
            

        }
        // Animazione di entrata subtile (questa funziona nei widget)
        .onAppear {
            // Solo animazioni molto brevi e semplici
        }
    }
}

struct AnimeEye: View {
    let type: String
    let isLeft: Bool
    
    var body: some View {
        ZStack {
            if type == "closed" {
                Capsule()
                    .fill(Color.black)
                    .frame(width: 18, height: 3)
            } else {
                // Base occhio
                Ellipse()
                    .fill(Color.white)
                    .frame(width: 18, height: 16)
                    .overlay(
                        Ellipse()
                            .stroke(Color.black.opacity(0.2), lineWidth: 0.5)
                    )
                
                // Pupilla
                Group {
                    switch type {
                    case "sad":
                        ZStack {
                            Ellipse() // Occhi più naturali invece di cerchi perfetti
                                .fill(Color.black)
                                .frame(width: 7, height: 8)
                            
                            // Lacrime multiple di diverse dimensioni
                            VStack(spacing: 2) {
                                // Lacrima grande principale
                                Ellipse()
                                    .fill(Color.blue.opacity(0.7))
                                    .frame(width: 8, height: 10)
                                    .offset(y: 12)
                                
                                // Lacrima media
                                Circle()
                                    .fill(Color.blue.opacity(0.6))
                                    .frame(width: 6, height: 6)
                                    .offset(x: -3, y: 18)
                                
                                // Lacrima piccola
                                Circle()
                                    .fill(Color.blue.opacity(0.5))
                                    .frame(width: 4, height: 4)
                                    .offset(x: 2, y: 22)
                            }
                        }
                    case "neutral":
                        Ellipse()
                            .fill(Color.black)
                            .frame(width: 6, height: 7)
                    case "normal":
                        ZStack {
                            Ellipse()
                                .fill(Color.black)
                                .frame(width: 8, height: 9)
                            Ellipse()
                                .fill(Color.white)
                                .frame(width: 2, height: 2)
                                .offset(x: -1.5, y: -1.5)
                        }
                    case "happy":
                        ZStack {
                            Ellipse()
                                .fill(Color.black)
                                .frame(width: 9, height: 10)
                            Ellipse()
                                .fill(Color.white)
                                .frame(width: 2.5, height: 2.5)
                                .offset(x: -2, y: -2)
                        }
                    case "sparkle":
                        ZStack {
                            Ellipse()
                                .fill(Color.black)
                                .frame(width: 9, height: 10)
                            Circle() // Riflesso naturale invece di stella
                                .fill(Color.white)
                                .frame(width: 3, height: 3)
                                .offset(x: -1.5, y: -1.5)
                        }
                    default:
                        Ellipse()
                            .fill(Color.black)
                            .frame(width: 8, height: 9)
                    }
                }
            }
        }
    }
}

struct AnimeMouth: View {
    let rating: Int
    let animationPhase: Int
    
    var body: some View {
        Group {
            switch rating {
            case 1...2:
                // BOCCA FELICE PER TRISTE (curva verso l'alto)
                Path { path in
                    path.move(to: CGPoint(x: 0, y: 4))
                    path.addCurve(to: CGPoint(x: 16, y: 4),
                                 control1: CGPoint(x: 4, y: 0),
                                 control2: CGPoint(x: 12, y: 0))
                }
                .stroke(Color.black, lineWidth: 2)
                .frame(width: 16, height: 8)
            case 3...4:
                Capsule()
                    .fill(Color.black)
                    .frame(width: 8, height: 2)
            case 5...6:
                Capsule()
                    .fill(Color.black)
                    .frame(width: 10, height: 2)
            case 7...8:
                // BOCCA TRISTE PER FELICE (curva verso il basso)
                ZStack {
                    Path { path in
                        path.move(to: CGPoint(x: 0, y: 0))
                        path.addCurve(to: CGPoint(x: 14, y: 0),
                                     control1: CGPoint(x: 3, y: 4),
                                     control2: CGPoint(x: 11, y: 4))
                    }
                    .stroke(Color.black, lineWidth: 2)
                    .frame(width: 14, height: 4)
                    
                    if isHalloweenTheme {
                        HStack(spacing: 6) {
                            Triangle()
                                .fill(Color.white)
                                .frame(width: 3, height: 3.5)
                                .rotationEffect(.degrees(180))
                            Triangle()
                                .fill(Color.white)
                                .frame(width: 3, height: 3.5)
                                .rotationEffect(.degrees(180))
                        }
                        .offset(y: 1.5)
                    }
                }
                .scaleEffect(animationPhase % 2 == 0 ? 1.1 : 1.0)
            case 9...10:
                // BOCCA TRISTE GRANDE PER MOLTO FELICE (curva verso il basso)
                ZStack {
                    Path { path in
                        path.move(to: CGPoint(x: 0, y: 0))
                        path.addCurve(to: CGPoint(x: 18, y: 0),
                                     control1: CGPoint(x: 4, y: 6),
                                     control2: CGPoint(x: 14, y: 6))
                    }
                    .stroke(Color.black, lineWidth: 2.5)
                    .frame(width: 18, height: 6)
                    
                    if isHalloweenTheme {
                        HStack(spacing: 8) {
                            Triangle()
                                .fill(Color.white)
                                .frame(width: 3.5, height: 4)
                                .rotationEffect(.degrees(180))
                            Triangle()
                                .fill(Color.white)
                                .frame(width: 3.5, height: 4)
                                .rotationEffect(.degrees(180))
                        }
                        .offset(y: 2)
                    }
                }
                .scaleEffect(animationPhase % 2 == 0 ? 1.15 : 1.0)
            default:
                Capsule()
                    .fill(Color.black)
                    .frame(width: 10, height: 2)
            }
        }
    }
}

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

struct StarShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let outerRadius = min(rect.width, rect.height) / 2
        let innerRadius = outerRadius * 0.4
        
        for i in 0..<10 {
            let angle = Double(i) * .pi / 5
            let radius = i % 2 == 0 ? outerRadius : innerRadius
            let x = center.x + CGFloat(cos(angle - .pi / 2)) * radius
            let y = center.y + CGFloat(sin(angle - .pi / 2)) * radius
            
            if i == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }
        path.closeSubpath()
        return path
    }
}

struct SnowfallView: View {
    let animationPhase: Int
    
    private struct Flake {
        let x: CGFloat      // 0..1 frazione larghezza
        let y: CGFloat      // 0..1 frazione altezza cielo
        let size: CGFloat
        let opacity: Double
        let isCrystal: Bool
    }
    
    private let flakes: [Flake] = [
        Flake(x: 0.10, y: 0.12, size: 5.0, opacity: 0.88, isCrystal: true),
        Flake(x: 0.22, y: 0.42, size: 3.0, opacity: 0.65, isCrystal: false),
        Flake(x: 0.15, y: 0.72, size: 3.8, opacity: 0.75, isCrystal: false),
        Flake(x: 0.34, y: 0.18, size: 2.8, opacity: 0.55, isCrystal: false),
        Flake(x: 0.46, y: 0.08, size: 4.2, opacity: 0.80, isCrystal: false),
        Flake(x: 0.60, y: 0.22, size: 3.2, opacity: 0.60, isCrystal: false),
        Flake(x: 0.74, y: 0.14, size: 5.2, opacity: 0.85, isCrystal: true),
        Flake(x: 0.88, y: 0.36, size: 3.6, opacity: 0.78, isCrystal: false),
        Flake(x: 0.82, y: 0.66, size: 4.4, opacity: 0.82, isCrystal: false),
        Flake(x: 0.28, y: 0.60, size: 2.6, opacity: 0.50, isCrystal: false),
        Flake(x: 0.68, y: 0.52, size: 2.8, opacity: 0.58, isCrystal: false),
        Flake(x: 0.92, y: 0.76, size: 3.0, opacity: 0.68, isCrystal: false),
        Flake(x: 0.06, y: 0.48, size: 3.4, opacity: 0.72, isCrystal: false),
        Flake(x: 0.52, y: 0.34, size: 2.5, opacity: 0.48, isCrystal: false)
    ]
    
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height * 0.82 // resta sopra la collina innevata
            let step = CGFloat(animationPhase % 8) / 8.0
            
            ZStack {
                ForEach(0..<flakes.count, id: \.self) { idx in
                    let flake = flakes[idx]
                    let rawY = (flake.y + step).truncatingRemainder(dividingBy: 1.0)
                    let sway = CGFloat(sin(Double(animationPhase + idx) * 0.9)) * 3.5
                    let posX = flake.x * w + sway
                    let posY = rawY * h + 4
                    
                    if flake.isCrystal {
                        ZStack {
                            Capsule()
                                .fill(Color.white.opacity(flake.opacity))
                                .frame(width: flake.size * 1.3, height: 1.2)
                            Capsule()
                                .fill(Color.white.opacity(flake.opacity))
                                .frame(width: flake.size * 1.3, height: 1.2)
                                .rotationEffect(.degrees(60))
                            Capsule()
                                .fill(Color.white.opacity(flake.opacity))
                                .frame(width: flake.size * 1.3, height: 1.2)
                                .rotationEffect(.degrees(120))
                        }
                        .position(x: posX, y: posY)
                    } else {
                        Circle()
                            .fill(Color.white.opacity(flake.opacity))
                            .frame(width: flake.size, height: flake.size)
                            .shadow(color: Color.white.opacity(0.35), radius: 1.5)
                            .position(x: posX, y: posY)
                    }
                }
            }
        }
    }
}

struct FoxWidgetBackground: View {
    let rating: Int
    var animationPhase: Int = 0
    
    var body: some View {
        ZStack {
            RadialGradient(
                colors: backgroundColors(for: rating),
                center: .center,
                startRadius: 20,
                endRadius: 150
            )
            
            if isHalloweenTheme {
                // Luna piena stregata in alto a destra
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color(red: 1.0, green: 0.88, blue: 0.45).opacity(rating >= 7 ? 0.35 : 0.18),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 6,
                                endRadius: 34
                            )
                        )
                        .frame(width: 68, height: 68)
                    
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 1.0, green: 0.96, blue: 0.80),
                                    Color(red: 0.98, green: 0.82, blue: 0.45)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 26, height: 26)
                }
                .offset(x: 48, y: -48)
                
                // Collina notturna sul fondo
                Ellipse()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.10, green: 0.05, blue: 0.16),
                                Color(red: 0.05, green: 0.02, blue: 0.09)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 260, height: 70)
                    .offset(y: 68)
            } else if isChristmasTheme {
                // Nevicata soffice su tutto il cielo invernale
                SnowfallView(animationPhase: animationPhase)
                
                // Collina soffice innevata sul fondo
                Ellipse()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.95, green: 0.98, blue: 1.0),
                                Color(red: 0.80, green: 0.88, blue: 0.96)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 260, height: 72)
                    .offset(y: 68)
            } else {
                LinearGradient(
                    colors: [Color.white.opacity(0.1), Color.clear, Color.white.opacity(0.05)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
        }
    }
    
    private func backgroundColors(for rating: Int) -> [Color] {
        if isChristmasTheme {
            switch rating {
            case 1...2: return [
                Color(red: 0.14, green: 0.20, blue: 0.30),
                Color(red: 0.09, green: 0.14, blue: 0.22),
                Color(red: 0.05, green: 0.09, blue: 0.15)
            ]
            case 3...4: return [
                Color(red: 0.15, green: 0.24, blue: 0.36),
                Color(red: 0.10, green: 0.17, blue: 0.27),
                Color(red: 0.06, green: 0.11, blue: 0.19)
            ]
            case 5...6: return [
                Color(red: 0.16, green: 0.28, blue: 0.42),
                Color(red: 0.11, green: 0.20, blue: 0.32),
                Color(red: 0.07, green: 0.13, blue: 0.22)
            ]
            case 7...8: return [
                Color(red: 0.17, green: 0.33, blue: 0.46),
                Color(red: 0.11, green: 0.23, blue: 0.35),
                Color(red: 0.07, green: 0.15, blue: 0.24)
            ]
            case 9...10: return [
                Color(red: 0.18, green: 0.38, blue: 0.48),
                Color(red: 0.12, green: 0.26, blue: 0.37),
                Color(red: 0.07, green: 0.16, blue: 0.26)
            ]
            default: return [
                Color(red: 0.16, green: 0.28, blue: 0.42),
                Color(red: 0.11, green: 0.20, blue: 0.32),
                Color(red: 0.07, green: 0.13, blue: 0.22)
            ]
            }
        }
        
        if isHalloweenTheme {
            switch rating {
            case 1...2: return [
                Color(red: 0.18, green: 0.14, blue: 0.26),
                Color(red: 0.12, green: 0.09, blue: 0.18),
                Color(red: 0.07, green: 0.05, blue: 0.11)
            ]
            case 3...4: return [
                Color(red: 0.24, green: 0.15, blue: 0.34),
                Color(red: 0.15, green: 0.09, blue: 0.23),
                Color(red: 0.09, green: 0.05, blue: 0.14)
            ]
            case 5...6: return [
                Color(red: 0.30, green: 0.16, blue: 0.42),
                Color(red: 0.19, green: 0.10, blue: 0.28),
                Color(red: 0.11, green: 0.06, blue: 0.17)
            ]
            case 7...8: return [
                Color(red: 0.38, green: 0.18, blue: 0.46),
                Color(red: 0.24, green: 0.11, blue: 0.32),
                Color(red: 0.13, green: 0.06, blue: 0.19)
            ]
            case 9...10: return [
                Color(red: 0.46, green: 0.21, blue: 0.50),
                Color(red: 0.29, green: 0.12, blue: 0.35),
                Color(red: 0.15, green: 0.06, blue: 0.21)
            ]
            default: return [
                Color(red: 0.30, green: 0.16, blue: 0.42),
                Color(red: 0.19, green: 0.10, blue: 0.28),
                Color(red: 0.11, green: 0.06, blue: 0.17)
            ]
            }
        }
        
        switch rating {
        case 1...2: return [
            Color(red: 0.9, green: 0.85, blue: 0.8),
            Color(red: 0.85, green: 0.8, blue: 0.75),
            Color(red: 0.8, green: 0.75, blue: 0.7)
        ]
        case 3...4: return [
            Color(red: 0.92, green: 0.88, blue: 0.82),
            Color(red: 0.88, green: 0.84, blue: 0.78),
            Color(red: 0.84, green: 0.8, blue: 0.74)
        ]
        case 5...6: return [
            Color(red: 0.95, green: 0.92, blue: 0.85),
            Color(red: 0.9, green: 0.87, blue: 0.8),
            Color(red: 0.85, green: 0.82, blue: 0.75)
        ]
        case 7...8: return [
            Color(red: 0.92, green: 0.95, blue: 0.88),
            Color(red: 0.88, green: 0.9, blue: 0.84),
            Color(red: 0.84, green: 0.85, blue: 0.8)
        ]
        case 9...10: return [
            Color(red: 0.88, green: 0.95, blue: 0.92),
            Color(red: 0.84, green: 0.9, blue: 0.88),
            Color(red: 0.8, green: 0.85, blue: 0.84)
        ]
        default: return [
            Color(red: 0.9, green: 0.9, blue: 0.9),
            Color(red: 0.85, green: 0.85, blue: 0.85),
            Color(red: 0.8, green: 0.8, blue: 0.8)
        ]
        }
    }
}

struct FoxWidgetEntryView: View {
    var entry: Provider.Entry
    
    var body: some View {
        ZStack {
            if #available(iOS 17.0, *) {
                EmptyView()
            } else {
                FoxWidgetBackground(rating: entry.rating, animationPhase: entry.animationPhase)
            }
            AnimeFoxView(rating: entry.rating, animationPhase: entry.animationPhase)
        }
        .widgetURL(URL(string: "dailyfox://open"))
    }
}

struct FoxWidget: Widget {
    let kind: String = "FoxWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            if #available(iOS 17.0, *) {
                FoxWidgetEntryView(entry: entry)
                    .containerBackground(for: .widget) {
                        FoxWidgetBackground(rating: entry.rating, animationPhase: entry.animationPhase)
                    }
            } else {
                FoxWidgetEntryView(entry: entry)
                    .background(FoxWidgetBackground(rating: entry.rating, animationPhase: entry.animationPhase))
            }
        }
        .configurationDisplayName("DailyFox🦊")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
