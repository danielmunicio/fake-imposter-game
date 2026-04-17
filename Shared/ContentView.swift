//
//  ContentView.swift
//  Shared
//
//  Created by Daniel Municio on 4/17/26.
//

import SwiftUI

// MARK: - Color Theme

extension Color {
    static let theme = ColorTheme()
}

struct ColorTheme {
    let background = Color(red: 0.07, green: 0.07, blue: 0.12)
    let cardBackground = Color(red: 0.12, green: 0.12, blue: 0.18)
    let accent = Color(red: 0.4, green: 0.3, blue: 1.0)        // Purple
    let accentSecondary = Color(red: 0.95, green: 0.3, blue: 0.5) // Pink
    let success = Color(red: 0.2, green: 0.9, blue: 0.6)       // Mint green
    let danger = Color(red: 1.0, green: 0.35, blue: 0.4)       // Coral red
    let warning = Color(red: 1.0, green: 0.7, blue: 0.2)       // Orange
    let textPrimary = Color.white
    let textSecondary = Color(white: 0.6)
}

// MARK: - Data Models

struct Player: Identifiable {
    let id = UUID()
    var name: String
    var isImposter: Bool = false
    var hasSeenRole: Bool = false
    var forcedImposter: Bool = false  // Admin override

    var isAdmin: Bool {
        name.lowercased() == "daniel"
    }
}

enum GamePhase {
    case setup
    case playing
    case reveal
}

// MARK: - Game State

class GameState: ObservableObject {
    @Published var players: [Player] = []
    @Published var phase: GamePhase = .setup
    @Published var secretWord: String = ""
    @Published var currentPlayerIndex: Int? = nil
    @Published var showingRole: Bool = false
    @Published var selectedCategory: String = "Random"
    @Published var nextRoundImposterIndex: Int? = nil  // Pre-set imposter for next round

