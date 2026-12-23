import Foundation
import Combine
import OSLog
import UniformTypeIdentifiers
import UserNotifications
import SwiftUI

final class BoxModel: ObservableObject {
    @Published var count: Int = 0
    var objectWillChangeFired = 0
}

final class TestSubscriber: Subscriber {
    typealias Input = Int
    typealias Failure = Never
    var values: [Int] = []
    var finished = false
    var subscription: Subscription? = nil
    func receive(subscription: Subscription) { self.subscription = subscription; subscription.request(.unlimited) }
    func receive(_ input: Int) -> Subscribers.Demand { values.append(input); return .unlimited }
    func receive(completion: Subscribers.Completion<Never>) { if case .finished = completion { finished = true } }
}

final class TestError: Error {}

final class UNSpion: NSObject, UNUserNotificationCenterDelegate {
    var presented: [String] = []
    var responded: [String] = []
    var options = 1
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (Int) -> Void) {
        presented.append(notification.request.identifier)
        completionHandler(options)
    }
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        responded.append(response.actionIdentifier + ":" + response.notification.request.identifier)
        completionHandler()
    }
}

final class UTISpy: NSObject, NSXMLParserDelegate {
    var elements: [String] = []
    func parser(_ parser: NSXMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String: String]) {
        elements.append(elementName)
    }
}

