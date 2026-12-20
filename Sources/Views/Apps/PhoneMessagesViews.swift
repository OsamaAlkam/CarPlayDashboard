import SwiftUI

struct PhoneAppView: View {
    @Environment(CarPlayStore.self) private var store
    @State private var dialNumber = ""

    private let keypad = ["1","2","3","4","5","6","7","8","9","*","0","#"]

    var body: some View {
        HStack(spacing: 18) {
            // Left: Favorites
            VStack(alignment: .leading, spacing: 10) {
                Text("Favorites")
                    .font(.title3.bold())

                ScrollView {
                    VStack(spacing: 8) {
                        ForEach(store.contacts) { contact in
                            Button {
                                store.startCall(to: contact.name)
                            } label: {
                                HStack(spacing: 12) {
                                    Text(contact.initials)
                                        .font(.headline.bold())
                                        .foregroundStyle(.white)
                                        .frame(width: 44, height: 44)
                                        .background(contact.color.gradient, in: Circle())
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(contact.name).font(.subheadline.bold())
                                        Text(contact.label).font(.caption).foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Text("Call")
                                        .font(.caption.bold())
                                        .foregroundStyle(.green)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(Color.green.opacity(0.18), in: Capsule())
                                }
                                .padding(10)
                                .background(.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity)

            // Right: Keypad or Active Call
            VStack {
                if let activeName = store.activeCallName {
                    VStack(spacing: 16) {
                        Text(String(activeName.prefix(1)).uppercased())
                            .font(.largeTitle.bold())
                            .foregroundStyle(.white)
                            .frame(width: 80, height: 80)
                            .background(LinearGradient(colors: [.green, .blue], startPoint: .topLeading, endPoint: .bottomTrailing), in: Circle())

                        VStack(spacing: 4) {
                            Text(activeName).font(.title2.bold())
                            Text(CarPlayStore.formatTime(TimeInterval(store.callDuration)))
                                .font(.subheadline.monospacedDigit())
                                .foregroundStyle(.green)
                        }

                        HStack(spacing: 16) {
                            Button(store.isCallMuted ? "Unmute" : "Mute") {
                                store.isCallMuted.toggle()
                            }
                            .font(.subheadline.bold())
                            .padding(.horizontal, 18)
                            .padding(.vertical, 12)
                            .background(.primary.opacity(0.12), in: Capsule())

                            Button("End Call") {
                                store.endCall()
                            }
                            .font(.subheadline.bold())
                            .foregroundStyle(.white)
                            .padding(.horizontal, 22)
                            .padding(.vertical, 12)
                            .background(Color.red, in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                } else {
                    VStack(spacing: 10) {
                        Text(dialNumber.isEmpty ? "Enter Number" : dialNumber)
                            .font(.title3.bold().monospacedDigit())
                            .foregroundStyle(dialNumber.isEmpty ? .secondary : .primary)
                            .frame(height: 32)

                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                            ForEach(keypad, id: \.self) { key in
                                Button(key) {
                                    if dialNumber.count < 14 { dialNumber.append(key) }
                                }
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .frame(height: 44)
                                .background(.primary.opacity(0.1), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .buttonStyle(.plain)
                            }
                        }

                        HStack(spacing: 16) {
                            Button {
                                if !dialNumber.isEmpty { store.startCall(to: dialNumber) }
                            } label: {
                                Image(systemName: "phone.fill")
                                    .font(.title3)
                                    .foregroundStyle(.white)
                                    .frame(width: 52, height: 52)
                                    .background(Color.green, in: Circle())
                            }
                            .buttonStyle(.plain)

                            Button("Clear") { dialNumber = "" }
                                .font(.caption.bold())
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(.primary.opacity(0.1), in: Capsule())
                                .buttonStyle(.plain)
                        }
                        .padding(.top, 4)
                    }
                    .frame(maxWidth: 260)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(14)
            .background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .padding(18)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.primary.opacity(0.12), lineWidth: 1))
    }
}

struct MessagesAppView: View {
    @Environment(CarPlayStore.self) private var store

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Messages").font(.title3.bold())
                Spacer()
                Text("Tap a message to have Siri read it aloud")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            ScrollView {
                VStack(spacing: 10) {
                    ForEach(store.messages) { msg in
                        Button {
                            store.readMessageAloud(msg)
                        } label: {
                            HStack(alignment: .top, spacing: 12) {
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack(spacing: 6) {
                                        if msg.unread {
                                            Circle().fill(Color.blue).frame(width: 8, height: 8)
                                        }
                                        Text(msg.sender).font(.subheadline.bold())
                                        Text(msg.time).font(.caption).foregroundStyle(.secondary)
                                    }
                                    Text(msg.text)
                                        .font(.footnote)
                                        .foregroundStyle(.secondary)
                                        .multilineTextAlignment(.leading)
                                }
                                Spacer()
                                Text("Read")
                                    .font(.caption.bold())
                                    .foregroundStyle(.blue)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color.blue.opacity(0.16), in: Capsule())
                            }
                            .padding(14)
                            .background(.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.primary.opacity(0.12), lineWidth: 1))
    }
}

struct CalendarAppView: View {
    @Environment(CarPlayStore.self) private var store

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Today's Schedule")
                .font(.title3.bold())

            ScrollView {
                VStack(spacing: 10) {
                    ForEach(store.events) { event in
                        HStack(spacing: 12) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(event.accent)
                                .frame(width: 5, height: 42)

                            VStack(alignment: .leading, spacing: 3) {
                                Text(event.title).font(.subheadline.bold())
                                Text("\(event.time) • \(event.location)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button("Navigate") {
                                store.selectDestination(event.destinationID)
                                store.activeRoute = .maps
                            }
                            .font(.caption.bold())
                            .foregroundStyle(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Color.blue, in: Capsule())
                            .buttonStyle(.plain)
                        }
                        .padding(14)
                        .background(.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.primary.opacity(0.12), lineWidth: 1))
    }
}