    let wordCategories: [String: [String]] = [
        "Places": [
            "Beach", "Hospital", "Airport", "Library", "Restaurant", "School", "Museum", "Zoo", "Gym", "Cinema",
            "Supermarket", "Bank", "Church", "Casino", "Nightclub", "Amusement Park", "Aquarium", "Bowling Alley",
            "Cemetery", "Courthouse", "Fire Station", "Gas Station", "Hotel", "Laundromat", "Mall", "Prison",
            "Stadium", "Subway Station", "Tattoo Parlor", "University", "Wedding Venue", "Yoga Studio", "Bakery",
            "Barbershop", "Car Wash", "Dentist Office", "Farm", "Haunted House", "Ice Rink", "Jungle"
        ],
        "Foods": [
            "Pizza", "Sushi", "Burger", "Tacos", "Pasta", "Salad", "Ice Cream", "Steak", "Soup", "Sandwich",
            "Ramen", "Burrito", "Fried Chicken", "Hot Dog", "Pancakes", "Waffles", "Omelette", "Cheesecake",
            "Donuts", "Nachos", "Pho", "Curry", "Lasagna", "Fish and Chips", "Dim Sum", "Pad Thai", "Falafel",
            "Croissant", "Lobster", "Crab", "Oysters", "Caviar", "Fondue", "Pretzel", "Popcorn", "Cotton Candy",
            "Churros", "Tiramisu", "Brownies", "Macarons"
        ],
        "Animals": [
            "Dog", "Cat", "Elephant", "Penguin", "Lion", "Dolphin", "Eagle", "Snake", "Bear", "Rabbit",
            "Giraffe", "Kangaroo", "Koala", "Panda", "Tiger", "Wolf", "Fox", "Owl", "Parrot", "Flamingo",
            "Shark", "Whale", "Octopus", "Jellyfish", "Turtle", "Crocodile", "Gorilla", "Chimpanzee", "Zebra",
            "Hippo", "Rhino", "Sloth", "Peacock", "Bee", "Butterfly", "Spider", "Scorpion", "Bat", "Hedgehog", "Otter"
        ],
        "Jobs": [
            "Doctor", "Teacher", "Chef", "Pilot", "Artist", "Lawyer", "Engineer", "Firefighter", "Police", "Nurse",
            "Dentist", "Accountant", "Architect", "Astronaut", "Bartender", "Carpenter", "DJ", "Electrician",
            "Farmer", "Flight Attendant", "Journalist", "Librarian", "Mechanic", "Musician", "Photographer",
            "Plumber", "Professor", "Scientist", "Security Guard", "Social Worker", "Software Developer",
            "Surgeon", "Taxi Driver", "Therapist", "Veterinarian", "Waiter", "Zookeeper", "Actor", "Model", "Athlete"
        ],
        "Sports": [
            "Basketball", "Soccer", "Tennis", "Golf", "Swimming", "Baseball", "Hockey", "Volleyball", "Boxing", "Skateboarding",
            "Football", "Rugby", "Cricket", "Badminton", "Table Tennis", "Bowling", "Archery", "Fencing", "Wrestling", "Judo",
            "Karate", "Taekwondo", "Gymnastics", "Figure Skating", "Skiing", "Snowboarding", "Surfing", "Rock Climbing",
            "Cycling", "Marathon", "Triathlon", "Polo", "Lacrosse", "Handball", "Water Polo", "Diving", "Rowing", "Sailing",
            "MMA", "Crossfit"
        ],
        "Movies": [
            "Titanic", "Avatar", "Inception", "Frozen", "Jaws", "Rocky", "Shrek", "Gladiator", "Jumanji", "Barbie",
            "The Godfather", "Star Wars", "Harry Potter", "Lord of the Rings", "The Matrix", "Jurassic Park", "Toy Story",
            "Finding Nemo", "The Lion King", "Avengers", "Spider-Man", "Batman", "Superman", "Iron Man", "Black Panther",
            "Joker", "Deadpool", "Interstellar", "The Dark Knight", "Forrest Gump", "Pulp Fiction", "Fight Club",
            "The Shining", "E.T.", "Back to the Future", "Ghostbusters", "Top Gun", "Mission Impossible", "James Bond", "Fast and Furious"
        ],
        "Pop Culture": [
            "Taylor Swift", "Drake", "Minecraft", "TikTok", "Beyoncé", "Netflix", "iPhone", "Fortnite", "Instagram", "Stranger Things",
            "BTS", "Billie Eilish", "Bad Bunny", "Rihanna", "Kanye West", "Kim Kardashian", "Elon Musk", "MrBeast", "PewDiePie",
            "Squid Game", "Wednesday", "The Office", "Friends", "Game of Thrones", "Breaking Bad", "The Mandalorian",
            "Pokemon", "Mario", "Zelda", "Roblox", "Among Us", "Call of Duty", "GTA", "YouTube", "Spotify", "Tesla",
            "ChatGPT", "Apple Watch", "AirPods", "Disney Plus"
        ]
    ]

    var categoryNames: [String] {
        ["Random"] + wordCategories.keys.sorted()
    }

    var categoryIcons: [String: String] {
        [
            "Random": "shuffle",
            "Places": "mappin.circle.fill",
            "Foods": "fork.knife",
            "Animals": "pawprint.fill",
            "Jobs": "briefcase.fill",
            "Sports": "sportscourt.fill",
            "Movies": "film.fill",
            "Pop Culture": "star.fill"
        ]
    }

    func addPlayer(name: String) {
        guard !name.isEmpty else { return }
        players.append(Player(name: name))
    }

    func removePlayer(at index: Int) {
        players.remove(at: index)
    }

