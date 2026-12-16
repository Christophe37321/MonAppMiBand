import Foundation
import CoreBluetooth
import Combine

final class BluetoothManager: NSObject, ObservableObject, CBCentralManagerDelegate, CBPeripheralDelegate {

    @Published var etat: String = "Non connecté"
    @Published var peripherals: [CBPeripheral] = []

    private var centralManager: CBCentralManager!
    private var miBand: CBPeripheral?

    override init() {
        super.init()
        // queue: .main garantit que les @Published sont mis à jour sur le thread principal
        centralManager = CBCentralManager(delegate: self, queue: .main)
    }

    func startScan() {
        guard centralManager.state == .poweredOn else {
            etat = "Bluetooth indisponible"
            return
        }

        peripherals.removeAll()
        etat = "Recherche en cours..."
        centralManager.scanForPeripherals(
            withServices: nil,
            options: [CBCentralManagerScanOptionAllowDuplicatesKey: false]
        )
    }

    func stopScan() {
        centralManager.stopScan()
    }

    func connect(_ peripheral: CBPeripheral) {
        miBand = peripheral
        peripheral.delegate = self
        centralManager.stopScan()
        centralManager.connect(peripheral, options: nil)
        etat = "Connexion en cours..."
    }

    // MARK: - CBCentralManagerDelegate

    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        switch central.state {
        case .poweredOn:
            etat = "Bluetooth prêt"
        case .poweredOff:
            etat = "Bluetooth désactivé"
        case .unauthorized:
            etat = "Permission Bluetooth refusée"
        case .unsupported:
            etat = "Bluetooth non supporté"
        case .resetting:
            etat = "Bluetooth en réinitialisation"
        case .unknown:
            etat = "État Bluetooth inconnu"
        @unknown default:
            etat = "Bluetooth indisponible"
        }
    }

    func centralManager(_ central: CBCentralManager,
                        didDiscover peripheral: CBPeripheral,
                        advertisementData: [String : Any],
                        rssi RSSI: NSNumber) {

        let localName = advertisementData[CBAdvertisementDataLocalNameKey] as? String
        let displayName = peripheral.name ?? localName ?? ""

        // On affiche tous les appareils nommés, en priorisant ceux qui ressemblent à un Mi Band
        guard !displayName.isEmpty else { return }

        if !peripherals.contains(where: { $0.identifier == peripheral.identifier }) {
            peripherals.append(peripheral)

            if displayName.lowercased().contains("mi band") ||
               displayName.lowercased().contains("mi smart") {
                etat = "Bracelet trouvé : \(displayName)"
            } else if etat == "Recherche en cours..." {
                etat = "Appareils détectés : \(peripherals.count)"
            }
        }
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        etat = "Connecté à \(peripheral.name ?? "appareil")"
        peripheral.discoverServices(nil)
    }

    func centralManager(_ central: CBCentralManager,
                        didFailToConnect peripheral: CBPeripheral,
                        error: Error?) {
        etat = "Échec de connexion"
    }

    func centralManager(_ central: CBCentralManager,
                        didDisconnectPeripheral peripheral: CBPeripheral,
                        error: Error?) {
        etat = "Déconnecté"
    }

    // MARK: - CBPeripheralDelegate

    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        guard error == nil else {
            etat = "Erreur services : \(error!.localizedDescription)"
            return
        }

        // Étape suivante : découverte des caractéristiques du Mi Band 3
        // (authentification 00000001 / 00000009, batterie, pas, etc.)
        etat = "Services découverts (auth à venir)"
    }
}
