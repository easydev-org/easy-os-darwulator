// P24 assertion diagnostics fixture: triggers a Swift runtime trap that must
// print "Fatal error: Index out of range" + file:line before aborting.
import Foundation

@main
struct P24Assert {
    static func main() {
        let a = [1, 2, 3]
        let i = 5
        print("before")
        print(a[i])
    }
}
