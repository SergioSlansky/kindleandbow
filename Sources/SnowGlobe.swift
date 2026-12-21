import SwiftUI

struct SnowGlobeCelebration: View {
    let dismiss: () -> Void
    @State private var start = Date()

    var body: some View {
        ZStack {
            Rectangle().fill(.ultraThinMaterial)
                .overlay(ivory.opacity(0.50))
            TimelineView(.animation(minimumInterval:1.0 / 60)) { frame in
                let t = max(0,frame.date.timeIntervalSince(start))
                let rise = 1 - exp(-7*t)
                SnowGlobe(time:t)
                    .aspectRatio(1,contentMode:.fit)
                    .frame(maxWidth:352,maxHeight:352)
                    .scaleEffect(0.94 + 0.06*rise)
                    .offset(y:14*(1-rise))
                    .opacity(min(1,t*6))
            }.padding(.horizontal,22).padding(.bottom,62)
        }
        .contentShape(Rectangle())
        .onTapGesture(perform:dismiss)
        .accessibilityElement(children:.ignore)
        .accessibilityLabel("Gift wrapped in a snow globe")
        .accessibilityAction(named:"Dismiss celebration",dismiss)
        .task {
            do { try await Task.sleep(for:.seconds(3.6)) } catch { return }
            dismiss()
        }
    }
}

// Both sizes use the same painted layers and the same registration points.
// Coordinates refer to the 1254 pt square original, with its center at (614,621).
struct SnowGlobe: View {
    let time: Double
    private static func artwork(_ name:String) -> Image {
        guard let url = Bundle.main.url(forResource:name,withExtension:"png"),
              let image = NSImage(contentsOf:url) else { return Image(systemName:"gift") }
        return Image(nsImage:image)
    }
    private static let globe = artwork("WinterGlobe")
    private static let bow = artwork("SatinBow")

    var body: some View {
        Canvas { context, size in
            let scale = min(size.width,size.height)/1254
            context.translateBy(x:size.width/2-614*scale,y:size.height/2-621*scale)
            context.scaleBy(x:scale,y:scale)
            var shadow = context
            shadow.addFilter(.blur(radius:13))
            shadow.fill(Path(ellipseIn:CGRect(x:220,y:1171,width:790,height:43)),with:.color(ink.opacity(0.15)))
            context.draw(Self.globe,in:CGRect(x:0,y:0,width:1254,height:1254))
            let scene = HolidayScene(c:context,t:time)
            scene.ribbon()
            scene.tie(Self.bow)
            scene.snow()
            scene.starlight()
        }
    }
}

private struct HolidayScene {
    var c: GraphicsContext
    let t: Double
    func ease(_ start:Double, _ end:Double) -> Double {
        let u = min(1,max(0,(t-start)/(end-start)))
        return u*u*(3-2*u)
    }

    // The two sides of the sash meet first. The second length rolls over the lid.
    func ribbon() {
        let w = 181*ease(0.33,1.04)
        let h = 322*ease(0.78,1.51)
        let warm = Color(red:0.91,green:0.69,blue:0.38)
        let light = Color(red:0.99,green:0.87,blue:0.65)
        let ochre = Color(red:0.76,green:0.47,blue:0.21)
        func band(_ path:Path,from:CGPoint,to:CGPoint) {
            var shade = c
            shade.clip(to:Path(CGRect(x:428,y:502,width:361,height:321)))
            shade.translateBy(x:3,y:5)
            shade.fill(path,with:.color(Color(red:0.28,green:0.08,blue:0.03).opacity(0.38)))
            c.fill(path,with:.linearGradient(Gradient(colors:[ochre,light,warm,warm,ochre]),
                                             startPoint:from,endPoint:to))
            var printGrain = c
            printGrain.clip(to:path)
            printGrain.blendMode = .overlay
            printGrain.opacity = 0.30
            printGrain.draw(Image(nsImage:Finish.grain),in:CGRect(x:402,y:485,width:410,height:355))
        }
        if w>0 {
            var path = Path()
            path.addRect(CGRect(x:428,y:676,width:w,height:39))
            path.addRect(CGRect(x:789-w,y:676,width:w,height:39))
            band(path,from:CGPoint(x:607,y:676),to:CGPoint(x:607,y:715))
        }
        if h>0 {
            var strip = Path()
            strip.move(to:CGPoint(x:585,y:822))
            strip.addLine(to:CGPoint(x:586,y:503))
            strip.addLine(to:CGPoint(x:632,y:502))
            strip.addLine(to:CGPoint(x:630,y:820))
            strip.addQuadCurve(to:CGPoint(x:585,y:822),control:CGPoint(x:609,y:830))
            strip.closeSubpath()
            let visible = strip.intersection(Path(CGRect(x:580,y:824-h,width:60,height:h+4)))
            band(visible,from:CGPoint(x:584,y:600),to:CGPoint(x:632,y:600))
            var fold = c
            fold.clip(to:visible)
            fold.fill(Path(CGRect(x:582,y:584,width:54,height:15)),
                      with:.linearGradient(Gradient(colors:[ink.opacity(0.53),ink.opacity(0)]),
                                           startPoint:CGPoint(x:600,y:585),endPoint:CGPoint(x:600,y:599)))
        }
    }

