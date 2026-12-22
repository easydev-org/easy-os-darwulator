/* input_fb_verify — runs the interactive SwiftUI fb app (input_fb.swift.macho)
 * which reads /dev/input/event1 and presents to /dev/fb0; then probes the
 * framebuffer geometry and pixel statistics. */
#include <stdint.h>
#include <stddef.h>
static long sc3(long n,long a,long b,long c){long r;__asm__ volatile("syscall":"=a"(r):"a"(n),"D"(a),"S"(b),"d"(c):"rcx","r11","memory");return r;}
static long sc4(long n,long a,long b,long c,long d){long r;register long r10 __asm__("r10")=d;__asm__ volatile("syscall":"=a"(r):"a"(n),"D"(a),"S"(b),"d"(c),"r"(r10):"rcx","r11","memory");return r;}
static long sc6(long n,long a,long b,long c,long d,long e,long f){long r;register long r10 __asm__("r10")=d;register long r8 __asm__("r8")=e;register long r9 __asm__("r9")=f;__asm__ volatile("syscall":"=a"(r):"a"(n),"D"(a),"S"(b),"d"(c),"r"(r10),"r"(r8),"r"(r9):"rcx","r11","memory");return r;}
static void puts_(const char*s){ long n=0; while(s[n]) n++; sc3(1, (long)1, (long)s, n); }
static void putn(long v){ char b[24]; int n=0; if(v<0){ b[n++]='-'; v=-v; } char t[24]; int m=0; if(v==0) t[m++]='0'; while(v>0){ t[m++]='0'+v%10; v/=10; } while(m>0) b[n++]=t[--m]; b[n++]='\n'; sc3(1,1,(long)b,n); }
void fb_main(void){
  long pid = sc3(57, 0, 0, 0);
  if (pid == 0) {
    static char *argv[] = { "/dw/darwulator-rt", "/dw/tests/input_fb.swift.macho", 0 };
    static char *envp[] = {
      "DARWULATOR_LIBDIRS=/dw/tests/swiftlibs:/dw/tests/foundation:/dw/tests/ui/libs",
      "TZ=UTC", "PATH=/usr/bin:/bin", 0
    };
    sc3(59, (long)"/dw/darwulator-rt", (long)argv, (long)envp);
    puts_("input_fb_verify: exec failed\n");
    sc3(60, 127, 0, 0); for(;;){}
  }
  int status = 0;
  if (pid > 0) { sc4(61, pid, (long)&status, 0, 0); }
  puts_("probe_child_status="); putn(status);
  long fd = sc3(2, (long)"/dev/fb0", 2, 0);
  uint32_t var[40]; for (int i=0;i<40;i++) var[i]=0;
  sc3(16, fd, 0x4600, (long)var);
  puts_("probe_geom="); putn(var[0]); putn(var[1]);
  uint32_t row[128];
  int bright=0, bg=0;
  for (int y=0; y<(int)var[1] && y<80; y++) {
    long got = sc6(17, fd, (long)row, 120*4, (long)y*120*4, 0, 0);
    if (got < 120*4) continue;
    for (int x=0; x<120; x++) {
      uint32_t c = row[x];
      uint32_t r=(c>>16)&255, g=(c>>8)&255, b=c&255;
      if (r>180 && g>180 && b>180) bright++;
      if (r<40 && g>30 && g<80 && b>80) bg++;
    }
  }
  puts_("probe_bright="); putn(bright); puts_("probe_bg="); putn(bg);
  if (status == 0 && var[0] == 120 && var[1] == 80 && bright > 20 && bg > 1000) puts_("INPUT_FB_PROBE_OK\n");
  else puts_("INPUT_FB_PROBE_FAIL\n");
  sc3(60, 0, 0, 0); for(;;){}
}
__asm__(".global _start\n_start:\n and $~15, %rsp\n call fb_main\n hlt\n");
