import AppKit
@MainActor final class ShareSession:NSObject,NSSharingServicePickerDelegate,NSSharingServiceDelegate {
 private var completion:CheckedContinuation<[String:Any],Error>?,picker:NSSharingServicePicker?
 func present(_ items:[URL],from view:NSView)async throws->[String:Any]{
  try await withCheckedThrowingContinuation{c in completion=c;let p=NSSharingServicePicker(items:items);picker=p;p.delegate=self;p.show(relativeTo:NSRect(x:view.bounds.midX,y:view.bounds.midY,width:1,height:1),of:view,preferredEdge:.minY)}
 }
 func sharingServicePicker(_ sharingServicePicker:NSSharingServicePicker,delegateFor sharingService:NSSharingService)->NSSharingServiceDelegate?{self}
 func sharingServicePicker(_ sharingServicePicker:NSSharingServicePicker,didChoose service:NSSharingService?){if service==nil{finish(.success(["cancelled":true]))}}
 func sharingService(_ sharingService:NSSharingService,didShareItems items:[Any]){finish(.success(["exported":true]))}
 func sharingService(_ sharingService:NSSharingService,didFailToShareItems items:[Any],error:Error){finish(.failure(error))}
 private func finish(_ result:Result<[String:Any],Error>){let c=completion;completion=nil;picker=nil;c?.resume(with:result)}
}