    func tie(_ bow:Image) {
        guard t>1.31 else {return}
        // Uncover the painted fabric along the path of each loop and notched tail.
        let frame = CGRect(x:451,y:427,width:325,height:162.5)
        var cloth = c
        if t<2.18 {
            var mask = Path()
            let radius = 25*ease(1.31,1.58)
            mask.addEllipse(in:CGRect(x:608-radius,y:501-radius,width:2*radius,height:2*radius))
            for sign in [-1.0,1.0] {
                func point(_ x:Double,_ y:Double)->CGPoint { CGPoint(x:608+sign*x,y:y) }
                let delay = sign>0 ? 0.07 : 0
                let progress = ease(1.40+delay,1.99+delay)
                let end = ease(1.61+delay,2.11+delay)
                var loop = Path()
                loop.move(to:point(0,500))
                loop.addCurve(to:point(155,483),control1:point(62,474),control2:point(132,422))
                loop.addCurve(to:point(0,500),control1:point(125,506),control2:point(96,503))
                var tail = Path()
                tail.move(to:point(0,504))
                tail.addCurve(to:point(169,564),control1:point(48,520),control2:point(83,571))
                for (path,u) in [(loop,progress),(tail,end)] where u>0 {
                    let brush = path.trimmedPath(from:0,to:u).strokedPath(
                        StrokeStyle(lineWidth:70*min(1,u*4),lineCap:.round,lineJoin:.round))
                    mask = mask.union(brush)
                }
            }
            cloth.clip(to:mask)
        }
        cloth.draw(bow,in:frame)
    }

    func snow() {
        var sky = c
        sky.clip(to:Path(ellipseIn:CGRect(x:151,y:67,width:926,height:926)))
        sky.clip(to:Path(CGRect(x:135,y:60,width:960,height:841)))
        for i in 1...94 {
            let n = Double(i)
            let z = 0.5 + 0.5*sin(2.72*n)
            let y = (n*351.59+t*(52+92*z)).truncatingRemainder(dividingBy:910)
            let x = 155+(n*212.41).truncatingRemainder(dividingBy:917)+22*sin(n*3.1+t*1.5)
            let radius = 1.45+z*3.3
            let alpha = (0.48+0.38*z)*min(1,max(0,(901-y)/69))
            sky.fill(Path(ellipseIn:CGRect(x:x-radius,y:y-radius,width:2*radius,height:2*radius)),
                     with:.color(ivory.opacity(alpha)))
        }
    }

    func starlight() {
        for (x,y,delay,radius) in [(462.0,240.0,0.23,46.0),(764,197,0.65,78),(888,321,1.05,40),(606,491,2.02,48)] {
            let intensity = ease(delay,delay+0.28)*(1-ease(delay+0.3,delay+0.93))
            if intensity<=0 {continue}
            let center = CGPoint(x:x,y:y)
            let glow = Path(ellipseIn:CGRect(x:x-radius,y:y-radius,width:2*radius,height:2*radius))
            let light = Color(red:1,green:0.88,blue:0.55)
            c.fill(glow,with:.radialGradient(Gradient(colors:[light.opacity(0.7*intensity),light.opacity(0)]),
                                           center:center,startRadius:0,endRadius:radius))
            var star = Path()
            let s = radius*intensity
            star.move(to:CGPoint(x:x,y:y-s))
            for (dx,dy) in [(0.05,-0.08),(0.61,0),(0.05,0.08),(0,1),(-0.05,0.08),(-0.61,0),(-0.05,-0.08)] {
                star.addLine(to:CGPoint(x:x+dx*s,y:y+dy*s))
            }
            star.closeSubpath()
            c.fill(star,with:.color(ivory.opacity(intensity)))
        }
    }
}
