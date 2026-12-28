#include <cstdio>
#include <thread>
#include <mutex>
#include <atomic>
#include <vector>
#include <future>
int main() {
    std::atomic<int> total{0};
    std::mutex m;
    std::vector<std::thread> ts;
    for (int i = 0; i < 4; i++) ts.emplace_back([&, i]{ std::lock_guard<std::mutex> l(m); total += i; });
    for (auto& t : ts) t.join();
    auto f = std::async(std::launch::async, []{ return 7; });
    printf("thread total=%d fut=%d\n", total.load(), f.get());
    return 0;
}
