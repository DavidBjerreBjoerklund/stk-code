import AppKit
let root = "TV.xcassets", brand = root+"/AppIcon.brandassets"
let logo = NSImage(contentsOfFile:CommandLine.arguments[1])!
func manifest(_ path:String,_ extra:[String:Any]=[:]) {
 try! FileManager.default.createDirectory(atPath:path,withIntermediateDirectories:true)
 var json=extra
 json["info"]=["version":1,"author":"xcode"] as [String:Any]
 try! JSONSerialization.data(withJSONObject:json).write(to:URL(fileURLWithPath:path+"/Contents.json"))
}
manifest(root)
var assets=[[String:String]]()
for (name,w,h,role) in [("Small",400,240,"primary-app-icon"),("Large",1280,768,"primary-app-icon"),("Shelf",1920,720,"top-shelf-image"),("Wide",2320,720,"top-shelf-image-wide")] {
 let stack=role=="primary-app-icon"
 let filename=name+(stack ? ".imagestack":".imageset"), path=brand+"/"+filename
 assets.append(["filename":filename,"idiom":"tv","size":"\(w)x\(h)","role":role])
 let layers=stack ? ["Logo","Base"]:["Banner"]
 if stack {manifest(path,["layers":layers.map{["filename":$0+".imagestacklayer"]}])}
 for layer in layers {
 let dir=stack ? path+"/"+layer+".imagestacklayer/Content.imageset":path
 if stack {manifest(path+"/"+layer+".imagestacklayer")}
 let scales=name=="Large" ? [1]:[1,2]
 manifest(dir,["images":scales.map{["idiom":"tv","filename":"\($0).png","scale":"\($0)x"]}])
 for n in scales {
 let W=w*n,H=h*n
 let rep=NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:W,pixelsHigh:H,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
 NSGraphicsContext.saveGraphicsState()
 NSGraphicsContext.current=NSGraphicsContext(bitmapImageRep:rep)
 let rect=NSMakeRect(0,0,CGFloat(W),CGFloat(H))
 if layer != "Logo" { NSGradient(starting:NSColor(srgbRed:0.03,green:0.14,blue:0.4,alpha:1),ending:NSColor(srgbRed:0.18,green:0.72,blue:1,alpha:1))!.draw(in:rect,angle:90) }
 if layer != "Base" {logo.draw(in:rect.insetBy(dx:(rect.width-rect.height*0.94)/2,dy:rect.height*0.03))}
 NSGraphicsContext.restoreGraphicsState()
 try! rep.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:dir+"/\(n).png"))
 }
 }
}
manifest(brand,["assets":assets])
