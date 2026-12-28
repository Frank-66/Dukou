import Foundation
import DukouCore
let anchor = (1...8).map { WeChatMessageMark(hash: String($0),height: 90) }
let old = WeChatForwardInterruption(chat:"A", exported:600, newest:anchor, batches:(1...6).map(String.init), counts:[100,100,100,100,100,99])
let fixed = WeChatForwardRange(value:1000)
for s in ["0", "-1", "", "1001","5.2","1a",String(repeating:"9", count:40)] {
    precondition(fixed.position(s) == nil)
}
precondition(fixed.position("６５１") == 651)
precondition(fixed.position("001") == 1)
precondition(fixed.resumeRecord(chat:"A", at:601, saved:old) == old)
precondition(fixed.resumeRecord(chat:"A", at:1, saved:old) == nil)
precondition(fixed.resumeRecord(chat:"B", at:601, saved:old)!.newest.isEmpty)
for start in [2,3,8,9,20,399,500,599,600,602,651,701,999,1000] {
    var record = fixed.resumeRecord(chat:"A", at:start, saved:old)!
    precondition(record.exported == start-1 && record.newest == anchor && record.batches.isEmpty && record.counts.isEmpty)
    var reached = [Int]()
    while let limit = fixed.nextBatch(after:record.exported) {
        precondition((1...100).contains(limit))
        reached.append(contentsOf: (record.exported+1)...(record.exported+limit))
        record.exported += limit
    }
    precondition(reached == Array(start...1000))
}
print("OK: invalid entry, changed chat, default carry-over, manual start and fixed end")
for arrivals in [0,1,10,500] {
    for start in [2,3,4,8,9,10,20,99,100,101,599,600,601,602,651,699,701,999,1000] {
        let skipped = start - 1
        var search = WeChatResumeSearch(window:anchor)
        for i in 0..<arrivals { search.add(.init(hash:"extra\(i)",height:50)) }
        for mark in anchor { search.add(mark) }
        let found = try search.arrivals()
        precondition(found == arrivals)
        let current = arrivals + max(anchor.count,skipped) - 1
        let offset = WeChatResumeSearch.boundaryOffset(ordinal:current,arrivals:found!,skipped:skipped,windowSize:anchor.count)!
        let viewport = (0..<11).map { i in WeChatViewportRow(text:String(current+2-i),y:Double(i)*80,height:80) }
        let tracked = WeChatViewport(rows:viewport,anchorIndex:2,anchorOrdinal:offset)
        precondition(Int(viewport[tracked.index(of:1)!].text) == arrivals + start - 1)
        precondition(tracked.index(of:0)! == tracked.index(of:1)! + 1)
    }
}
precondition(WeChatResumeSearch.boundaryOffset(ordinal:610,arrivals:2,skipped:600,windowSize:8) == nil)
print("OK: 76 positions with 0, 1, 10 or 500 arrivals re-bound to the correct row")
typealias End = WeChatHistoryEnd
let all = WeChatForwardRange(unit:.oldest,value:0)
let again = try JSONDecoder().decode(WeChatForwardRange.self, from:JSONEncoder().encode(all))
precondition(again == all && again.estimatedSeconds == nil && all.isValid)
precondition(!End.isCandidate(firstRowShown:true,prefix:[.older]))
precondition(!End.isCandidate(firstRowShown:true,prefix:[.unavailable,.separator]))
precondition(!End.isCandidate(firstRowShown:false,prefix:[]))
precondition(End.isCandidate(firstRowShown:true,prefix:[.separator]))
var check = End()
for pair in [(true,true),(true,true),(false,true),(true,true),(true,false),(true,true),(true,true)] {
    precondition(!check.observe(samePage:pair.0,atTop:pair.1))
}
precondition(check.observe(samePage:true,atTop:true))
let totals = [1,2,20,99,100,101,199,200,201,599,600,601,699,700,701,2950,3001,99999,100001]
for total in totals {
    for start in [1,2,601,651] where start <= total {
        var progress = start - 1
        var sizes: [Int] = []
        while let requested = all.nextBatch(after:progress) {
            precondition(requested == 100 && progress <= total)
            if progress == total {
                precondition(End.finishedAfterBatch(firstOrdinal:requested-1,next:requested))
                break
            }
            let size = End.tailSize(firstOrdinal:total-progress-1,requested:requested) ?? requested
            precondition(size > 0 && size <= 100)
            progress += size
            sizes.append(size)
            if size < requested { break }
        }
        precondition(progress == total && sizes.reduce(0,+) == total-start+1)
        precondition(sizes.last == (total-start)%100+1)
    }
}
print("OK: changing history, exact boundaries and final partial batches across 19 synthetic lengths")

