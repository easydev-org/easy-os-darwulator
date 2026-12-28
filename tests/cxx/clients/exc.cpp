#include <cstdio>
#include <stdexcept>
#include <string>
static int f(int x) { if (x < 0) throw std::runtime_error("neg"); return x * 2; }
int main() {
    int ok = 0, caught = 0;
    try { ok = f(21); } catch (...) { caught = -1; }
    try { f(-1); } catch (const std::runtime_error& e) { caught = 1; printf("caught=%s\n", e.what()); }
    catch (...) { caught = 2; }
    std::string s;
    try { s = std::string("x").substr(5); } catch (const std::out_of_range& e) { printf("oor=%s\n", e.what()); }
    printf("exc ok=%d caught=%d\n", ok, caught);
    return 0;
}
