import Foundation

@main struct ModelTests {
    static func main() throws {
        for invalid in ["", "-1", "3.142", "1,23", "x", "1000000000"] {
            precondition(cents(invalid) == nil, "Invalid cost accepted: \(invalid)")
        }
        precondition(cents("$29.95") == 2995)
        precondition(cents("1,000.05") == 100005)
        precondition(cents(".50") == 50)
        precondition(money(2995) == "$29.95")

        // Legacy records without budget, cost, or Santa classification remain readable.
        let legacy = #"[{"id":"00000000-0000-0000-0000-000000000001","name":"Example","done":false,"gifts":[{"id":"00000000-0000-0000-0000-000000000002","name":"Book","bought":true}]}]"#
        let decoded = try JSONDecoder().decode([Person].self, from: Data(legacy.utf8))
        precondition(decoded[0].budget == nil && decoded[0].spent == 0)
        precondition(decoded[0].missingBoughtCosts == 1)
        precondition(!decoded[0].gifts[0].isSanta)

        var person = Person(name: "Example", budget: 5000)
        person.refresh()
        precondition(!person.done)
        person.gifts = [
            Gift(name: "Book", bought: true, cost: 2995),
            Gift(name: "Toy", bought: false, cost: 2500, fromSanta: true)
        ]
        person.refresh()
        precondition(!person.done && person.unbought == 1)
        precondition(person.spent == 2995 && person.planned == 5495)
        precondition(person.remaining == 2005 && person.santaSpent == 0)
        precondition(person.santaGifts.count == 1 && person.familyGifts.count == 1)
        precondition(person.duplicateGift(" BOOK "))
        person.gifts[1].bought = true
        person.refresh()
        precondition(person.done && person.santaBought == 1)
        precondition(person.santaSpent == 2500 && person.remaining == -495)
        let data = try JSONEncoder().encode(person)
        let restored = try JSONDecoder().decode(Person.self, from: data)
        precondition(restored == person)
        print("Model tests passed.")
    }
}
