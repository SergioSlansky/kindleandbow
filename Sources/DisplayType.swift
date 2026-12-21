import SwiftUI

enum DisplayType {
    // Load the bundled variable face directly, independent of Font Book installs.
    private static let fraunces: CTFontDescriptor? = {
        guard let url = Bundle.main.url(forResource:"Fraunces",withExtension:"ttf"),
              let faces = CTFontManagerCreateFontDescriptorsFromURL(url as CFURL) as? [CTFontDescriptor]
        else { return nil }
        return faces.first
    }()

    static func face(_ size:CGFloat, weight:Double = 600, opticalSize:Double? = nil) -> CTFont? {
        guard let fraunces else { return nil }
        let axes: [NSNumber:NSNumber] = [
            0x77676874: NSNumber(value:weight), // wght
            0x6f70737a: NSNumber(value:opticalSize ?? size), // opsz
            0x534f4654: 25, // SOFT
            0x574f4e4b: 1   // WONK
        ]
        let descriptor = CTFontDescriptorCreateCopyWithAttributes(
            fraunces,[kCTFontVariationAttribute:axes] as CFDictionary)
        return CTFontCreateWithFontDescriptor(descriptor,size,nil)
    }

    static func font(_ size:CGFloat, weight:Double = 600, opticalSize:Double? = nil) -> Font {
        guard let face = face(size,weight:weight,opticalSize:opticalSize) else {
            return .system(size:size,weight:.semibold,design:.serif)
        }
        return Font(face)
    }
}
