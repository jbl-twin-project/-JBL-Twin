import SwiftUI
import AVFoundation

@main
struct JBLTwinApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @State private var outputs: [AudioOutputInfo] = []
    @State private var status = "Готов к диагностике"
    @State private var observer: NSObjectProtocol?

    var body: some View {
        NavigationStack {
            List {
                Section("Состояние") {
                    Text(status)
                    Button("Обновить аудиовыходы") {
                        refreshOutputs()
                    }
                }

                Section("Текущий маршрут iOS") {
                    if outputs.isEmpty {
                        Text("Нет доступных выходов или маршрут ещё не обновлён.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(outputs) { output in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(output.name).font(.headline)
                                Text(output.type)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }

                Section("Важно") {
                    Text("Этот прототип только показывает текущий аудиомаршрут iOS. Он не подключает две Bluetooth-колонки и не обходит ограничения iOS.")
                }
            }
            .navigationTitle("JBL Twin")
            .onAppear {
                configureAudioSession()
                refreshOutputs()
                observer = NotificationCenter.default.addObserver(
                    forName: AVAudioSession.routeChangeNotification,
                    object: nil,
                    queue: .main
                ) { _ in
                    refreshOutputs()
                }
            }
            .onDisappear {
                if let observer {
                    NotificationCenter.default.removeObserver(observer)
                }
            }
        }
    }

    private func configureAudioSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playback, mode: .default, options: [.allowBluetoothA2DP])
            try session.setActive(true)
            status = "Аудиосессия активна"
        } catch {
            status = "Ошибка аудиосессии: \(error.localizedDescription)"
        }
    }

    private func refreshOutputs() {
        let session = AVAudioSession.sharedInstance()
        outputs = session.currentRoute.outputs.map {
            AudioOutputInfo(
                name: $0.portName,
                type: $0.portType.rawValue
            )
        }
        if outputs.isEmpty {
            status = "iOS не сообщает активный аудиовыход"
        } else {
            status = "Обнаружено выходов: \(outputs.count)"
        }
    }
}

struct AudioOutputInfo: Identifiable {
    let id = UUID()
    let name: String
    let type: String
}
