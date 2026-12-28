#include <cstdio>
#include <string>
#include <vector>
#include <map>
#include <set>
#include <algorithm>
#include <memory>
int main() {
    std::vector<int> v{3,1,2}; std::sort(v.begin(), v.end());
    std::string s = "hello world";
    std::map<std::string,int> m; m["a"]=1; m["b"]=2;
    std::set<int> st{5,4,6};
    auto p = std::make_shared<std::string>("shared");
    printf("basic v=%d,%d,%d s=%s n=%zu m=%d st=%d p=%s\n", v[0],v[1],v[2], s.c_str(), s.size(), m["b"], *st.begin(), p->c_str());
    return 0;
}
