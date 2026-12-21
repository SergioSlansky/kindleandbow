import SwiftUI

// Stationery-inspired artwork, drawn at display resolution.
struct StationeryArt: View {
    enum Kind { case invitation, gift, complete }
    let kind: Kind

    var body: some View {
        Canvas { ctx, size in
            var c = ctx
            let scale = min(size.width/180,size.height/120)
            c.translateBy(x:(size.width-180*scale)/2,y:(size.height-120*scale)/2)
            c.scaleBy(x:scale,y:scale)
            let green = pine
            let gold = Color(red:0.68,green:0.48,blue:0.22)
            let paper = Color(red:0.985,green:0.964,blue:0.897)
            func line(_ pts:[CGPoint],color:Color = green,width:CGFloat = 1.35) {
                let path=Path { p in
                    if let first=pts.first {p.move(to:first);for pt in pts.dropFirst(){p.addLine(to:pt)}}
                }
                c.stroke(path,with:.color(color),style:StrokeStyle(lineWidth:width,lineCap:.round,lineJoin:.round))
            }
            func point(_ x:CGFloat,_ y:CGFloat)->CGPoint{CGPoint(x:x,y:y)}
            func box(_ x:CGFloat,_ y:CGFloat,_ w:CGFloat,_ h:CGFloat,_ r:CGFloat,_ fill:Color,_ outline:Color = green){
                let path=Path(roundedRect:CGRect(x:x,y:y,width:w,height:h),cornerRadius:r)
                c.fill(path,with:.color(fill))
                c.stroke(path,with:.color(outline),style:StrokeStyle(lineWidth:1.35,lineJoin:.round))
            }
            func star(_ x:CGFloat,_ y:CGFloat,_ radius:CGFloat) {
                let s=Path {p in
                    p.move(to:point(x,y-radius));p.addQuadCurve(to:point(x+radius,y),control:point(x+1,y-1))
                    p.addQuadCurve(to:point(x,y+radius),control:point(x+1,y+1))
                    p.addQuadCurve(to:point(x-radius,y),control:point(x-1,y+1))
                    p.addQuadCurve(to:point(x,y-radius),control:point(x-1,y-1));p.closeSubpath()
                }
                c.fill(s,with:.color(gold.opacity(0.85)))
            }
            func sprig(_ x:CGFloat,_ y:CGFloat,_ dir:CGFloat){
                let stem=Path {p in p.move(to:point(x,y));p.addQuadCurve(to:point(x+dir*19,y-35),control:point(x+dir*18,y-17))}
                c.stroke(stem,with:.color(green.opacity(0.68)),style:StrokeStyle(lineWidth:1,lineCap:.round))
                for i in 0..<5 {
                    let t=CGFloat(i);let bx=x+dir*(3.5+t*3.2);let by=y-6-t*5.5
                    let sign:CGFloat=i%2==0 ? -1:1
                    let leaf=Path{p in
                        p.move(to:point(bx,by));p.addQuadCurve(to:point(bx+sign*dir*9,by-7),control:point(bx+sign*dir*10,by-1))
                        p.addQuadCurve(to:point(bx,by),control:point(bx+sign*dir*2,by-8));p.closeSubpath()
                    }
                    c.fill(leaf,with:.color(green.opacity(0.22)));c.stroke(leaf,with:.color(green.opacity(0.7)),lineWidth:0.8)
                }
            }
            let ground=Path(ellipseIn:CGRect(x:31,y:100,width:118,height:6));c.fill(ground,with:.color(ink.opacity(0.07)))
            switch kind {
            case .invitation:
                box(44,49,92,51,3,paper)
                let open=Path{p in p.move(to:point(44,49));p.addLine(to:point(90,19));p.addLine(to:point(136,49));p.closeSubpath()}
                c.fill(open,with:.color(paper));c.stroke(open,with:.color(green),style:StrokeStyle(lineWidth:1.25,lineJoin:.round))
                box(59,30,62,57,2,ivory)
                line([point(67,43),point(113,43)],color:gold)
                for y in [51.0,57.0,63.0] {line([point(69,y),point(108,y)],color:green.opacity(0.37),width:0.8)}
                let front=Path{p in p.move(to:point(44,49));p.addLine(to:point(90,78));p.addLine(to:point(136,49));p.addLine(to:point(136,100));p.addLine(to:point(44,100));p.closeSubpath()}
                c.fill(front,with:.color(paper));c.stroke(front,with:.color(green),style:StrokeStyle(lineWidth:1.25,lineJoin:.round))
                line([point(44,100),point(78,71)],color:green.opacity(0.65));line([point(136,100),point(102,71)],color:green.opacity(0.65))
                c.fill(Path(ellipseIn:CGRect(x:84,y:72,width:12,height:12)),with:.color(gold))
                star(30,36,5);star(145,24,7);sprig(38,99,-1);sprig(144,100,1)
            case .gift:
                box(52,53,75,47,2,paper)
                box(48,43,83,14,2,ivory)
                box(84,43,11,57,0,Color(red:0.82,green:0.70,blue:0.46),gold)
                let bow=Path{p in
                    p.move(to:point(90,44));p.addCurve(to:point(58,26),control1:point(79,26),control2:point(64,16))
                    p.addCurve(to:point(90,44),control1:point(52,37),control2:point(79,40))
                    p.addCurve(to:point(120,23),control1:point(103,22),control2:point(115,16))
                    p.addCurve(to:point(90,44),control1:point(134,35),control2:point(104,42))
                    p.move(to:point(90,44));p.addQuadCurve(to:point(76,66),control:point(84,55))
                    p.move(to:point(90,44));p.addQuadCurve(to:point(109,63),control:point(101,51))
                }
                c.stroke(bow,with:.color(gold),style:StrokeStyle(lineWidth:2,lineCap:.round,lineJoin:.round))
                // A tiny hang tag.
                let tag=Path{p in p.move(to:point(117,52));p.addLine(to:point(143,57));p.addLine(to:point(147,67));p.addLine(to:point(139,76));p.addLine(to:point(114,71));p.closeSubpath()}
                c.fill(tag,with:.color(ivory));c.stroke(tag,with:.color(green),lineWidth:1)
                c.fill(Path(ellipseIn:CGRect(x:120,y:60,width:3,height:3)),with:.color(gold))
                star(29,32,7);star(140,18,5);star(152,84,4);sprig(42,100,-1)
            case .complete:
                let ribbon=Path {p in
                    p.move(to:point(73,65));p.addLine(to:point(59,108));p.addLine(to:point(74,102));p.addLine(to:point(82,111));p.addLine(to:point(91,73));p.closeSubpath()
                    p.move(to:point(106,65));p.addLine(to:point(122,108));p.addLine(to:point(107,102));p.addLine(to:point(99,111));p.addLine(to:point(89,73));p.closeSubpath()
                }
                c.fill(ribbon,with:.color(green.opacity(0.9)));c.stroke(ribbon,with:.color(green),lineWidth:1)
                let edge=Path {p in
                    for i in 0..<64 {
                        let angle=CGFloat(i)*2 * .pi/64
                        let r:CGFloat = i%2==0 ? 34:30.7
                        let pt=point(90+cos(angle)*r,49+sin(angle)*r)
                        if i==0 {p.move(to:pt)} else {p.addLine(to:pt)}
                    };p.closeSubpath()
                }
                c.fill(edge,with:.color(gold));c.stroke(edge,with:.color(gold),lineWidth:1)
                let medal=Path(ellipseIn:CGRect(x:63,y:22,width:54,height:54))
                c.fill(medal,with:.color(paper));c.stroke(medal,with:.color(gold),lineWidth:1.2)
                c.stroke(Path(ellipseIn:CGRect(x:67,y:26,width:46,height:46)),with:.color(gold.opacity(0.6)),style:StrokeStyle(lineWidth:0.8,dash:[1.5,2]))
                line([point(78,49),point(86,57),point(104,39)],color:green,width:3)
                star(37,32,7);star(143,40,6);star(132,17,4);sprig(52,101,-1);sprig(129,101,1)
            }
        }.accessibilityHidden(true)
    }
}

