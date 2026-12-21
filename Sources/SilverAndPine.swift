import SwiftUI

@main struct SilverAndPine: App {
    var body: some Scene {
        Window("Silver + Pine", id:"main") { Home().tint(pine).preferredColorScheme(.light) }
            .defaultSize(width:930,height:640)
    }
}
struct Home: View {
    @AppStorage("recipients-v1") var saved = Data()
    @State var people = [Person]()
    @State var selection: UUID?
    @State var name = ""
    @State private var showingAddPersonForm = false
    @State private var newBudget = ""
    private enum PersonField: Hashable { case sidebar, formName, formBudget }
    private var invalidNewBudget: Bool { showingAddPersonForm && !newBudget.clean.isEmpty && cents(newBudget) == nil }
    private var canAddPerson: Bool { !name.clean.isEmpty && !invalidNewBudget }
    @State var rename = ""
    @State var dialogPerson: UUID?
    @State var editing = false
    @State var removing = false
    @State var duplicate = false
    @State var pendingName = ""
    @State var failed = false
    @State var notice: DelightNotice?
    @FocusState private var input: PersonField?
    @Environment(\.accessibilityReduceMotion) var reduceMotion

    func post(_ next:DelightNotice) {
        withAnimation(reduceMotion ? nil : .easeOut(duration:0.2)){notice=next}
    }
    func dismissNotice() {
        withAnimation(reduceMotion ? nil : .easeOut(duration:0.18)){notice=nil}
    }
    private func showAddPersonForm() {
        input = nil
        withAnimation(reduceMotion ? nil : .easeInOut(duration:0.20)) {
            showingAddPersonForm = true
        }
    }
    private func cancelAddPersonForm() {
        name = ""
        newBudget = ""
        input = nil
        withAnimation(reduceMotion ? nil : .easeInOut(duration:0.20)) {
            showingAddPersonForm = false
            if selection == nil { selection = people.first?.id }
        }
    }
    func requestAdd(){
        let title=name.clean
        guard canAddPerson else {return}
        if people.contains(where:{$0.name.nameKey == title.nameKey}) {
            pendingName=title;duplicate=true
        } else {add(title)}
    }
    func add(_ title:String){
        let person = Person(name:title,budget:showingAddPersonForm ? cents(newBudget) : nil)
        withAnimation(reduceMotion ? nil : .spring(response:0.31,dampingFraction:0.84)){
            people.append(person);selection=person.id;showingAddPersonForm=false
        }
        name = ""
        newBudget = ""
        input=nil
        post(DelightNotice(title:"\(person.name) added",message:"Ready for gift ideas."))
    }
    func personBinding(_ snapshot:Person)->Binding<Person>{
        Binding(get:{people.first{$0.id == snapshot.id} ?? snapshot},
                set:{updated in if let i=people.firstIndex(where:{$0.id == snapshot.id}){people[i]=updated}})
    }
    func deletePerson(){
        guard let i=people.firstIndex(where:{$0.id == dialogPerson}) else{return}
        let removed=people[i]
        let previousSelection=selection
        withAnimation(reduceMotion ? nil : .easeInOut(duration:0.2)){
            people.remove(at:i)
            if selection == removed.id {selection=people.isEmpty ? nil : people[min(i,people.count-1)].id}
        }
        post(DelightNotice(title:"\(removed.name) removed",message:"Their gifts and budget were removed too.",undo:{
            guard !people.contains(where:{$0.id == removed.id}) else{return}
            withAnimation(reduceMotion ? nil : .easeInOut(duration:0.2)){
                people.insert(removed,at:min(i,people.count))
                if previousSelection == removed.id && !showingAddPersonForm { selection=removed.id }
            }
        }))
    }
    private var addPersonForm: some View {
        VStack(spacing:16) {
            StationeryArt(kind:.invitation).frame(width:120,height:80)
            Text("Add a person")
                .font(DisplayType.font(30))
                .foregroundStyle(ink)
                .accessibilityAddTraits(.isHeader)
            VStack(alignment:.leading,spacing:6) {
                Text("Name").font(.subheadline.weight(.semibold))
                TextField("Who are you shopping for?",text:$name)
                    .textFieldStyle(.plain)
                    .focused($input,equals:.formName)
                    .accessibilityLabel("Name")
                    .onSubmit(requestAdd)
                    .padding(10).recessed(ivory)
            }
            VStack(alignment:.leading,spacing:6) {
                HStack(spacing:4) {
                    Text("Budget").font(.subheadline.weight(.semibold))
                    Text("(optional)").font(.caption).foregroundStyle(quietInk)
                }
                HStack(spacing:5) {
                    Text("$").foregroundStyle(pine).accessibilityHidden(true)
                    TextField("0.00",text:$newBudget)
                        .textFieldStyle(.plain)
                        .focused($input,equals:.formBudget)
                        .accessibilityLabel("Budget (optional)")
                        .onSubmit(requestAdd)
                }.padding(10).recessed(ivory)
                if invalidNewBudget {
                    Text("Enter a positive amount or zero, with up to two decimal places.")
                        .font(.caption).foregroundStyle(coral)
                        .fixedSize(horizontal:false,vertical:true)
                }
            }
            HStack(spacing:15) {
                Button("Cancel",action:cancelAddPersonForm)
                    .buttonStyle(.plain).foregroundStyle(pine)
                    .keyboardShortcut(.cancelAction)
                Button("Add person",action:requestAdd)
                    .buttonStyle(Enamel())
                    .disabled(!canAddPerson)
                    .keyboardShortcut(.defaultAction)
            }.frame(maxWidth:.infinity,alignment:.trailing).padding(.top,4)
        }.frame(maxWidth:300).padding(24)
            .frame(maxWidth:.infinity,maxHeight:.infinity)
            .task {
                // Wait for the text field to enter the window after the canvas transition.
                try? await Task.sleep(for:.milliseconds(160))
                guard !Task.isCancelled,showingAddPersonForm,input != .formBudget else {return}
                input = .formName
            }
    }
    var body: some View {
        HStack(spacing:0) {
            VStack(alignment:.leading,spacing:14){
                HStack(spacing:9) {
                    Image(systemName:"gift.fill")
                        .font(.system(size:20,weight:.regular))
                        .offset(y:1).accessibilityHidden(true)
                    Text("Silver + Pine")
                        .font(DisplayType.font(26,weight:580,opticalSize:64))
                        .tracking(-0.35)
                        .lineLimit(1).minimumScaleFactor(0.85)
                }
                .frame(maxWidth:.infinity,minHeight:54)
                .foregroundStyle(ivory.shadow(.inner(color:.black.opacity(0.27),radius:0.8,y:0.7)))
                if !people.isEmpty {
                    HStack {
                        TextField("Add a person",text:$name).textFieldStyle(.plain).focused($input,equals:.sidebar).onSubmit(requestAdd)
                        Button(action:requestAdd){Image(systemName:"plus.circle.fill").font(.title2)}
                            .buttonStyle(SoftPress()).foregroundStyle(pine).opacity(canAddPerson ? 1:0.45)
                            .disabled(!canAddPerson).help("Add person").accessibilityLabel("Add person")
                    }.padding(9).foregroundStyle(ink).recessed(ivory)
                    HStack {
                        Text("People").font(DisplayType.font(17))
                        Spacer()
                        Text("\(people.filter(\.done).count) of \(people.count) done")
                            .font(.subheadline.weight(.semibold)).monospacedDigit()
                            .contentTransition(.numericText())
                    }.foregroundStyle(brass)
                    ScrollViewReader { scroll in
                        ScrollView {
                            VStack(spacing:4){
                                ForEach(people){ p in
                                    Button {
                                        withAnimation(reduceMotion ? nil : .easeInOut(duration:0.16)){
                                            selection = p.id
                                            showingAddPersonForm = false
                                            newBudget = ""
                                        }
                                    } label:{
                                        Recipient(p:p,selected:p.id == selection)
                                    }.buttonStyle(SoftPress()).id(p.id)
                                }
                            }.padding(.vertical,2)
                        }
                        .onChange(of:people.count){old,new in
                            if new > old, let selection {
                                withAnimation(reduceMotion ? nil : .easeInOut(duration:0.22)){scroll.scrollTo(selection,anchor:.bottom)}
                            }
                        }
                    }
                    Ledger(people:people)
                }
            }.padding(18).frame(width:286).frame(maxHeight:.infinity,alignment:.top).background(Finish(leather:true))
                .overlay(alignment:.trailing) {
                    // Cast the leather edge's shadow across the paper only.
                    LinearGradient(stops:[
                        .init(color:ink.opacity(0.36),location:0),
                        .init(color:ink.opacity(0.21),location:0.12),
                        .init(color:ink.opacity(0.095),location:0.34),
                        .init(color:ink.opacity(0.028),location:0.67),
                        .init(color:ink.opacity(0),location:1)
                    ],startPoint:.leading,endPoint:.trailing)
                    .frame(width:21).offset(x:21)
                    .allowsHitTesting(false).accessibilityHidden(true)
                }
                .zIndex(1)
            Divider()
            ZStack {
                Finish().accessibilityHidden(true).zIndex(0)
                Group {
                    if showingAddPersonForm {
                        addPersonForm.transition(.opacity)
                    } else if let selected=people.first(where:{$0.id == selection}) {
                        Detail(person:personBinding(selected),
                               edit:{dialogPerson=selected.id;rename=selected.name;editing=true},
                               remove:{dialogPerson=selected.id;removing=true},
                               post:post)
                            .id(selected.id)
                    } else {
                        EmptyStationery(kind:.invitation,title:"Who’s on your list?",message:"Start with someone you’d love to surprise.",actionTitle:"Add a person",action:showAddPersonForm)
                    }
                }.zIndex(1)
                if let notice {
                    VStack {
                        Spacer()
                        NoticeCard(notice:notice,dismiss:dismissNotice).id(notice.id)
                            .padding(.horizontal,18).padding(.bottom,16)
                            .transition(reduceMotion ? .opacity : .move(edge:.bottom).combined(with:.opacity))
                    }.zIndex(2)
                }
            }.frame(maxWidth:.infinity,maxHeight:.infinity)
        }.frame(minWidth:790,minHeight:480).foregroundStyle(ink)
        .onAppear {
            if !saved.isEmpty {
                do {people = try JSONDecoder().decode([Person].self,from:saved)}
                catch {failed = true;return}
            }
            selection = people.first?.id
        }
        .onChange(of:people){ _,list in
            if !failed, let value = try? JSONEncoder().encode(list) {saved = value}
        }
        .task(id:notice?.id){
            guard let active=notice else{return}
            try? await Task.sleep(for:.seconds(active.undo == nil ? 4:9))
            guard !Task.isCancelled,notice?.id == active.id else{return}
            dismissNotice()
        }
        .alert("Add another \(pendingName)?",isPresented:$duplicate) {
            Button("Cancel",role:.cancel){}
            Button("Add anyway"){add(pendingName)}
        } message:{Text("Someone with this name is already on your list.")}
        .alert("Rename person",isPresented:$editing){
            TextField("Name",text:$rename)
            Button("Cancel",role:.cancel){}
            Button("Save"){
                if let i=people.firstIndex(where:{$0.id == dialogPerson}),!rename.clean.isEmpty{people[i].name=rename.clean}
            }.disabled(rename.clean.isEmpty)
        }
        .alert("Remove this person?",isPresented:$removing){
            Button("Cancel",role:.cancel){}
            Button("Delete",role:.destructive){deletePerson()}
        } message:{
            if let p=people.first(where:{$0.id == dialogPerson}) {
                Text("\(p.name) and their \(p.gifts.count) \(p.gifts.count == 1 ? "gift" : "gifts") will be removed.")
            }
        }
        .disabled(failed)
        .alert("Couldn’t load your list. Saved data has been preserved.",isPresented:$failed){Button("Quit"){NSApp.terminate(nil)}}
    }
}
struct Detail: View {
    @Binding var person: Person
    let edit:()->Void
    let remove:()->Void
    let post:(DelightNotice)->Void
    @State private var celebration: UUID?
    @State var gift = ""
    @State var cost = ""
    var invalidCost:Bool { !cost.clean.isEmpty && cents(cost) == nil }
    @State var bought = false
    @State var fromSanta = false
    @State var target: UUID?
    @State var rename = ""
    @State var editing = false
    @State var deleting = false
    @State var duplicate = false
    @State var pendingGift:Gift?
    @FocusState var input:Bool
    @Environment(\.accessibilityReduceMotion) var reduceMotion

