import Foundation

struct Gift: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var bought = false
    var cost:Int?
    var fromSanta:Bool?
    var isSanta:Bool {fromSanta == true}
}
struct Person: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var gifts = [Gift]()
    var done = false
    var budget:Int?
    var santaGifts:[Gift] { gifts.filter(\.isSanta) }
    var familyGifts:[Gift] { gifts.filter{!$0.isSanta} }
    var santaBought:Int { santaGifts.filter(\.bought).count }
    var santaSpent:Int { santaGifts.reduce(0){$0+($1.bought ? ($1.cost ?? 0):0)} }
    var spent:Int { gifts.reduce(0){ $0 + ($1.bought ? ($1.cost ?? 0) : 0) } }
    var planned:Int { gifts.reduce(0){ $0 + ($1.cost ?? 0) } }
    var count: Int { gifts.filter(\.bought).count }
    var unbought: Int { gifts.count-count }
    var missingBoughtCosts:Int { gifts.filter{ $0.bought && $0.cost == nil }.count }
    var remaining:Int? { budget.map{$0-spent} }
    mutating func refresh() { done = !gifts.isEmpty && count == gifts.count }
    func duplicateGift(_ title:String)->Bool {gifts.contains{$0.name.nameKey == title.nameKey}}
}
extension String {
    var clean:String { trimmingCharacters(in:.whitespacesAndNewlines) }
    var nameKey:String { clean.folding(options:[.caseInsensitive,.diacriticInsensitive],locale:.current) }
}