    func startGame() {
        guard players.count >= 3 else { return }

        let words: [String]
        if selectedCategory == "Random" {
            words = wordCategories.values.flatMap { $0 }
        } else {
            words = wordCategories[selectedCategory] ?? []
        }

        secretWord = words.randomElement() ?? "Beach"
        for i in players.indices {
            players[i].isImposter = false
            players[i].hasSeenRole = false
            players[i].forcedImposter = false
        }

        // Check if imposter was pre-set for this round
        if let presetIndex = nextRoundImposterIndex, presetIndex < players.count {
            players[presetIndex].isImposter = true
            players[presetIndex].forcedImposter = true
            nextRoundImposterIndex = nil  // Clear after using
        }
        // Check if any player has been forced as imposter by admin during reveal
        else if let forcedIndex = players.firstIndex(where: { $0.forcedImposter }) {
            players[forcedIndex].isImposter = true
        } else {
            let imposterIndex = Int.random(in: 0..<players.count)
            players[imposterIndex].isImposter = true
        }
        phase = .playing
    }

    func forceImposter(at index: Int) -> String? {
        // Returns warning message if someone else was already imposter
        var warning: String? = nil

        // Check if someone else is currently the imposter
        if let currentImposterIndex = players.firstIndex(where: { $0.isImposter }),
           currentImposterIndex != index {
            warning = "\(players[currentImposterIndex].name) was the imposter. Switching to \(players[index].name)."
            players[currentImposterIndex].isImposter = false
        }

        players[index].isImposter = true
        players[index].forcedImposter = true
        return warning
    }

    func resetGame() {
        phase = .setup
        secretWord = ""
        currentPlayerIndex = nil
        showingRole = false
        for i in players.indices {
            players[i].isImposter = false
            players[i].hasSeenRole = false
        }
    }

    var allPlayersHaveSeen: Bool {
        players.allSatisfy { $0.hasSeenRole }
    }
}

// MARK: - Main View

struct ContentView: View {
    @StateObject private var game = GameState()

