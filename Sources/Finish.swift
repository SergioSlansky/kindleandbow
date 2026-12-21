import SwiftUI
let pine = Color(red:0.09,green:0.31,blue:0.23)
let coral = Color(red:0.59,green:0.27,blue:0.11)
let ivory = Color(red:1,green:0.993,blue:0.973)
let ink = Color(red:0.23,green:0.19,blue:0.13)
let santaRed = Color(red:0.53,green:0.19,blue:0.20)
let quietInk = Color(red:0.40,green:0.37,blue:0.32)
let brass = Color(red:0.79,green:0.69,blue:0.52)

struct Finish: View {
    var leather = false
    static let grain: NSImage = {
        let bitmap = NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:256,pixelsHigh:256,bitsPerSample:8,samplesPerPixel:1,hasAlpha:false,isPlanar:false,colorSpaceName:.deviceWhite,bytesPerRow:256,bitsPerPixel:8)!
        var seed:UInt32 = 17
        for i in 0..<65536 {
            seed = seed &* 1664525 &+ 1013904223
            bitmap.bitmapData![i] = UInt8(seed >> 24)
        }
        let image = NSImage(size:NSSize(width:128,height:128))
        image.addRepresentation(bitmap)
        return image
    }()
    var body: some View {
        ZStack {
            LinearGradient(colors: leather ? [pine,Color(red:0.045,green:0.205,blue:0.158)] : [Color(red:1,green:0.996,blue:0.98),Color(red:0.989,green:0.981,blue:0.951)],startPoint:.topLeading,endPoint:.bottomTrailing)
            if leather {
                Image(nsImage:Self.grain).resizable(resizingMode:.tile).opacity(0.085)
            } else if let paper = PaperSurface.image {
                Image(nsImage:paper).resizable(resizingMode:.tile)
            } else {
                Image(nsImage:Self.grain).resizable(resizingMode:.tile).opacity(0.021)
            }
            if leather {
                RoundedRectangle(cornerRadius:8).stroke(brass.opacity(0.48),style:StrokeStyle(lineWidth:1,dash:[4,4])).padding(6).shadow(color:.black,radius:0.6,y:1)
                LinearGradient(colors:[.clear,ivory.opacity(0.12),.black.opacity(0.26)],
                               startPoint:.leading,endPoint:.trailing)
                    .frame(width:3).frame(maxWidth:.infinity,alignment:.trailing)
            }
        }.allowsHitTesting(false)
    }
}
extension View {
    func recessed(_ color:Color) -> some View {
        background(RoundedRectangle(cornerRadius:8).fill(color.shadow(.inner(color:.black.opacity(0.22),radius:2,y:1))))
            .overlay(RoundedRectangle(cornerRadius:8).stroke(ink.opacity(0.23),lineWidth:1))
            .shadow(color:.white.opacity(0.12),radius:0,y:1)
    }
}
struct Enamel: ButtonStyle {
    @Environment(\.isEnabled) var enabled
    func makeBody(configuration c:Configuration) -> some View {
        c.label.font(.headline).foregroundStyle(ivory).padding(.horizontal,16).padding(.vertical,6)
            .background(LinearGradient(colors:[pine.opacity(0.83),pine],startPoint:.top,endPoint:.bottom),in:RoundedRectangle(cornerRadius:6))
            .overlay(RoundedRectangle(cornerRadius:6).stroke(.white.opacity(0.28)))
            .shadow(color:ink.opacity(0.15),radius:c.isPressed ? 0 : 1.5,y:c.isPressed ? 0 : 1)
            .offset(y:c.isPressed ? 2 : 0).opacity(enabled ? 1 : 0.55)
    }
}
struct Recipient:View {
    let p:Person
    let selected:Bool
    @State private var hover=false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var body:some View {
        HStack(spacing:10){
            Text(String(p.name.prefix(1)).uppercased()).font(DisplayType.font(24,weight:640,opticalSize:40)).lineLimit(1).minimumScaleFactor(0.65)
                .foregroundStyle(selected ? ivory : brass).frame(width:38,height:38)
                .background(selected ? pine : .black.opacity(0.17),in:Circle())
                .overlay(Circle().stroke(brass.opacity(0.55)))
                .overlay(alignment:.bottomTrailing){
                    if p.done {
                        Image(systemName:"checkmark").font(.system(size:8,weight:.bold)).foregroundStyle(pine)
                            .frame(width:15,height:15).background(brass,in:Circle())
                            .overlay(Circle().stroke(pine,lineWidth:1))
                            .offset(x:2,y:1).accessibilityHidden(true)
                    }
                }
            VStack(alignment:.leading,spacing:3){
                HStack {
                    Text(p.name).font(.headline).lineLimit(1).help(p.name)
                    Spacer(minLength:3)
                    Text("\(p.count)/\(p.gifts.count) · \(p.done ? "Done" : "In progress")").font(.caption).opacity(0.84).fixedSize()
                }
                HStack(spacing:4) {
                    Text(money(p.spent)).fontWeight(.semibold)
                        .contentTransition(.numericText())
                    Text("spent").opacity(0.85)
                    Text("·")
                    Text(p.budget.map { money($0) + " budget" } ?? "No budget").opacity(0.9)
                    if let remaining=p.remaining,remaining<0 {
                        Image(systemName:"exclamationmark.circle.fill").foregroundStyle(selected ? coral : brass).help("Over budget")
                    }
                }.font(.system(size:12)).lineLimit(1).monospacedDigit().minimumScaleFactor(0.72)
                if !p.santaGifts.isEmpty {
                    Label("Santa \(p.santaBought)/\(p.santaGifts.count) bought",systemImage:"sparkles")
                        .font(.caption).monospacedDigit().foregroundStyle(selected ? santaRed : brass)
                }
            }
        }.foregroundStyle(selected ? pine : ivory).padding(9)
            .background {
                if selected {
                    RoundedRectangle(cornerRadius:7).fill(LinearGradient(colors:[ivory,Color(red:0.964,green:0.949,blue:0.906)],startPoint:.top,endPoint:.bottom))
                        .overlay(RoundedRectangle(cornerRadius:5).stroke(ink.opacity(0.17)).padding(3))
                        .shadow(color:.black.opacity(0.14),radius:1.5,y:1)
                } else if hover {
                    RoundedRectangle(cornerRadius:7).fill(ivory.opacity(0.075))
                        .overlay(RoundedRectangle(cornerRadius:7).stroke(brass.opacity(0.2)))
                }
            }.contentShape(Rectangle())
            .onHover{v in withAnimation(reduceMotion ? nil : .easeOut(duration:0.12)){hover=v}}
    }
}
struct Ledger: View {
    let people:[Person]
    var spent:Int {people.reduce(0){$0+$1.spent}}
    var budget:Int {people.reduce(0){$0+($1.budget ?? 0)}}
    var unset:Int {people.filter{$0.budget==nil}.count}
    var missing:Int {people.reduce(0){$0+$1.missingBoughtCosts}}
    var santaCount:Int {people.reduce(0){$0+$1.santaGifts.count}}
    var santaBought:Int {people.reduce(0){$0+$1.santaBought}}
    var santaSpent:Int {people.reduce(0){$0+$1.santaSpent}}
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    var body:some View {
        VStack(spacing:7){
            Rectangle().fill(brass.opacity(0.55)).frame(height:1).padding(.bottom,4)
            HStack {
                Text("Total spent")
                Spacer()
                Text(money(spent)).bold().contentTransition(.numericText())
            }.font(.system(size:17,design:.serif)).foregroundStyle(ivory)
            HStack {
                Text("Total budget")
                Spacer()
                Text(unset == people.count ? "Not set" : money(budget)).contentTransition(.numericText())
            }.foregroundStyle(brass)
            if santaCount>0 {
                HStack {
                    Label("Santa",systemImage:"sparkles")
                    Spacer()
                    Text("\(santaBought)/\(santaCount) bought")
                }.font(.caption).foregroundStyle(brass)
                    .help("Santa gifts: \(money(santaSpent)) spent, included in total spent")
            }
            if unset>0 && unset<people.count {
                Text("\(unset) without budgets").font(.caption).foregroundStyle(ivory.opacity(0.75)).frame(maxWidth:.infinity,alignment:.leading)
            }
            if missing>0 {
                Label("\(missing) bought without costs",systemImage:"exclamationmark.circle").font(.caption).foregroundStyle(brass).frame(maxWidth:.infinity,alignment:.leading)
            }
            if !people.isEmpty && unset == 0 && missing == 0 && spent > budget {
                Label("\(money(spent-budget)) over budget",systemImage:"exclamationmark.circle").font(.caption).foregroundStyle(brass).frame(maxWidth:.infinity,alignment:.leading)
            }
        }.monospacedDigit().lineLimit(1).minimumScaleFactor(0.75).padding(.horizontal,6)
            .animation(reduceMotion ? nil : .easeOut(duration:0.26),value:spent)
            .animation(reduceMotion ? nil : .easeOut(duration:0.26),value:budget)
            .help("Spending includes bought gifts with a cost. The budget sums all set budgets.")
    }
}