    func requestAdd(){
        guard !gift.clean.isEmpty, !invalidCost else{return}
        let new=Gift(name:gift.clean,bought:bought,cost:cents(cost),fromSanta:fromSanta ? true : nil)
        if person.duplicateGift(new.name) {pendingGift=new;duplicate=true}
        else{add(new)}
    }
    func add(_ new:Gift){
        let wasDone=person.done
        withAnimation(reduceMotion ? nil : .spring(response:0.33,dampingFraction:0.80)){
            person.gifts.append(new);person.refresh()
        }
        gift = "";cost = "";bought = false;fromSanta=false;input=true
        if new.bought {celebrate(new,wasDone:wasDone)}
        else if wasDone && !person.done {post(DelightNotice(title:"List reopened",message:"\(new.name) is still to buy."))}
        else {post(DelightNotice(title:new.isSanta ? "Santa gift added" : "Gift added",message:new.name))}
    }
    func celebrate(_ item:Gift,wasDone:Bool,undo:(()->Void)?=nil) {
        let complete=person.done && !wasDone
        post(DelightNotice(title:complete ? "All wrapped up, \(person.name)!" : "One more gift sorted!",
                           message:complete ? "\(person.count) of \(person.gifts.count) gifts bought." : item.name,
                           kind:complete ? .complete : .gift,undo:undo))
    }
    func toggle(_ item:Gift){
        guard let i=person.gifts.firstIndex(where:{$0.id == item.id}) else{return}
        let wasDone=person.done
        let before=person.gifts[i].bought
        withAnimation(reduceMotion ? nil : .spring(response:0.35,dampingFraction:0.76)){
            person.gifts[i].bought.toggle();person.refresh()
        }
        let undo:()->Void = {
            guard let index=person.gifts.firstIndex(where:{$0.id == item.id}),person.gifts[index].bought != before else{return}
            withAnimation(reduceMotion ? nil : .easeInOut(duration:0.18)){person.gifts[index].bought=before;person.refresh();person.done=wasDone}
        }
        if !before {celebrate(person.gifts[i],wasDone:wasDone,undo:undo)}
        else{post(DelightNotice(title:"Back on the shopping list",message:item.name,undo:undo))}
    }
    func toggleDone(){
        let wasDone=person.done
        withAnimation(reduceMotion ? nil : .spring(response:0.35,dampingFraction:0.80)){person.done.toggle()}
        if person.done {
            post(DelightNotice(title:"\(person.name) is done!",message:person.unbought > 0 ? "\(person.unbought) still to buy. Status set manually." : "One less thing on your list.",kind:.complete,
                               undo:{if person.done != wasDone {person.done=wasDone}}))
        } else{post(DelightNotice(title:"List reopened",message:person.name,undo:{if person.done != wasDone {person.done=wasDone}}))}
    }
    func removeGift(){
        guard let i=person.gifts.firstIndex(where:{$0.id == target})else{return}
        let removed=person.gifts[i]
        let wasDone=person.done
        withAnimation(reduceMotion ? nil : .easeInOut(duration:0.2)){person.gifts.remove(at:i);person.refresh()}
        let completed=person.done && !wasDone
        post(DelightNotice(title:completed ? "All remaining gifts bought!" : "Gift removed",message:removed.name,kind:completed ? .complete : .info,undo:{
            guard !person.gifts.contains(where:{$0.id == removed.id}) else{return}
            withAnimation(reduceMotion ? nil : .easeInOut(duration:0.2)){
                person.gifts.insert(removed,at:min(i,person.gifts.count));person.refresh();person.done=wasDone
            }
        }))
    }
    func changeSource(_ item:Gift){
        guard let i=person.gifts.firstIndex(where:{$0.id == item.id}) else{return}
        let before=person.gifts[i].fromSanta
        withAnimation(reduceMotion ? nil : .easeInOut(duration:0.22)){
            person.gifts[i].fromSanta=person.gifts[i].isSanta ? nil:true
        }
        let nowSanta=person.gifts[i].isSanta
        post(DelightNotice(title:nowSanta ? "Marked from Santa" : "Moved to your gifts",message:item.name,
                           undo:{
            if let j=person.gifts.firstIndex(where:{$0.id == item.id}),person.gifts[j].isSanta == nowSanta{
                withAnimation(reduceMotion ? nil : .easeInOut(duration:0.22)){person.gifts[j].fromSanta=before}
            }
        }))
    }
    @ViewBuilder func giftRows(_ items:[Gift])->some View {
        ForEach(items){item in
            GiftRow(item:item,toggle:{toggle(item)},setCost:{amount in
                if let i=person.gifts.firstIndex(where:{$0.id == item.id}) { person.gifts[i].cost=amount }
            },changeSource:{changeSource(item)},renameGift:{target=item.id;rename=item.name;editing=true},deleteGift:{target=item.id;deleting=true})
            .transition(reduceMotion ? .opacity : .offset(y:5).combined(with:.opacity))
            Rectangle().fill(pine.opacity(0.19)).frame(height:1)
        }
    }
    var body:some View {
        VStack(alignment:.leading,spacing:15){
            HStack {
                Text(person.name).font(DisplayType.font(36,weight:620,opticalSize:48)).lineLimit(1).minimumScaleFactor(0.65).help(person.name)
                Spacer(minLength:5)
                Button(action:toggleDone) {
                    Label(person.done ? "Done" : "In progress", systemImage:person.done ? "checkmark.circle.fill" : "circle.dotted")
                        .font(.headline).foregroundStyle(person.done ? pine : coral).padding(.horizontal,12).padding(.vertical,7)
                        .background(person.done ? Color(red:0.91,green:0.95,blue:0.92) : Color(red:0.985,green:0.947,blue:0.921),in:Capsule())
                        .overlay(Capsule().stroke((person.done ? pine : coral).opacity(0.5))).fixedSize()
                }.buttonStyle(SoftPress()).help(person.done ? "Mark in progress" : "Mark done")
                Menu {
                    Button("Rename person",action:edit)
                    Button("Delete person…",role:.destructive,action:remove)
                } label:{Image(systemName:"ellipsis")}.menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize()
            }
            VStack(alignment:.leading,spacing:7){
                HStack {
                    Text("\(person.count) of \(person.gifts.count) gifts bought").foregroundStyle(quietInk)
                        .contentTransition(.numericText())
                    Spacer()
                    AmountButton(title:"Budget",value:person.budget){person.budget=$0}
                }
                GiftProgress(count:person.count,total:person.gifts.count)
                if let remaining=person.remaining {
                    ViewThatFits(in:.horizontal){
                        HStack(spacing:6){
                            Text("\(money(person.spent)) spent").monospacedDigit()
                            Text("·")
                            Label(remaining<0 ? "\(money(-remaining)) over budget" : "\(money(remaining)) remaining",systemImage:remaining<0 ? "exclamationmark.circle" : "checkmark.circle")
                                .foregroundStyle(remaining<0 ? coral : pine).monospacedDigit()
                            if remaining>=0 && person.planned > (person.budget ?? 0) {
                                Text("· Planned gifts exceed budget").foregroundStyle(coral)
                            }
                        }.fixedSize(horizontal:true,vertical:false)
                        VStack(alignment:.leading,spacing:3){
                            Text("\(money(person.spent)) spent · \(remaining<0 ? "\(money(-remaining)) over budget" : "\(money(remaining)) remaining")").foregroundStyle(remaining<0 ? coral : quietInk)
                            if remaining>=0 && person.planned > (person.budget ?? 0) {Text("Planned gifts exceed budget").foregroundStyle(coral)}
                        }.fixedSize(horizontal:false,vertical:true)
                    }.font(.caption).foregroundStyle(quietInk)
                }
                if person.missingBoughtCosts>0 {
                    Label("\(person.missingBoughtCosts) bought \(person.missingBoughtCosts == 1 ? "gift needs a cost" : "gifts need costs")",systemImage:"exclamationmark.circle").font(.caption).foregroundStyle(coral)
                }
            }
            VStack(alignment:.leading,spacing:8){
                HStack {
                    TextField("Add a gift",text:$gift).textFieldStyle(.plain).focused($input).onSubmit(requestAdd)
                    Divider().frame(height:20)
                    HStack(spacing:3){
                        Text("$").foregroundStyle(invalidCost ? coral : pine)
                        TextField("Cost",text:$cost).textFieldStyle(.plain).onSubmit(requestAdd).monospacedDigit().frame(width:76)
                    }
                    Picker("Status",selection:$bought){
                        Text("Need to buy").tag(false)
                        Text("Bought").tag(true)
                    }.labelsHidden().fixedSize()
                    Button("Add",action:requestAdd).buttonStyle(Enamel()).disabled(gift.clean.isEmpty || invalidCost)
                }
                Rectangle().fill(ink.opacity(0.12)).frame(height:1)
                HStack(spacing:7){
                    Toggle(isOn:$fromSanta){
                        Label("From Santa",systemImage:"sparkles")
                            .font(.subheadline).foregroundStyle(fromSanta ? santaRed : quietInk)
                    }.toggleStyle(.checkbox).tint(santaRed)
                    Spacer()
                }
            }.padding(10).recessed(Color(red:1,green:0.998,blue:0.99))
            if invalidCost {
                Label("Enter a cost like $24.95 or leave it blank.",systemImage:"exclamationmark.circle").font(.caption).foregroundStyle(coral)
            }
            if person.gifts.isEmpty && !person.done {
                GeometryReader { geometry in
                    ScrollView {
                        EmptyStationery(kind:.gift,title:"No gifts yet",message:"Every thoughtful gift starts with an idea.",actionTitle:"Add a gift",action:{input=true})
                            .frame(minHeight:geometry.size.height)
                    }
                }
            } else {
                ScrollView {
                    VStack(spacing:0){
                        if person.done {
                            CompletionSlip(person:person,replay:{celebration=UUID()}).padding(.bottom,8)
                                .transition(reduceMotion ? .opacity : .move(edge:.top).combined(with:.opacity))
                        }
                        if person.santaGifts.isEmpty {
                            giftRows(person.gifts)
                        } else {
                            if !person.familyGifts.isEmpty {
                                GiftSectionHeading(title:"From us",symbol:"gift",items:person.familyGifts,accent:pine)
                                giftRows(person.familyGifts)
                            }
                            GiftSectionHeading(title:"From Santa",symbol:"sparkles",items:person.santaGifts,accent:santaRed)
                                .padding(.top,person.familyGifts.isEmpty ? 0:14)
                            giftRows(person.santaGifts)
                        }
                    }
                }
            }
        }.padding(28).frame(maxWidth:.infinity,maxHeight:.infinity,alignment:.topLeading)
        .onChange(of:person.done) { _,done in
            celebration = done && !reduceMotion ? UUID() : nil
        }
        .onChange(of:reduceMotion) { _,reduced in
            if reduced { celebration = nil }
        }
        .overlay {
            if let run = celebration, person.done, !reduceMotion {
                SnowGlobeCelebration {
                    guard celebration == run else { return }
                    withAnimation(.easeOut(duration:0.28)) { celebration = nil }
                }.id(run).transition(.opacity)
            }
        }
        .onAppear{input=true}
        .alert("Add this gift again?",isPresented:$duplicate){
            Button("Cancel",role:.cancel){}
            Button("Add anyway"){if let new=pendingGift {add(new)};pendingGift=nil}
        } message:{Text("A gift with this name is already listed for \(person.name).")}
        .alert("Rename gift",isPresented:$editing){
            TextField("Gift",text:$rename)
            Button("Cancel",role:.cancel){}
            Button("Save"){if let i=person.gifts.firstIndex(where:{$0.id == target}),!rename.clean.isEmpty{person.gifts[i].name=rename.clean}}.disabled(rename.clean.isEmpty)
        }
        .alert("Remove this gift?",isPresented:$deleting){
            Button("Cancel",role:.cancel){}
            Button("Delete",role:.destructive){removeGift()}
        } message:{if let g=person.gifts.first(where:{$0.id == target}){Text(g.name)}}
    }
}