    var body: some View {
        ZStack {
            Color.theme.background
                .ignoresSafeArea()

            Group {
                switch game.phase {
                case .setup:
                    SetupView(game: game)
                case .playing:
                    PlayingView(game: game)
                case .reveal:
                    RevealView(game: game)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - Setup View

struct SetupView: View {
    @ObservedObject var game: GameState
    @State private var newPlayerName: String = ""
    @FocusState private var isInputFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            // Header
            VStack(spacing: 8) {
                HStack(spacing: 12) {
                    Image(systemName: "eye.slash.fill")
                        .font(.system(size: 36))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color.theme.accent, Color.theme.accentSecondary],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )

                    Text("IMPOSTER")
                        .font(.system(size: 32, weight: .black, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color.theme.textPrimary, Color.theme.textSecondary],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                }

                Text("Add players to start the game")
                    .font(.subheadline)
                    .foregroundColor(Color.theme.textSecondary)
            }
            .padding(.top, 60)
            .padding(.bottom, 30)

            // Add player input
            HStack(spacing: 12) {
                HStack {
                    Image(systemName: "person.fill")
                        .foregroundColor(Color.theme.textSecondary)

                    TextField("Enter name", text: $newPlayerName)
                        .foregroundColor(Color.theme.textPrimary)
                        .focused($isInputFocused)
                        .onSubmit { addPlayer() }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(Color.theme.cardBackground)
                .cornerRadius(14)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.theme.accent.opacity(0.3), lineWidth: 1)
                )

                Button(action: addPlayer) {
                    Image(systemName: "plus")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 50, height: 50)
                        .background(
                            LinearGradient(
                                colors: [Color.theme.accent, Color.theme.accentSecondary],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .cornerRadius(14)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)

            // Category selector
            VStack(alignment: .leading, spacing: 10) {
                Text("CATEGORY")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundColor(Color.theme.textSecondary)
                    .tracking(2)
                    .padding(.horizontal, 4)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(game.categoryNames, id: \.self) { category in
                            CategoryChip(
                                name: category,
                                icon: game.categoryIcons[category] ?? "questionmark",
                                isSelected: game.selectedCategory == category,
                                onTap: { game.selectedCategory = category }
                            )
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)

            // Player list
            if game.players.isEmpty {
                Spacer()
                VStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(Color.theme.cardBackground)
                            .frame(width: 100, height: 100)

                        Image(systemName: "person.3.fill")
                            .font(.system(size: 36))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color.theme.accent, Color.theme.accentSecondary],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    }

                    Text("Add at least 3 players")
                        .font(.headline)
                        .foregroundColor(Color.theme.textSecondary)
                }
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(Array(game.players.enumerated()), id: \.element.id) { index, player in
                            PlayerSetupCard(
                                player: player,
                                index: index + 1,
                                onDelete: { game.removePlayer(at: index) }
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
            }

            // Start button
            VStack(spacing: 12) {
                if game.players.count < 3 && !game.players.isEmpty {
                    Text("Need \(3 - game.players.count) more player\(3 - game.players.count == 1 ? "" : "s")")
                        .font(.caption)
                        .foregroundColor(Color.theme.warning)
                }

                Button(action: { game.startGame() }) {
                    HStack(spacing: 10) {
                        Image(systemName: "play.fill")
                        Text("START GAME")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        Group {
                            if game.players.count >= 3 {
                                LinearGradient(
                                    colors: [Color.theme.success, Color.theme.success.opacity(0.7)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            } else {
                                Color.theme.cardBackground
                            }
                        }
                    )
                    .cornerRadius(16)
                    .shadow(color: game.players.count >= 3 ? Color.theme.success.opacity(0.4) : .clear, radius: 12, y: 4)
                }
                .disabled(game.players.count < 3)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
    }

    func addPlayer() {
        let trimmed = newPlayerName.trimmingCharacters(in: .whitespaces)
        if !trimmed.isEmpty {
            game.addPlayer(name: trimmed)
            newPlayerName = ""
        }
    }
}

struct CategoryChip: View {
    let name: String
    let icon: String
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))

                Text(name)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
            }
            .foregroundColor(isSelected ? .white : Color.theme.textSecondary)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                Group {
                    if isSelected {
                        LinearGradient(
                            colors: [Color.theme.accent, Color.theme.accentSecondary],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    } else {
                        Color.theme.cardBackground
                    }
                }
            )
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(isSelected ? Color.clear : Color.theme.accent.opacity(0.3), lineWidth: 1)
            )
        }
    }
}

struct PlayerSetupCard: View {
    let player: Player
    let index: Int
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.theme.accent, Color.theme.accentSecondary],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 44, height: 44)

                Text("\(index)")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }

            Text(player.name)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Color.theme.textPrimary)

            Spacer()

            Button(action: onDelete) {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color.theme.textSecondary)
                    .frame(width: 32, height: 32)
                    .background(Color.theme.background)
                    .cornerRadius(10)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.theme.cardBackground)
        .cornerRadius(16)
    }
}

// MARK: - Playing View

struct PlayingView: View {
    @ObservedObject var game: GameState

