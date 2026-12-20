import SwiftUI

struct PhoneAppView: View {
    @Environment(CarPlayStore.self) private var store
    @State private var searchText = ""
    @State private var dialNumber = ""

    private let keypad = ["1","2","3","4","5","6","7","8","9","*","0","#"]

    private var filteredContacts: [RealContact] {
        if searchText.isEmpty { return store.pim.contacts }
        return store.pim.contacts.filter {
            $0.fullName.localizedCaseInsensitiveContains(searchText) || $0.phoneNumber.contains(searchText)
        }
    }

    var body: some View {
        HStack(spacing: 16) {
            // Left: Real iPhone Contacts
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Contacts").font(.title3.bold())
                    Spacer()
                    TextField("Search...", text: $searchText)
                        .textFieldStyle(.roundedBorder)
                        .frame(maxWidth: 160)
                }

                if store.pim.isLoadingContacts {
                    ProgressView("Loading Contacts...")
                        .padding(.top, 12)
                    Spacer()
                } else if let err = store.pim.contactsError {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(err)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        HStack(spacing: 10) {
                            Button("Open Settings") {
                                if let url = URL(string: UIApplication.openSettingsURLString) {
                                    UIApplication.shared.open(url)
                                }
                            }
                            .font(.caption.bold())
                            .foregroundStyle(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Color.blue, in: Capsule())

                            Button("Retry") {
                                store.pim.loadContacts()
                            }
                            .font(.caption.bold())
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(.primary.opacity(0.12), in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 8)
                    Spacer()
                } else if filteredContacts.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("No contacts found.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Button("Reload Contacts") {
                            store.pim.loadContacts()
                        }
                        .font(.caption.bold())
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(.primary.opacity(0.12), in: Capsule())
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 8)
                    Spacer()
                } else {
                    ScrollView {
                        VStack(spacing: 8) {
                            ForEach(filteredContacts.prefix(40)) { contact in
                                Button {
                                    store.pim.placeRealCall(phoneNumber: contact.phoneNumber)
                                } label: {
                                    HStack(spacing: 12) {
                                        Text(contact.initials)
                                            .font(.subheadline.bold())
                                            .foregroundStyle(.white)
                                            .frame(width: 40, height: 40)
                                            .background(Color.blue.gradient, in: Circle())
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(contact.fullName).font(.subheadline.bold()).lineLimit(1)
                                            Text(contact.phoneNumber).font(.caption).foregroundStyle(.secondary)
                                        }
                                        Spacer()
                                        Image(systemName: "phone.fill")
                                            .font(.caption.bold())
                                            .foregroundStyle(.green)
                                            .padding(9)
                                            .background(Color.green.opacity(0.18), in: Circle())
                                    }
                                    .padding(10)
                                    .background(.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity)

            // Right: Real Keypad (dials tel://)
            VStack(spacing: 10) {
                Text(dialNumber.isEmpty ? "Dial Number" : dialNumber)
                    .font(.title3.bold().monospacedDigit())
                    .foregroundStyle(dialNumber.isEmpty ? .secondary : .primary)
                    .frame(height: 30)

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                    ForEach(keypad, id: \.self) { key in
                        Button(key) {
                            if dialNumber.count < 16 { dialNumber.append(key) }
                        }
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .frame(height: 42)
                        .background(.primary.opacity(0.1), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .buttonStyle(.plain)
                    }
                }

                HStack(spacing: 16) {
                    Button {
                        store.pim.placeRealCall(phoneNumber: dialNumber)
                    } label: {
                        Image(systemName: "phone.fill")
                            .font(.title3)
                            .foregroundStyle(.white)
                            .frame(width: 50, height: 50)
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
            .frame(maxWidth: 250)
            .frame(maxHeight: .infinity)
            .padding(14)
            .background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.primary.opacity(0.12), lineWidth: 1))
        .onAppear { store.pim.loadContacts() }
    }
}

struct CalendarAppView: View {
    @Environment(CarPlayStore.self) private var store

    private func formatEventDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "E, h:mm a"
        return f.string(from: date)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Upcoming Schedule")
                .font(.title3.bold())

            if !store.pim.calendarAuthorized {
                Text("Allow Calendar access to see your real upcoming events.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else if store.pim.events.isEmpty {
                Text("No upcoming events in the next 3 days.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(store.pim.events) { event in
                            HStack(spacing: 12) {
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color.blue)
                                    .frame(width: 5, height: 42)

                                VStack(alignment: .leading, spacing: 3) {
                                    Text(event.title).font(.subheadline.bold())
                                    Text("\(formatEventDate(event.startDate))\(event.location.map { " • \($0)" } ?? "")")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                }
                                Spacer()
                                if let loc = event.location, !loc.isEmpty {
                                    Button("Navigate") {
                                        store.activeRoute = .maps
                                        Task { await store.locationNav.navigateToAddress(loc) }
                                    }
                                    .font(.caption.bold())
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(Color.blue, in: Capsule())
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(14)
                            .background(.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                    }
                }
            }
            Spacer()
        }
        .padding(18)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.primary.opacity(0.12), lineWidth: 1))
        .onAppear { store.pim.loadCalendarEvents() }
    }
}