struct EmptyStationery: View {
    let kind:StationeryArt.Kind
    let title:String
    let message:String
    let actionTitle:String
    let action:()->Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var visible=false
    var body:some View {
        VStack(spacing:11) {
            StationeryArt(kind:kind).frame(width:180,height:120)
            Text(title).font(DisplayType.font(30)).foregroundStyle(ink)
            Text(message).font(.subheadline).foregroundStyle(quietInk).multilineTextAlignment(.center).fixedSize(horizontal:false,vertical:true)
            Button(actionTitle,action:action).buttonStyle(Enamel()).padding(.top,5)
        }.padding(18).frame(maxWidth:360)
            .frame(maxWidth:.infinity,maxHeight:.infinity)
            .opacity(visible ? 1 : 0).offset(y:visible || reduceMotion ? 0 : 5)
            .onAppear { if reduceMotion {visible=true} else {withAnimation(.easeOut(duration:0.24)){visible=true}} }
    }
}

struct DelightNotice: Identifiable {
    let id=UUID()
    var title:String
    var message:String?
    var kind: Kind = .info
    var undo:(()->Void)? = nil
    enum Kind { case info, gift, complete }
}
struct NoticeCard: View {
    let notice:DelightNotice
    let dismiss:()->Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var settle=false
    var body:some View {
        HStack(spacing:12){
            ZStack {
                Circle().fill(Color(red:0.94,green:0.91,blue:0.82)).frame(width:39,height:39)
                Image(systemName:notice.kind == .complete ? "seal.fill" : notice.kind == .gift ? "checkmark" : "bell")
                    .font(.system(size:20,weight:.semibold)).foregroundStyle(pine)
                    .scaleEffect(settle || reduceMotion ? 1 : 0.65)
                if notice.kind != .info && !reduceMotion {
                    ForEach(0..<8) { i in
                        let angle=Double(i)*Double.pi/4
                        Image(systemName:i%2==0 ? "sparkle" : "circle.fill")
                            .font(.system(size:i%2==0 ? 8 : 4)).foregroundStyle(brass)
                            .offset(x:cos(angle)*(settle ? 39:9),y:sin(angle)*(settle ? 39:9))
                            .opacity(settle ? 0 : 1)
                    }
                }
            }.accessibilityHidden(true)
            VStack(alignment:.leading,spacing:3){
                Text(notice.title).font(DisplayType.font(18)).lineLimit(2)
                if let message=notice.message {
                    Text(message).font(.caption).foregroundStyle(quietInk).lineLimit(2)
                }
            }.frame(maxWidth:.infinity,alignment:.leading)
            if let undo=notice.undo {
                Button("Undo"){dismiss();undo()}.buttonStyle(.plain).foregroundStyle(pine).font(.headline)
            }
            Button(action:dismiss){Image(systemName:"xmark").font(.system(size:10,weight:.semibold)).foregroundStyle(quietInk).padding(6)}
                .buttonStyle(.plain).accessibilityLabel("Dismiss notification")
        }.padding(11).background(ivory,in:RoundedRectangle(cornerRadius:9))
            .overlay(RoundedRectangle(cornerRadius:9).stroke(Color(red:0.74,green:0.64,blue:0.44).opacity(0.65)))
            .shadow(color:ink.opacity(0.16),radius:8,y:3).frame(maxWidth:430)
            .onAppear {if reduceMotion {settle=true} else {withAnimation(.spring(response:0.46,dampingFraction:0.57)){settle=true}}}
    }
}

