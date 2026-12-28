#include <cstdio>
#include <string>
thread_local int tls = 5;
thread_local std::string ts = "main";
int main() {
    printf("tls=%d ts=%s\n", tls, ts.c_str());
    tls = 9; ts = "changed";
    printf("tls2=%d ts2=%s\n", tls, ts.c_str());
    return 0;
}
