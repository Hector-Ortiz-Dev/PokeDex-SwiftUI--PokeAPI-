//
//  ContentView.swift
//  Pokedex_M
//
//  Created by HéctorOrtiz on 07/07/25.
//

import SwiftUI
import PokemonAPI

let pokemonAPI = PokemonAPI()

struct ContentView: View {
    @State private var pokemon: PKMPokemon?
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var searchText: String = ""
    @State private var pokemonDescription: String? // Add this line
    
    var body: some View {
        VStack {
            Text("PokéDex")
                .font(.largeTitle)
                .bold()
            
            // Barra de búsqueda
            TextField("Buscar Pokémon", text: $searchText)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal)
                .onSubmit { // Acción cuando el usuario presiona Enter
                    guard !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
                    Task {
                        await fetchAndDisplayPokemon(named: searchText)
                    }
                }
            
            if isLoading {
                ProgressView("Cargando \(searchText.isEmpty ? "Lilligant" : searchText.capitalized)…")
            } else if let pokemonData = pokemon {
                Text("\(pokemonData.name?.capitalized ?? "N/A")")
                    .font(.title2)
                Text("Altura: \(String(format: "%.1f m", Double(pokemonData.height ?? 0) / 10.0))")
                // CAMBIO: Experiencia base por Peso
                Text("Peso: \(String(format: "%.1f kg", Double(pokemonData.weight ?? 0) / 10.0))")
                AsyncImage(url: URL(string: pokemonData.sprites?.other?.officialArtwork?.frontDefault ?? "")) { phase in
                    if let image = phase.image {
                        image
                            .resizable()
                            .scaledToFit()
                            .frame(height: 230)
                            .clipped()
                    } else if phase.error != nil {
                        Image(systemName: "photo")
                            .resizable()
                            .scaledToFit()
                            .frame(height: 230)
                            .foregroundColor(.gray)
                    } else {
                        ProgressView()
                            .frame(height: 230)
                    }
                }
                // Display the description if available
                if let description = pokemonDescription {
                    Text(description)
                        .font(.body)
                        .padding(.horizontal)
                        .multilineTextAlignment(.center)
                        .padding(.top, 5)
                }
            } else if let errorMessage = errorMessage {
                Text("Error: \(errorMessage)")
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
            }
            
            Spacer() // Empuja el contenido hacia arriba
            
        }
        .task {
            await fetchAndDisplayPokemon(named: "lilligant")
            searchText = "lilligant"
        }
        .padding()
    }
    
    private func fetchAndDisplayPokemon(named pokemonName: String) async {
        isLoading = true
        errorMessage = nil
        pokemon = nil
        pokemonDescription = nil // Limpiar la descripción anterior
        
        do {
            let fetchedPokemon = try await pokemonAPI.pokemonService.fetchPokemon(pokemonName.lowercased())
            self.pokemon = fetchedPokemon
            
            // Intentar obtener la descripción de la especie
            if let speciesName = fetchedPokemon.species?.name {
                // Change this line:
                let species = try await pokemonAPI.pokemonService.fetchPokemonSpecies(speciesName) // Corrected line
                
                // Buscar descripción en español, si no, en inglés
                let descriptionEntry = species.flavorTextEntries?.first { $0.language?.name == "es" } ??
                                       species.flavorTextEntries?.first { $0.language?.name == "en" }
                
                if let flavorText = descriptionEntry?.flavorText {
                    // Limpiar caracteres de nueva línea y salto de página que a menudo aparecen en las descripciones de la API
                    self.pokemonDescription = flavorText
                        .replacingOccurrences(of: "\n", with: " ")
                        .replacingOccurrences(of: "\u{000C}", with: " ")
                } else {
                    self.pokemonDescription = "No hay descripción disponible."
                }
            }
            
        } catch {
            self.errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}

#Preview {
    ContentView()
}

