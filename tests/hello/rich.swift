struct Point { var x: Int; var y: Int }
enum Color: String { case red, green, blue }
class Box<T> { var value: T; init(_ v: T) { value = v } }

func fib(_ n: Int) -> Int { return n < 2 ? n : fib(n - 1) + fib(n - 2) }

let p = Point(x: 3, y: 4)
let c = Color.green
let b = Box([1, 2, 3, 4])
let opt: Int? = 41
let arr = [1.5, 2.5, 3.5]
var dict = ["a": 1, "b": 2]
dict["c"] = 3
print("hello", "swift", 42, true, 3.25)
print("sum=\(p.x + p.y) color=\(c.rawValue) arr=\(b.value.count) opt=\(opt.map { $0 + 1 } ?? 0)")
print("fib=\(fib(10)) arr=\(arr) dict=\(dict.keys.sorted())")
print(p, c, opt as Any, arr.map { Int($0) })
let s = String(repeating: "ab", count: 3)
print(s.uppercased(), s.count, s.hasPrefix("aba"))
let message = "Hello, World"
print(message.lowercased(), message.split(separator: ","))
