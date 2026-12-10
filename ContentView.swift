import SwiftUI

struct ContentView: View {
    // Variable qui contient le texte affiché dans la zone d'état
    @State private var etatConnexion: String = "Non connecté"

    var body: some View {
        VStack(spacing: 30) {

            // Titre
            Text("Mon Mi Band 3")
                .font(.largeTitle)
                .fontWeight(.bold)

            // Bouton de recherche
            Button(action: {
                // Pour l'instant, on change juste le texte
                // Le code Bluetooth viendra plus tard
                etatConnexion = "Recherche en cours..."
            }) {
                Text("Chercher mon bracelet")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .cornerRadius(12)
            }
            .padding(.horizontal)

            // Zone d'état de la connexion
            Text(etatConnexion)
                .font(.body)
                .foregroundColor(.secondary)
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.gray.opacity(0.15))
                .cornerRadius(12)
                .padding(.horizontal)

            Spacer()
        }
        .padding(.top, 60)
    }
}

#Preview {
    ContentView()
}