    var body: some View {
        VStack(spacing: 0) {
            // Header
            VStack(spacing: 8) {
                Text("CHECK YOUR ROLE")
                    .font(.system(size: 24, weight: .black, design: .rounded))
                    .foregroundColor(Color.theme.textPrimary)

                Text("Tap your name, then pass the phone")
                    .font(.subheadline)
                    .foregroundColor(Color.theme.textSecondary)
            }
            .padding(.top, 60)
            .padding(.bottom, 30)

            // Progress indicator
            HStack(spacing: 6) {
                ForEach(game.players) { player in
                    Circle()
                        .fill(player.hasSeenRole ? Color.theme.success : Color.theme.cardBackground)
                        .frame(width: 10, height: 10)
                }
            }
            .padding(.bottom, 24)

            // Player list
            ScrollView {
                LazyVStack(spacing: 10) {
                    ForEach(Array(game.players.enumerated()), id: \.element.id) { index, player in
                        PlayerRowView(game: game, playerIndex: index)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }

            // Continue button
            if game.allPlayersHaveSeen {
                Button(action: { game.phase = .reveal }) {
                    HStack(spacing: 10) {
                        Image(systemName: "bubble.left.and.bubble.right.fill")
                        Text("START DISCUSSION")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        LinearGradient(
                            colors: [Color.theme.warning, Color.theme.accentSecondary],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(16)
                    .shadow(color: Color.theme.warning.opacity(0.4), radius: 12, y: 4)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
        }
    }
}

struct PlayerRowView: View {
    @ObservedObject var game: GameState
    let playerIndex: Int
    @State private var showingRole = false

    var player: Player {
        game.players[playerIndex]
    }

    var body: some View {
        Button(action: {
            if !player.hasSeenRole {
                showingRole = true
            }
        }) {
            HStack(spacing: 14) {
                ZStack {
                    if player.hasSeenRole {
                        Circle()
                            .fill(Color.theme.success)
                            .frame(width: 48, height: 48)
                    } else {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color.theme.accent, Color.theme.accentSecondary],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 48, height: 48)
                    }

                    Image(systemName: player.hasSeenRole ? "checkmark" : "eye.fill")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(player.name)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(Color.theme.textPrimary)

                    Text(player.hasSeenRole ? "Ready" : "Tap to reveal")
                        .font(.caption)
                        .foregroundColor(player.hasSeenRole ? Color.theme.success : Color.theme.textSecondary)
                }

                Spacer()

                if !player.hasSeenRole {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color.theme.textSecondary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Color.theme.cardBackground)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        player.hasSeenRole ? Color.theme.success.opacity(0.3) : Color.clear,
                        lineWidth: 1
                    )
            )
        }
        .disabled(player.hasSeenRole)
        #if os(iOS)
        .fullScreenCover(isPresented: $showingRole) {
            RoleRevealSheet(game: game, playerIndex: playerIndex, isPresented: $showingRole)
        }
        #else
        .sheet(isPresented: $showingRole) {
            RoleRevealSheet(game: game, playerIndex: playerIndex, isPresented: $showingRole)
        }
        #endif
    }
}

// MARK: - Role Reveal Sheet

struct RoleRevealSheet: View {
    @ObservedObject var game: GameState
    let playerIndex: Int
    @Binding var isPresented: Bool
    @State private var revealed = false
    @State private var animateIn = false
    @State private var showAdminControls = false
    @State private var adminWarning: String? = nil
    @State private var showWarningAlert = false

    var player: Player {
        game.players[playerIndex]
    }

    var body: some View {
        ZStack {
            Color.theme.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                if revealed {
                    // Role revealed
                    VStack(spacing: 24) {
                        Text(player.name)
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(Color.theme.textSecondary)

                        if player.isImposter {
                            // Imposter reveal
                            VStack(spacing: 20) {
                                ZStack {
                                    Circle()
                                        .fill(Color.theme.danger.opacity(0.15))
                                        .frame(width: 140, height: 140)

                                    Circle()
                                        .fill(Color.theme.danger.opacity(0.3))
                                        .frame(width: 100, height: 100)

                                    Image(systemName: "eye.slash.fill")
                                        .font(.system(size: 44))
                                        .foregroundColor(Color.theme.danger)
                                }
                                .scaleEffect(animateIn ? 1 : 0.5)
                                .opacity(animateIn ? 1 : 0)

                                Text("IMPOSTER")
                                    .font(.system(size: 42, weight: .black, design: .rounded))
                                    .foregroundColor(Color.theme.danger)
                                    .opacity(animateIn ? 1 : 0)

                                Text("Blend in and guess the word!")
                                    .font(.subheadline)
                                    .foregroundColor(Color.theme.textSecondary)
                                    .opacity(animateIn ? 1 : 0)
                            }
                        } else {
                            // Regular player reveal
                            VStack(spacing: 20) {
                                ZStack {
                                    Circle()
                                        .fill(Color.theme.success.opacity(0.15))
                                        .frame(width: 140, height: 140)

                                    Circle()
                                        .fill(Color.theme.success.opacity(0.3))
                                        .frame(width: 100, height: 100)

                                    Image(systemName: "checkmark.seal.fill")
                                        .font(.system(size: 44))
                                        .foregroundColor(Color.theme.success)
                                }
                                .scaleEffect(animateIn ? 1 : 0.5)
                                .opacity(animateIn ? 1 : 0)

                                Text("THE WORD IS")
                                    .font(.system(size: 14, weight: .bold, design: .rounded))
                                    .foregroundColor(Color.theme.textSecondary)
                                    .tracking(2)
                                    .opacity(animateIn ? 1 : 0)

                                Text(game.secretWord)
                                    .font(.system(size: 38, weight: .black, design: .rounded))
                                    .foregroundColor(Color.theme.success)
                                    .opacity(animateIn ? 1 : 0)

                                Text("Don't say it out loud!")
                                    .font(.subheadline)
                                    .foregroundColor(Color.theme.textSecondary)
                                    .opacity(animateIn ? 1 : 0)
                            }
                        }
                    }
                    .onAppear {
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                            animateIn = true
                        }
                    }

                    Spacer()

                    // Admin controls for Daniel
                    if player.isAdmin && showAdminControls {
                        VStack(spacing: 12) {
                            Text("ADMIN CONTROLS")
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundColor(Color.theme.warning)
                                .tracking(2)

                            Text("Force someone to be imposter:")
                                .font(.caption)
                                .foregroundColor(Color.theme.textSecondary)

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 10) {
                                    ForEach(Array(game.players.enumerated()), id: \.element.id) { index, p in
                                        if index != playerIndex {
                                            Button(action: {
                                                if let warning = game.forceImposter(at: index) {
                                                    adminWarning = warning
                                                    showWarningAlert = true
                                                }
                                            }) {
                                                Text(p.name)
                                                    .font(.system(size: 14, weight: .semibold))
                                                    .foregroundColor(p.isImposter ? Color.theme.danger : .white)
                                                    .padding(.horizontal, 16)
                                                    .padding(.vertical, 10)
                                                    .background(p.isImposter ? Color.theme.danger.opacity(0.3) : Color.theme.cardBackground)
                                                    .cornerRadius(20)
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: 20)
                                                            .stroke(p.isImposter ? Color.theme.danger : Color.theme.accent.opacity(0.3), lineWidth: 1)
                                                    )
                                            }
                                        }
                                    }
                                }
                                .padding(.horizontal, 20)
                            }
                        }
                        .padding(.vertical, 20)
                        .background(Color.theme.cardBackground)
                        .cornerRadius(16)
                        .padding(.horizontal, 40)
                        .padding(.bottom, 20)
                    }

                    if player.isAdmin && !showAdminControls {
                        Button(action: {
                            withAnimation {
                                showAdminControls = true
                            }
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: "gear")
                                Text("ADMIN")
                                    .font(.system(size: 12, weight: .bold, design: .rounded))
                            }
                            .foregroundColor(Color.theme.warning)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(Color.theme.warning.opacity(0.15))
                            .cornerRadius(20)
                        }
                        .padding(.bottom, 10)
                    }

