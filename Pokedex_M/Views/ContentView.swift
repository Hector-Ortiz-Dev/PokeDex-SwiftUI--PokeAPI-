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
    @State private var pokemonDescription: String?
    
    var body: some View {
        VStack(spacing: 0) {
            // Barra superior con el nombre de la aplicación
            appHeader
            
            ZStack(alignment: .bottom) {
                // Contenido principal desplazable
                ScrollView {
                    VStack(spacing: 20) {
                        // Barra de búsqueda
                        searchBar
                        
                        if isLoading {
                            loadingView
                        } else if let pokemonData = pokemon {
                            pokemonDetailView(pokemonData: pokemonData)
                        } else if let errorMessage = errorMessage {
                            errorView(message: errorMessage)
                        }
                        
                        // Espacio extra para que el contenido no quede oculto tras la barra inferior
                        Spacer(minLength: 120)
                    }
                    .padding()
                }
                
                // Barra de navegación inferior personalizada
                customBottomNavBar
            }
        }
        .ignoresSafeArea(.keyboard) // Evitar que el teclado empuje la barra inferior hacia arriba
        .edgesIgnoringSafeArea(.bottom) // Permite que la barra llegue al borde inferior
        .task {
            await fetchAndDisplayPokemon(named: "gliscor")
            searchText = "gliscor"
        }
    }
    
    // MARK: - Subviews
    
    private var appHeader: some View {
        VStack(spacing: 0) {
            Text("PokéDex")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .padding(.top, 10)
                .padding(.bottom, 0)
            Text("by MiinishBat")
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .padding(.top, 0)
                .padding(.bottom, 12)
            Divider()
        }
        .background(Color(.systemBackground))
    }
    
    private var searchBar: some View {
        TextField("Buscar Pokémon", text: $searchText)
            .padding(12)
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
            .padding(.horizontal)
            .onSubmit {
                guard !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
                Task {
                    await fetchAndDisplayPokemon(named: searchText)
                }
            }
    }
    
    private var loadingView: some View {
        ProgressView("Cargando \(searchText.isEmpty ? "pokémon" : searchText.capitalized)…")
            .padding(.top, 50)
    }
    
    @ViewBuilder
    private func pokemonDetailView(pokemonData: PKMPokemon) -> some View {
        VStack(spacing: 15) {
            VStack(spacing: 5) {
                Text("\(pokemonData.name?.capitalized ?? "N/A")")
                    .font(.largeTitle)
                    .bold()
                
                // Tipos de Pokémon
                if let types = pokemonData.types {
                    HStack(spacing: 8) {
                        ForEach(types, id: \.slot) { typeEntry in
                            if let typeName = typeEntry.type?.name {
                                Text(translateType(typeName))
                                    .font(.footnote)
                                    .bold()
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(colorForType(typeName))
                                    .foregroundColor(.white)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
            }
            
            HStack(spacing: 40) {
                VStack {
                    Text("Altura")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text(String(format: "%.1f m", Double(pokemonData.height ?? 0) / 10.0))
                        .bold()
                }
                
                VStack {
                    Text("Peso")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text(String(format: "%.1f kg", Double(pokemonData.weight ?? 0) / 10.0))
                        .bold()
                }
            }
            
            AsyncImage(url: URL(string: pokemonData.sprites?.other?.officialArtwork?.frontDefault ?? "")) { phase in
                if let image = phase.image {
                    image
                        .resizable()
                        .scaledToFit()
                        .frame(height: 230)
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
            
            if let description = pokemonDescription {
                Text(description)
                    .font(.body)
                    .padding(.horizontal)
                    .multilineTextAlignment(.center)
                    .padding(.top, 5)
            }
        }
    }
    
    private func errorView(message: String) -> some View {
        Text("Error: \(message)")
            .foregroundColor(.red)
            .padding()
            .multilineTextAlignment(.center)
    }
    
    private var customBottomNavBar: some View {
        ZStack {
            // Fondo y botones laterales
            HStack(spacing: 35) {
                Button(action: { /* Inicio */ }) {
                    Image(systemName: "house.fill")
                        .font(.title2)
                        .foregroundColor(.primary)
                }
                Button(action: { /* Favoritos */ }) {
                    Image(systemName: "star.fill")
                        .font(.title2)
                        .foregroundColor(.primary)
                }
                
                Spacer()
                
                Button(action: { /* Perfil */ }) {
                    Image(systemName: "person.fill")
                        .font(.title2)
                        .foregroundColor(.primary)
                }
                Button(action: { /* Ajustes */ }) {
                    Image(systemName: "gearshape.fill")
                        .font(.title2)
                        .foregroundColor(.primary)
                }
            }
            .padding(.horizontal, 20)
            .frame(height: 70)
            .background(
                RoundedRectangle(cornerRadius: 35)
                    .fill(Color(.systemBackground))
                    .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: -5)
            )
            .padding(.horizontal)
            .padding(.bottom, 30)
            
            // Botón central (Estilo Pokéball)
            Button(action: {
                // Acción para el botón central
            }) {
                ZStack {
                    let sizeCircle = 80
                    let sizeCentralCircle = 16
                    
                    // Circulo principal de la Pokéball
                    Circle()
                        .fill(Color.black)
                        .frame(width: CGFloat(sizeCircle), height: CGFloat(sizeCircle))
                        .shadow(color: .red.opacity(0.3), radius: 8, x: 0, y: 4)
                    
                    Circle()
                        .stroke(Color.white, lineWidth: 4)
                        .frame(width: CGFloat(sizeCircle), height: CGFloat(sizeCircle))
                    
                    // Línea central de la Pokéball
                    Rectangle()
                        .fill(Color.white)
                        .frame(width: 75, height: 5)
                    
                    // Botón central de la Pokéball
                    Circle()
                        .stroke(Color.white, lineWidth: 12)
                        .fill(Color.white)
                        .frame(width: CGFloat(sizeCentralCircle), height: CGFloat(sizeCentralCircle))
                        .overlay(Circle().stroke(Color.gray, lineWidth: 1))
                }
            }
            .offset(y: -30) // Eleva el botón sobre la barra
        }
    }
    
    // MARK: - Logica
    
    private func fetchAndDisplayPokemon(named pokemonName: String) async {
        isLoading = true
        errorMessage = nil
        pokemon = nil
        pokemonDescription = nil
        
        do {
            let fetchedPokemon = try await pokemonAPI.pokemonService.fetchPokemon(pokemonName.lowercased())
            self.pokemon = fetchedPokemon
            
            if let speciesName = fetchedPokemon.species?.name {
                let species = try await pokemonAPI.pokemonService.fetchPokemonSpecies(speciesName)
                
                let descriptionEntry = species.flavorTextEntries?.first { $0.language?.name == "es" } ??
                                       species.flavorTextEntries?.first { $0.language?.name == "en" }
                
                if let flavorText = descriptionEntry?.flavorText {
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