@main
struct P22BApp {
    static func main() {
        // ---- Combine: subjects, operators, sink/assign, @Published ----
        let subject = PassthroughSubject<Int, Never>()
        var got: [Int] = []
        var completed = false
        let c1 = subject.map { $0 * 2 }.filter { $0 > 4 }.sink(receiveCompletion: { _ in completed = true }, receiveValue: { got.append($0) })
        subject.send(1); subject.send(2); subject.send(3); subject.send(4)
        subject.send(completion: .finished)
        _ = c1
        print("subject=mapped=\(got) completed=\(completed) subs=\(subject.subscriberCount())")

        let cvs = CurrentValueSubject<String, Never>("init")
        var cur: [String] = []
        let c2 = cvs.sink { v in cur.append(v) }
        cvs.send("next"); cvs.send("last")
        _ = c2
        print("currentvalue=values=\(cur) value=\(cvs.value)")

        let sub = TestSubscriber()
        let seq = SequencePublisher([1, 2, 3, 4, 5])
        seq.receive(subscriber: sub)
        let sub2 = TestSubscriber()
        SequencePublisher([1, 2, 3, 4, 5]).compactMap { $0 % 2 == 0 ? $0 * 10 : nil }.receive(subscriber: sub2)
        let sub3 = TestSubscriber()
        SequencePublisher([1, 2, 3, 4, 5]).prefix(2).receive(subscriber: sub3)
        let sub4 = TestSubscriber()
        SequencePublisher([1, 1, 2, 2, 3]).removeDuplicates().receive(subscriber: sub4)
        let sub5 = TestSubscriber()
        SequencePublisher([1, 2, 3]).scan(0, +).receive(subscriber: sub5)
        let sub6 = TestSubscriber()
        SequencePublisher([1, 2, 3]).count().receive(subscriber: sub6)
        print("seq=raw=\(sub.values) finished=\(sub.finished) compact=\(sub2.values) prefix=\(sub3.values) dedup=\(sub4.values) scan=\(sub5.values) count=\(sub6.values)")

        let just = Just(41)
        var jv = 0
        let c3 = just.map { $0 + 1 }.sink { v in jv = v }
        _ = c3
        let err: AnyPublisher<Int, TestError> = Fail(error: TestError()).eraseToAnyPublisher()
        var recovered = -1
        let c4 = err.replaceError(with: 7).sink { v in recovered = v }
        _ = c4
        var merged: [Int] = []
        let c5 = SequencePublisher([1, 2]).merge(with: SequencePublisher([3, 4])).sink { v in merged.append(v) }
        _ = c5
        var zipped: [String] = []
        let c6 = SequencePublisher([1, 2]).zip(SequencePublisher(["a", "b"])).sink { v in zipped.append("\(v.0)\(v.1)") }
        _ = c6
        var combined: [String] = []
        let pa = PassthroughSubject<Int, Never>()
        let pb = PassthroughSubject<String, Never>()
        let c7 = pa.combineLatest(pb).sink { v in combined.append("\(v.0)\(v.1)") }
        pa.send(1); pb.send("x"); pa.send(2); pb.send("y")
        _ = c7
        var fut = -1
        let c8 = Future<Int, Never> { promise in promise(.success(99)) }.sink { v in fut = v }
        _ = c8
        var def = -1
        let c9 = Deferred { Just(55) }.sink { v in def = v }
        _ = c9
        print("concrete=just=\(jv) fail=\(recovered) merge=\(merged) zip=\(zipped) comb=\(combined) future=\(fut) deferred=\(def)")

        // AnyCancellable cancel stops delivery
        let ps = PassthroughSubject<Int, Never>()
        var cancelGot: [Int] = []
        let canc = ps.sink { v in cancelGot.append(v) }
        ps.send(1)
        canc.cancel()
        ps.send(2)
        var stored = Set<AnyCancellable>()
        let c10 = Just(5).sink { _ in }
        c10.store(in: &stored)
        print("cancel=got=\(cancelGot) stored=\(stored.count)")

        // @Published + ObservableObject
        let model = BoxModel()
        var observed: [Int] = []
        let c11 = model.$count.sink { v in observed.append(v) }
        model.count = 1
        model.count = 2
        _ = c11
        var wc = 0
        let c12 = model.objectWillChange.sink { _ in wc += 1 }
        model.count = 3
        _ = c12
        print("published=observed=\(observed) final=\(model.count) willChange=\(wc)")

        // ---- OSLog ----
        OSLogStore.shared.clear()
        let logger = Logger(subsystem: "com.example.app", category: "network")
        logger.info("connected to \("host", privacy: .public) port \(8080, privacy: .public)")
        logger.debug("secret \("token", privacy: .private)")
        logger.error("failed \("boom", privacy: .public)")
        let entries = OSLogStore.shared.entries(for: logger.log)
        print("oslog=count=\(entries.count) info=\(entries[0].message) private=\(entries[1].message) error=\(entries[2].message) type=\(entries[2].type.rawValue)")
        let dflt = Logger()
        dflt.notice("plain \("x", privacy: .public)")
        print("oslog2=cat=\(dflt.category) total=\(OSLogStore.shared.count())")

        // ---- UniformTypeIdentifiers ----
        let png = UTType(filenameExtension: "png")
        let swift = UTType(filenameExtension: "swift")
        let jpg = UTType(filenameExtension: "jpg")
        let unknown = UTType(filenameExtension: "zzzunknown")
        let custom = UTType(identifier: "com.example.custom")
        print("uti=png=\(png?.identifier ?? "") img=\(png?.conforms(to: .image) ?? false) text=\(png?.conforms(to: .text) ?? false) swift=\(swift?.identifier ?? "") src=\(swift?.conforms(to: .sourceCode) ?? false) jpg=\(jpg?.identifier ?? "") ext=\(jpg?.preferredFilenameExtension ?? "") mime=\(png?.preferredMIMEType ?? "") unknown=\(unknown == nil) custom=\(custom.isDeclared) dflt=\(custom.conforms(to: .item))")
        let fromMime = UTType(mimeType: "application/json")
        let folder = UTType(filenameExtension: "app")
        print("uti2=mime=\(fromMime?.identifier ?? "") json=\(fromMime?.conforms(to: .text) ?? false) app=\(folder?.identifier ?? "") bundle=\(folder?.conforms(to: .directory) ?? false) zip=\(UTType.zip.conforms(to: .archive)) pdf=\(UTType.pdf.conforms(to: .compositeContent))")

        // ---- UserNotifications ----
        let center = UNUserNotificationCenter.current()
        center.resetForTests()
        let spy: UNSpion = UNSpion()!
        center.delegate = spy
        var authOK = false
        center.requestAuthorization(options: [.alert, .sound, .badge]) { ok, _ in authOK = ok }
        let content = UNMutableNotificationContent()
        content.title = "Build"
        content.body = "finished"
        content.sound = .default
        content.userInfo = ["id": 7]
        let trigger = UNTimeIntervalNotificationTrigger.trigger(withTimeInterval: 1.5, repeats: false)
        let req = UNNotificationRequest.request(withIdentifier: "build-1", content: content, trigger: trigger)
        center.add(req)
        var pendingCount = 0
        center.getPendingNotificationRequests { pendingCount = $0.count }
        let delivered = center.deliver(identifier: "build-1")
        var deliveredCount = 0
        center.getDeliveredNotifications { deliveredCount = $0.count }
        if let note = delivered { center.respond(to: note) }
        let cat = UNNotificationCategory.category(withIdentifier: "build-cat", actions: [UNNotificationAction.action(withIdentifier: "retry", title: "Retry")])
        center.setNotificationCategories([cat])
        var catCount = 0
        center.getNotificationCategories { catCount = $0.count }
        print("notif=auth=\(authOK) status=\(center.authorizationStatus.rawValue) pending=\(pendingCount) delivered=\(deliveredCount) presented=\(spy.presented) responded=\(spy.responded) cats=\(catCount) actions=\(center.categories.first?.actions.count ?? 0) title=\(delivered?.request.content.title ?? "")")

        // notification suppressed when delegate returns 0
        let c2n = UNMutableNotificationContent()
        c2n.title = "Silent"
        center.add(UNNotificationRequest.request(withIdentifier: "silent-1", content: c2n, trigger: nil))
        spy.options = 0
        let silent = center.deliver(identifier: "silent-1")
        print("notif2=suppressed=\(silent == nil) presented=\(spy.presented.count)")

        // ---- SwiftUI onReceive with a Combine publisher ----
        let r = _SwiftUIRenderer(width: 100, height: 60)
        let pub = Just("hi")
        var received = ""
        let view = Text("Base").onReceive(pub) { v in received = v }
        _ = r.render(view)
        print("swiftui=onReceive=\(received) texts=\(r.stats.texts.joined(separator: ","))")
        print("P22B_TEST_DONE")
    }
}
