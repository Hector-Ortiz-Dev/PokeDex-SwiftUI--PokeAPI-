//
//  Functions.swift
//  Pokedex_M
//
//  Created by HéctorOrtiz on 30/04/26.
//

import SwiftUI

func translateType(_ type: String) -> String {
    switch type.lowercased() {
    case "normal": return "Normal"
    case "fire": return "Fuego"
    case "water": return "Agua"
    case "grass": return "Planta"
    case "electric": return "Eléctrico"
    case "ice": return "Hielo"
    case "fighting": return "Pelea"
    case "poison": return "Veneno"
    case "ground": return "Tierra"
    case "flying": return "Volador"
    case "psychic": return "Psíquico"
    case "bug": return "Insecto"
    case "rock": return "Roca"
    case "ghost": return "Fantasma"
    case "dragon": return "Dragón"
    case "dark": return "Siniestro"
    case "steel": return "Acero"
    case "fairy": return "Hada"
    default: return type.capitalized
    }
}

func colorForType(_ type: String) -> Color {
    switch type.lowercased() {
    case "fire": return .red
    case "water": return .blue
    case "grass": return .green
    case "electric": return .yellow
    case "psychic": return .pink
    case "ice": return Color(red: 0.6, green: 0.9, blue: 0.9)
    case "dragon": return Color(red: 0.4, green: 0.2, blue: 1.0)
    case "dark": return Color(red: 0.4, green: 0.3, blue: 0.2)
    case "fairy": return Color(red: 0.9, green: 0.6, blue: 0.7)
    case "normal": return .gray
    case "fighting": return Color(red: 0.7, green: 0.2, blue: 0.2)
    case "flying": return Color(red: 0.6, green: 0.7, blue: 1.0)
    case "poison": return .purple
    case "ground": return .brown
    case "rock": return Color(red: 0.7, green: 0.6, blue: 0.4)
    case "bug": return Color(red: 0.6, green: 0.7, blue: 0.1)
    case "ghost": return Color(red: 0.4, green: 0.3, blue: 0.6)
    case "steel": return Color(red: 0.7, green: 0.7, blue: 0.8)
    default: return .gray
    }
}