                    Button(action: {
                        game.players[playerIndex].hasSeenRole = true
                        isPresented = false
                    }) {
                        Text("GOT IT")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(
                                LinearGradient(
                                    colors: [Color.theme.accent, Color.theme.accentSecondary],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(16)
                    }
                    .padding(.horizontal, 40)
                    .padding(.bottom, 50)

                } else {
                    // Tap to reveal
                    VStack(spacing: 24) {
                        Text(player.name)
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(Color.theme.textPrimary)

                        if player.isAdmin {
                            Text("ADMIN MODE")
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundColor(Color.theme.warning)
                                .tracking(2)
                        }

                        Text("Make sure no one else can see!")
                            .font(.subheadline)
                            .foregroundColor(Color.theme.textSecondary)
                    }

                    Spacer()

                    // Admin controls BEFORE reveal for Daniel
                    if player.isAdmin {
                        VStack(spacing: 16) {
                            // Force imposter THIS round
                            VStack(spacing: 12) {
                                Text("FORCE IMPOSTER (THIS ROUND)")
                                    .font(.system(size: 11, weight: .bold, design: .rounded))
                                    .foregroundColor(Color.theme.warning)
                                    .tracking(1)

                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 10) {
                                        ForEach(Array(game.players.enumerated()), id: \.element.id) { index, p in
                                            if index != playerIndex {
                                                Button(action: {
                                                    if let warning = game.forceImposter(at: index) {
                                                        adminWarning = warning
                                                        showWarningAlert = true
                                                    }
                                                }) {
                                                    Text(p.name)
                                                        .font(.system(size: 13, weight: .semibold))
                                                        .foregroundColor(p.isImposter ? Color.theme.danger : .white)
                                                        .padding(.horizontal, 14)
                                                        .padding(.vertical, 8)
                                                        .background(p.isImposter ? Color.theme.danger.opacity(0.3) : Color.theme.background)
                                                        .cornerRadius(16)
                                                        .overlay(
                                                            RoundedRectangle(cornerRadius: 16)
                                                                .stroke(p.isImposter ? Color.theme.danger : Color.theme.accent.opacity(0.3), lineWidth: 1)
                                                        )
                                                }
                                            }
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                }
                            }

                            Divider()
                                .background(Color.theme.textSecondary.opacity(0.3))

                            // Set imposter for NEXT round
                            VStack(spacing: 12) {
                                HStack {
                                    Text("SET FOR NEXT ROUND")
                                        .font(.system(size: 11, weight: .bold, design: .rounded))
                                        .foregroundColor(Color.theme.accent)
                                        .tracking(1)

                                    if game.nextRoundImposterIndex != nil {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.system(size: 12))
                                            .foregroundColor(Color.theme.success)
                                    }
                                }

                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 10) {
                                        ForEach(Array(game.players.enumerated()), id: \.element.id) { index, p in
                                            Button(action: {
                                                if game.nextRoundImposterIndex == index {
                                                    game.nextRoundImposterIndex = nil  // Deselect
                                                } else {
                                                    game.nextRoundImposterIndex = index
                                                }
                                            }) {
                                                Text(p.name)
                                                    .font(.system(size: 13, weight: .semibold))
                                                    .foregroundColor(game.nextRoundImposterIndex == index ? Color.theme.accent : .white)
                                                    .padding(.horizontal, 14)
                                                    .padding(.vertical, 8)
                                                    .background(game.nextRoundImposterIndex == index ? Color.theme.accent.opacity(0.3) : Color.theme.background)
                                                    .cornerRadius(16)
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: 16)
                                                            .stroke(game.nextRoundImposterIndex == index ? Color.theme.accent : Color.theme.accent.opacity(0.3), lineWidth: 1)
                                                    )
                                            }
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                }

                                if let nextIndex = game.nextRoundImposterIndex, nextIndex < game.players.count {
                                    Text("\(game.players[nextIndex].name) will be imposter next round")
                                        .font(.caption)
                                        .foregroundColor(Color.theme.accent)
                                } else {
                                    Text("Tap to pre-set next round's imposter")
                                        .font(.caption)
                                        .foregroundColor(Color.theme.textSecondary)
                                }
                            }
                        }
                        .padding(.vertical, 16)
                        .background(Color.theme.cardBackground)
                        .cornerRadius(16)
                        .padding(.horizontal, 30)
                        .padding(.bottom, 20)
                    }

                    Button(action: {
                        withAnimation {
                            revealed = true
                        }
                    }) {
                        VStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [Color.theme.accent, Color.theme.accentSecondary],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 120, height: 120)
                                    .shadow(color: Color.theme.accent.opacity(0.5), radius: 20, y: 10)

                                Image(systemName: "hand.tap.fill")
                                    .font(.system(size: 44))
                                    .foregroundColor(.white)
                            }

                            Text("TAP TO REVEAL")
                                .font(.system(size: 14, weight: .bold, design: .rounded))
                                .foregroundColor(Color.theme.textSecondary)
                                .tracking(2)
                        }
                    }

                    Spacer()
                }
            }
        }
        .preferredColorScheme(.dark)
        .alert("Imposter Changed", isPresented: $showWarningAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(adminWarning ?? "")
        }
    }
}

