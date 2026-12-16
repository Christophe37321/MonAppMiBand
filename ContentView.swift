import SwiftUI

struct ContentView: View {
    @StateObject private var bluetooth = BluetoothManager()

    var body: some View {
        VStack(spacing: 20) {
            Text("Mon Mi Band 3")
                .font(.largeTitle)
                .fontWeight(.bold)

            Button(action: {
                bluetooth.startScan()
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

            Text(bluetooth.etat)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.gray.opacity(0.15))
                .cornerRadius(12)
                .padding(.horizontal)

            List(bluetooth.peripherals, id: \.identifier) { peripheral in
                Button(action: {
                    bluetooth.connect(peripheral)
                }) {
                    HStack {
                        Text(peripheral.name ?? "Appareil sans nom")
                        Spacer()
                        Text(peripheral.identifier.uuidString.prefix(8))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .listStyle(.plain)

            Spacer()
        }
        .padding(.top, 50)
    }
}

#Preview {
    ContentView()
}
