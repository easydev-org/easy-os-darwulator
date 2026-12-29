// Minimal guest executable launched by LSOpenCFURLRef: writes a marker file.
#include <stdio.h>
#include <stdlib.h>
int main(void) {
    const char *m = getenv("DW_LAUNCH_MARKER");
    if (!m) m = "/tmp/dw_launch_ran.txt";
    FILE *f = fopen(m, "wb");
    if (f) { fputs("launched", f); fclose(f); }
    return 0;
}