// MARK: - Reveal View

struct RevealView: View {
    @ObservedObject var game: GameState
    @State private var showWord = false
    @State private var showImposter = false
    @State private var animateWord = false
    @State private var animateImposter = false

    var imposter: Player? {
        game.players.first { $0.isImposter }
    }

    var body: some View {
        ZStack {
            Color.theme.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                VStack(spacing: 20) {
                    Image(systemName: "bubble.left.and.bubble.right.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color.theme.warning, Color.theme.accentSecondary],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )

                    Text("DISCUSSION TIME")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundColor(Color.theme.textPrimary)

                    Text("Find the imposter!")
                        .font(.subheadline)
                        .foregroundColor(Color.theme.textSecondary)
                }

                Spacer()

                // Word reveal card
                if showWord {
                    VStack(spacing: 12) {
                        Text("THE WORD WAS")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(Color.theme.textSecondary)
                            .tracking(2)

                        Text(game.secretWord)
                            .font(.system(size: 36, weight: .black, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color.theme.accent, Color.theme.accentSecondary],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    }
                    .padding(.vertical, 30)
                    .padding(.horizontal, 40)
                    .background(Color.theme.cardBackground)
                    .cornerRadius(20)
                    .padding(.horizontal, 40)
                    .scaleEffect(animateWord ? 1 : 0.8)
                    .opacity(animateWord ? 1 : 0)
                    .onAppear {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                            animateWord = true
                        }
                    }
                }

                Spacer()

                if showImposter {
                    // Imposter revealed
                    VStack(spacing: 16) {
                        Text("THE IMPOSTER WAS")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(Color.theme.textSecondary)
                            .tracking(2)

                        HStack(spacing: 14) {
                            ZStack {
                                Circle()
                                    .fill(Color.theme.danger)
                                    .frame(width: 56, height: 56)

                                Image(systemName: "eye.slash.fill")
                                    .font(.system(size: 22))
                                    .foregroundColor(.white)
                            }

                            Text(imposter?.name ?? "Unknown")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(Color.theme.danger)
                        }
                    }
                    .padding(.vertical, 24)
                    .padding(.horizontal, 30)
                    .background(Color.theme.danger.opacity(0.15))
                    .cornerRadius(20)
                    .scaleEffect(animateImposter ? 1 : 0.8)
                    .opacity(animateImposter ? 1 : 0)
                    .onAppear {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                            animateImposter = true
                        }
                    }
                } else if showWord {
                    Button(action: {
                        showImposter = true
                    }) {
                        HStack(spacing: 10) {
                            Image(systemName: "eye.fill")
                            Text("REVEAL IMPOSTER")
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(Color.theme.danger)
                        .cornerRadius(16)
                    }
                    .padding(.horizontal, 40)
                } else {
                    Button(action: {
                        showWord = true
                    }) {
                        HStack(spacing: 10) {
                            Image(systemName: "text.magnifyingglass")
                            Text("REVEAL WORD")
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            LinearGradient(
                                colors: [Color.theme.accent, Color.theme.accentSecondary],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(16)
                    }
                    .padding(.horizontal, 40)
                }

                Spacer()

                Button(action: { game.resetGame() }) {
                    HStack(spacing: 10) {
                        Image(systemName: "arrow.counterclockwise")
                        Text("PLAY AGAIN")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        LinearGradient(
                            colors: [Color.theme.success, Color.theme.success.opacity(0.7)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(16)
                    .shadow(color: Color.theme.success.opacity(0.4), radius: 12, y: 4)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
        }
    }
}

// MARK: - Preview

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