// Exercise the packaged library with disposable, synthetic WeChat-style ZIPs.
func testSegment() throws {
    let fm = FileManager.default
    let root = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let inbox = Inbox(root: root.appendingPathComponent("Inbox"))
    defer { try? fm.removeItem(at: root) }
    try inbox.prepareDirectories()
    func tar(_ args: [String]) throws {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/tar")
        process.arguments = args
        try process.run()
        process.waitUntilExit()
        precondition(process.terminationStatus == 0)
    }
    func batch(_ positions: ClosedRange<Int>) throws -> ReadyBatch {
        let input = root.appendingPathComponent(UUID().uuidString)
        try fm.createDirectory(at: input, withIntermediateDirectories: true)
        let body = positions.reversed().map { n in
            let time = String(format:"%02d:%02d",(1200-n)/60,(1200-n)%60)
            return "·\(n%2 == 0 ? "甲" : "乙")\n2026年9月8日 \(time)\nTESTMSG\(1000+n)"
        }.joined(separator:"\n\n") + "\n"
        try body.write(to:input.appendingPathComponent("聊天记录.txt"),atomically:true,encoding:.utf8)
        let stage = try BatchStaging.create(in:inbox)
        let id = UUID(), name = "聊天记录.zip"
        let src = try stage.destination(for:id,displayName:name)
        try tar(["--format=zip","-cf",src.path,"-C",input.path,"聊天记录.txt"])
        let data = try Data(contentsOf:src)
        let item = ManifestItem(id:id,displayName:name,relativePath:stage.relativePath(for:id,displayName:name),
                                contentType:"public.zip-archive",byteCount:Int64(data.count),itemIndex:0,attachmentIndex:0,loadStrategy:.fileURL)
        let ready = try stage.commit(manifest:BatchManifest(batchID:stage.batchID,createdAt:Date(),items:[item]),diagnostics:nil,intent:nil,in:inbox)
        return InboxReader(inbox:inbox).batch(at:ready)!
    }
    var record = fixed.resumeRecord(chat:"A",at:651,saved:old)!
    let reader = InboxReader(inbox: inbox)
    while let n = fixed.nextBatch(after: record.exported) {
        let zip = try batch((record.exported+1)...(record.exported+n))
        record.batches.append(zip.directory.lastPathComponent)
        record.counts.append(n)
        record.exported += n
        if record.exported == 750 {
            let restored = try JSONDecoder().decode(WeChatForwardInterruption.self,from:JSONEncoder().encode(record))
            record = fixed.resumeRecord(chat:"A",at:751,saved:restored)!
            precondition(record.batches.count == 1)
        }
    }
    let batches = record.batches.reversed().map { reader.batch(at: inbox.ready.appendingPathComponent($0))! }
    precondition(record.counts == [100,100,100,50])
    let prepared = try WeChatExportArchive.prepare(batches,chat:"本地测试",fallbackCounts:Array(record.counts.reversed()),
                         mergeArchives:false,htmlPreview:true,markdown:true,in:inbox)
    let item = reader.batch(at:prepared[0])!.items[0]
    try tar(["-xf",item.url.path,"-C",root.path])
    let note = try String(contentsOf:root.appendingPathComponent("聊天记录.md"),encoding:.utf8)
    let ids = note.components(separatedBy:"TESTMSG").dropFirst().map { String($0.prefix(4)) }
    precondition(ids == (1651...2000).reversed().map(String.init) && note.contains("messages: 350"))
    print("OK: cursor 601 edited to 651, interrupted, resumed at 751, merged 4 ZIPs. Reopened Markdown: exactly 350 unique positions 1000...651.")
}
try testSegment()

// A portable release must not depend on an absolute path from the build Mac.
let expectedInbox = FileManager.default.homeDirectoryForCurrentUser
    .appendingPathComponent("Library/Application Support/DukouLocal/Inbox", isDirectory: true)
let appInbox = try Inbox.resolve()
let extensionInbox = try Inbox.resolve(info: ["DKShareAction": "shelf"])
precondition(appInbox == extensionInbox && extensionInbox.root.path == expectedInbox.path)
let generated = try Inbox.resolve(info: ["DKInboxPath": "/tmp/DukouLocalTest/Relay"])
precondition(generated.root.path == "/tmp/DukouLocalTest/Relay")
print("OK: built-in extensions share the runtime account's inbox, direct shares retain their own relay")
