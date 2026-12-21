import Foundation

func cents(_ input:String) -> Int? {
    var value = input.trimmingCharacters(in:.whitespacesAndNewlines)
    if value.hasPrefix("$") { value.removeFirst() }
    guard value.range(of:#"^(?:(?:[0-9]+|[0-9]{1,3}(?:,[0-9]{3})+)(?:\.[0-9]{0,2})?|\.[0-9]{1,2})$"#,options:.regularExpression) != nil else { return nil }
    let parts = value.replacingOccurrences(of:",",with:"").components(separatedBy:".")
    guard let dollars = Int(parts[0].isEmpty ? "0":parts[0]), dollars <= 999999999 else {return nil}
    let fraction = parts.count == 2 ? parts[1] : ""
    return dollars * 100 + (Int((fraction+"00").prefix(2)) ?? 0)
}
func money(_ total:Int) -> String {
    (Decimal(total)/100).formatted(.currency(code:"USD").locale(Locale(identifier:"en_US")).precision(.fractionLength(total%100 == 0 ? 0 : 2)))
}
