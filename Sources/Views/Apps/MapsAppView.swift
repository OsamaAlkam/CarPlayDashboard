import SwiftUI
import MapKit

struct MapsAppView: View {
    @Environment(CarPlayStore.self) private var store
    @State private var cameraPosition: MapCameraPosition = .automatic

    var body: some View {
        ZStack {
            Map(position: $cameraPosition) {
                ForEach(store.destinations) { dest in
                    Marker(dest.name, systemImage: dest.icon, coordinate: dest.coordinate)
                        .tint(dest.tint)
                }
            }
            .mapStyle(.standard(elevation: .realistic))
            .onChange(of: store.selectedDestinationID, initial: true) { _, _ in
                withAnimation {
                    cameraPosition = .region(MKCoordinateRegion(
                        center: store.selectedDestination.coordinate,
                        span: MKCoordinateSpan(latitudeDelta: 0.04, longitudeDelta: 0.04)
                    ))
                }
            }

            VStack {
                HStack(alignment: .top, spacing: 12) {
                    // Turn banner
                    HStack(spacing: 12) {
                        Image(systemName: "arrow.turn.up.right")
                            .font(.title2.bold())
                            .foregroundStyle(.white)
                            .frame(width: 46, height: 46)
                            .background(Color.green, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                        VStack(alignment: .leading, spacing: 2) {
                            Text("350 m")
                                .font(.title3.bold())
                                .foregroundStyle(.white)
                            Text("Turn right onto \(store.selectedDestination.street)")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.85))
                        }
                    }
                    .padding(12)
                    .background(.black.opacity(0.8), in: RoundedRectangle(cornerRadius: 18, style: .continuous))

                    Spacer()

                    // Destination Picker Pills
                    HStack(spacing: 8) {
                        ForEach(store.destinations) { dest in
                            Button(dest.name) {
                                store.selectDestination(dest.id)
                            }
                            .font(.caption.bold())
                            .foregroundStyle(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(
                                store.selectedDestinationID == dest.id ? Color.blue : Color.black.opacity(0.75),
                                in: Capsule()
                            )
                        }
                    }
                }
                .padding(14)

                Spacer()

                HStack {
                    HStack(spacing: 14) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(store.selectedDestination.etaMinutes) min")
                                .font(.title3.bold())
                                .foregroundStyle(.green)
                            Text(String(format: "%.1f km • %@", store.selectedDestination.distanceKm, store.selectedDestination.name))
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.8))
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(.black.opacity(0.8), in: RoundedRectangle(cornerRadius: 18, style: .continuous))

                    Spacer()

                    Button("Dashboard") {
                        store.activeRoute = .dashboard
                    }
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(.black.opacity(0.8), in: Capsule())
                }
                .padding(14)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.white.opacity(0.14), lineWidth: 1))
    }
}