struct CompletionSlip:View {
    let person:Person
    let replay: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var body:some View {
        HStack(spacing:8){
            if reduceMotion {
                SnowGlobe(time:2.65).frame(width:76,height:66).accessibilityHidden(true)
            } else {
                Button(action:replay) {
                    SnowGlobe(time:2.65).frame(width:76,height:66).contentShape(Rectangle())
                }.buttonStyle(SoftPress()).help("Replay celebration")
                    .accessibilityLabel("Replay celebration")
            }
            VStack(alignment:.leading,spacing:4){
                Text(person.unbought == 0 && !person.gifts.isEmpty ? "All wrapped up!" : "Marked done")
                    .font(DisplayType.font(21)).foregroundStyle(pine)
                Text(person.unbought > 0 ? "\(person.unbought) still to buy. You can reopen this list." : person.gifts.isEmpty ? "You can add gifts or reopen this list whenever you like." : "Every gift on this list is bought.")
                    .font(.caption).foregroundStyle(quietInk).fixedSize(horizontal:false,vertical:true)
            }
            Spacer(minLength:0)
        }.padding(.horizontal,8).padding(.vertical,3)
            .background(Color(red:0.987,green:0.979,blue:0.949),in:RoundedRectangle(cornerRadius:7))
            .overlay(RoundedRectangle(cornerRadius:7).stroke(pine.opacity(0.18)))
    }
}

struct SoftPress:ButtonStyle {
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.982 : 1)
            .animation(reduceMotion ? nil : .spring(response:0.22,dampingFraction:0.74),value:configuration.isPressed)
    }
}

struct GiftCheck: View {
    let bought:Bool
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    @State private var pop=false
    @State private var firstRender=true
    var body:some View {
        ZStack {
            RoundedRectangle(cornerRadius:4).fill(bought ? pine : ivory)
                .overlay(RoundedRectangle(cornerRadius:4).stroke(bought ? pine : quietInk,lineWidth:1.25))
                .frame(width:19,height:19)
            if bought {
                Image(systemName:"checkmark").font(.system(size:12,weight:.bold)).foregroundStyle(ivory)
                    .transition(.scale.combined(with:.opacity))
            }
        }.frame(width:20,height:22)
            .scaleEffect(pop && !reduceMotion ? 1.23 : 1)
            .animation(reduceMotion ? nil : .spring(response:0.29,dampingFraction:0.62),value:bought)
            .task(id:bought){
                if firstRender {firstRender=false;return}
                guard bought,!reduceMotion else {pop=false;return}
                withAnimation(.spring(response:0.20,dampingFraction:0.5)){pop=true}
                try? await Task.sleep(for:.milliseconds(160))
                guard !Task.isCancelled else{return}
                withAnimation(.spring(response:0.24,dampingFraction:0.60)){pop=false}
            }.accessibilityHidden(true)
    }
}