struct AmountButton:View {
    let title:String
    let value:Int?
    let save:(Int?)->Void
    @State private var showing = false
    @State private var draft = ""
    @FocusState private var editingAmount:Bool
    var body:some View {
        Button {
            draft = value.map { String(format:"%lld.%02lld",Int64($0/100),Int64($0%100)) } ?? ""
            showing=true
        } label:{
            HStack(spacing:4){
                if title == "Budget" {
                    Text(value == nil ? "Set budget" : "Budget")
                    if let value { Text(money(value)).bold() }
                    Image(systemName:"pencil").font(.caption)
                } else {
                    Text(value.map(money) ?? "Add cost").fontWeight(value == nil ? .regular : .semibold)
                }
            }.foregroundStyle(pine).monospacedDigit().padding(.vertical,3).contentShape(Rectangle())
        }.buttonStyle(.plain).help("Edit "+title.lowercased())
            .popover(isPresented:$showing) {
                VStack(alignment:.leading,spacing:12){
                    Text(title).font(.headline)
                    HStack {
                        Text("$")
                        TextField("0.00",text:$draft).focused($editingAmount).onSubmit{commit()}
                    }
                    if !draft.clean.isEmpty && cents(draft) == nil {
                        Text("Enter a positive amount or zero, with up to two decimals.").font(.caption).foregroundStyle(coral).fixedSize(horizontal:false,vertical:true)
                    }
                    HStack {
                        if value != nil { Button("Clear"){save(nil);showing=false} }
                        Spacer()
                        Button("Cancel"){showing=false}.keyboardShortcut(.cancelAction)
                        Button("Save"){commit()}.keyboardShortcut(.defaultAction).disabled(cents(draft) == nil)
                    }
                }.padding(16).frame(width:260).onAppear{editingAmount=true}
            }
    }
    func commit(){
        if let amount = cents(draft){save(amount);showing=false}
    }
}

struct GiftProgress: View {
    let count:Int
    let total:Int
    var fraction:CGFloat { total > 0 ? CGFloat(count)/CGFloat(total) : 0 }
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    var body:some View {
        GeometryReader { g in
            ZStack(alignment:.leading) {
                Capsule().fill(Color(red:0.90,green:0.89,blue:0.86))
                    .overlay(Capsule().stroke(ink.opacity(0.14),lineWidth:1))
                Capsule().fill(pine).frame(width:g.size.width*min(1,max(0,fraction)))
                    .opacity(fraction>0 ? 1:0)
                    .animation(reduceMotion ? nil : .spring(response:0.40,dampingFraction:0.86),value:fraction)
            }
        }.frame(height:8)
        .accessibilityLabel("Gift progress")
        .accessibilityValue("\(count) of \(total) gifts bought")
    }
}
