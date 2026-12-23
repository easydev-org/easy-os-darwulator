import Combine
func f() {
    let s = PassthroughSubject<Int, Never>()
    _ = s.map { $0 + 1 }.filter { $0 > 0 }.sink { _ in }
}