struct GiftRow: View {
    let item:Gift
    let toggle:()->Void
    let setCost:(Int?)->Void
    let changeSource:()->Void
    let renameGift:()->Void
    let deleteGift:()->Void
    @State private var hover=false
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    var body: some View {
        HStack(spacing:9){
            Button(action:toggle){
                HStack(spacing:11){
                    GiftCheck(bought:item.bought)
                    Text(item.name).font(.system(size:17,weight:.medium,design:.serif))
                        .strikethrough(item.bought,color:pine.opacity(0.6)).multilineTextAlignment(.leading)
                    Spacer(minLength:6)
                    Text(item.bought ? "Bought" : "Need to buy")
                        .font(.subheadline).foregroundStyle(item.bought ? pine : quietInk).fixedSize()
                }.contentShape(Rectangle())
            }.buttonStyle(SoftPress()).help(item.bought ? "Mark as need to buy" : "Mark as bought")
            AmountButton(title:"Cost",value:item.cost,save:setCost)
            Menu {
                Button(item.isSanta ? "Move to gifts from us" : "Mark as from Santa",action:changeSource)
                Button("Rename gift",action:renameGift)
                Button("Delete gift…",role:.destructive,action:deleteGift)
            } label:{Image(systemName:"ellipsis")}.menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize()
        }.padding(.vertical,12).padding(.horizontal,3)
            .background(hover ? ivory.opacity(0.75) : Color.clear,in:RoundedRectangle(cornerRadius:6))
            .onHover { value in withAnimation(reduceMotion ? nil : .easeOut(duration:0.12)){hover=value}}
    }
}

struct GiftSectionHeading:View {
    let title:String
    let symbol:String
    let items:[Gift]
    let accent:Color
    var count:Int {items.filter(\.bought).count}
    var spent:Int {items.reduce(0){$0+($1.bought ? ($1.cost ?? 0):0)}}
    var body:some View {
        HStack(spacing:7){
            Label(title,systemImage:symbol).font(DisplayType.font(20)).foregroundStyle(accent)
            Spacer(minLength:5)
            Text("\(count)/\(items.count) bought · \(money(spent)) spent")
                .font(.caption).foregroundStyle(quietInk).monospacedDigit().minimumScaleFactor(0.75)
        }.padding(.horizontal,4).padding(.vertical,8)
            .overlay(alignment:.bottom){Rectangle().fill(accent.opacity(0.27)).frame(height:1)}
    }
}
