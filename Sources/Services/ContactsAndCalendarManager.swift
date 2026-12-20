import Foundation
import Contacts
import EventKit
import UIKit

struct RealContact: Identifiable {
    let id: String
    let fullName: String
    let phoneNumber: String
    let initials: String
}

struct RealCalendarEvent: Identifiable {
    let id: String
    let title: String
    let startDate: Date
    let location: String?
}

@Observable
final class ContactsAndCalendarManager {
    private let contactStore = CNContactStore()
    private let eventStore = EKEventStore()

    var contacts: [RealContact] = []
    var contactsAuthorized: Bool = false
    var isLoadingContacts: Bool = false
    var contactsError: String?

    var events: [RealCalendarEvent] = []
    var calendarAuthorized: Bool = false

    func loadContacts() {
        let status = CNContactStore.authorizationStatus(for: .contacts)
        switch status {
        case .authorized, .limited:
            contactsAuthorized = true
            contactsError = nil
            fetchContactsAsync()
        case .notDetermined:
            isLoadingContacts = true
            contactStore.requestAccess(for: .contacts) { [weak self] granted, _ in
                DispatchQueue.main.async {
                    self?.contactsAuthorized = granted
                    if granted {
                        self?.contactsError = nil
                        self?.fetchContactsAsync()
                    } else {
                        self?.isLoadingContacts = false
                        self?.contactsError = "Contacts access was denied. Tap Open Settings below to enable it."
                    }
                }
            }
        default:
            contactsAuthorized = false
            isLoadingContacts = false
            contactsError = "Contacts access is disabled. Tap Open Settings below to enable it."
        }
    }

    private func fetchContactsAsync() {
        guard !isLoadingContacts || contacts.isEmpty else { return }
        isLoadingContacts = true
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self else { return }
            let keys: [CNKeyDescriptor] = [
                CNContactGivenNameKey as CNKeyDescriptor,
                CNContactFamilyNameKey as CNKeyDescriptor,
                CNContactPhoneNumbersKey as CNKeyDescriptor
            ]
            let request = CNContactFetchRequest(keysToFetch: keys)
            request.sortOrder = .givenName
            var loaded: [RealContact] = []

            do {
                try self.contactStore.enumerateContacts(with: request) { contact, _ in
                    guard let phone = contact.phoneNumbers.first?.value.stringValue, !phone.isEmpty else { return }
                    let name = "\(contact.givenName) \(contact.familyName)".trimmingCharacters(in: .whitespaces)
                    let displayName = name.isEmpty ? phone : name
                    let initials = displayName.split(separator: " ").prefix(2).compactMap { $0.first }.map(String.init).joined().uppercased()
                    loaded.append(RealContact(id: contact.identifier, fullName: displayName, phoneNumber: phone, initials: initials.isEmpty ? "#" : initials))
                }
                DispatchQueue.main.async {
                    self.contacts = loaded
                    self.isLoadingContacts = false
                    self.contactsError = nil
                }
            } catch {
                DispatchQueue.main.async {
                    self.isLoadingContacts = false
                    self.contactsError = "Could not load contacts: \(error.localizedDescription)"
                }
            }
        }
    }

    func placeRealCall(phoneNumber: String) {
        let cleaned = phoneNumber.filter { "0123456789+*#".contains($0) }
        guard !cleaned.isEmpty, let url = URL(string: "tel://\(cleaned)") else { return }
        UIApplication.shared.open(url)
    }

    // MARK: - Real Calendar (EventKit)
    func loadCalendarEvents() {
        eventStore.requestFullAccessToEvents { [weak self] granted, _ in
            DispatchQueue.main.async {
                self?.calendarAuthorized = granted
                if granted {
                    self?.fetchTodayEvents()
                }
            }
        }
    }

    private func fetchTodayEvents() {
        let start = Date()
        let end = Calendar.current.date(byAdding: .day, value: 3, to: start) ?? start.addingTimeInterval(86400 * 3)
        let predicate = eventStore.predicateForEvents(withStart: start, end: end, calendars: nil)
        let ekEvents = eventStore.events(matching: predicate).sorted { $0.startDate < $1.startDate }

        events = ekEvents.prefix(12).map { ev in
            RealCalendarEvent(
                id: ev.eventIdentifier ?? UUID().uuidString,
                title: ev.title ?? "Untitled Event",
                startDate: ev.startDate,
                location: ev.location
            )
        }
    }
}
