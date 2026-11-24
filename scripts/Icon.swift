import AppKit
let dest=CommandLine.arguments[1]
let image=NSImage(size:NSSize(width:1024,height:1024));image.lockFocus()
NSColor(calibratedWhite:0.045,alpha:1).setFill();NSBezierPath(rect:NSRect(x:0,y:0,width:1024,height:1024)).fill()
let frame=NSBezierPath(roundedRect:NSRect(x:70,y:180,width:884,height:650),xRadius:64,yRadius:64);NSColor(calibratedWhite:0.12,alpha:1).setFill();frame.fill();NSColor(calibratedWhite:0.4,alpha:1).setStroke();frame.lineWidth=8;frame.stroke()
let colors:[NSColor]=[.systemRed,.systemPurple,.systemTeal]
for row in 0..<3 {let y=CGFloat(310+row*170);let line=NSBezierPath();line.move(to:NSPoint(x:120,y:y));line.line(to:NSPoint(x:900,y:y));NSColor.gray.setStroke();line.lineWidth=5;line.stroke();for col in 0..<3 {let r=NSRect(x:CGFloat(200+col*245),y:y-48,width:96,height:96);let b=NSBezierPath(roundedRect:r,xRadius:22,yRadius:22);NSColor.black.setFill();b.fill();colors[(col+row)%3].setStroke();b.lineWidth=9;b.stroke()}}
let attrs:[NSAttributedString.Key:Any]=[.font:NSFont.systemFont(ofSize:64,weight:.semibold),.foregroundColor:NSColor.white]
("CORTEXPAD" as NSString).draw(at:NSPoint(x:280,y:65),withAttributes:attrs);image.unlockFocus()
let bitmap=NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:1024,pixelsHigh:1024,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
NSGraphicsContext.saveGraphicsState();NSGraphicsContext.current=NSGraphicsContext(bitmapImageRep:bitmap);image.draw(in:NSRect(x:0,y:0,width:1024,height:1024));NSGraphicsContext.restoreGraphicsState()
try bitmap.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:dest))
