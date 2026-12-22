/* fb_verify — verify a 200x140 SwiftUI window rendered to /dev/fb0 by
 * darwulator (run inside easyos). First forks/execs darwulator-rt on the
 * SwiftUI fb test Mach-O, then reads /dev/fb0 back and checks pixels. */
#include <stdint.h>
#include <stddef.h>
static long sc3(long n,long a,long b,long c){long r;__asm__ volatile("syscall":"=a"(r):"a"(n),"D"(a),"S"(b),"d"(c):"rcx","r11","memory");return r;}
static long sc4(long n,long a,long b,long c,long d){long r;register long r10 __asm__("r10")=d;__asm__ volatile("syscall":"=a"(r):"a"(n),"D"(a),"S"(b),"d"(c),"r"(r10):"rcx","r11","memory");return r;}
static long sc6(long n,long a,long b,long c,long d,long e,long f){long r;register long r10 __asm__("r10")=d;register long r8 __asm__("r8")=e;register long r9 __asm__("r9")=f;__asm__ volatile("syscall":"=a"(r):"a"(n),"D"(a),"S"(b),"d"(c),"r"(r10),"r"(r8),"r"(r9):"rcx","r11","memory");return r;}
static void puts_(const char*s){ long n=0; while(s[n]) n++; sc3(1, (long)1, (long)s, n); }
static void putn(long v){ char b[24]; int n=0; if(v<0){ b[n++]='-'; v=-v; } char t[24]; int m=0; if(v==0) t[m++]='0'; while(v>0){ t[m++]='0'+v%10; v/=10; } while(m>0) b[n++]=t[--m]; b[n++]='\n'; sc3(1,1,(long)b,n); }
void fb_main(void){
  /* 1. run the SwiftUI app (renders to /dev/fb0 via CGFramebuffer) */
  long pid = sc3(57 /*fork*/, 0, 0, 0);
  if (pid == 0) {
    static char *argv[] = { "/dw/darwulator-rt", "/dw/tests/fb.swift.macho", 0 };
    static char *envp[] = {
      "DARWULATOR_LIBDIRS=/dw/tests/swiftlibs:/dw/tests/foundation:/dw/tests/ui/libs",
      "TZ=UTC",
      "PATH=/usr/bin:/bin",
      0
    };
    sc3(59 /*execve*/, (long)"/dw/darwulator-rt", (long)argv, (long)envp);
    puts_("fb_verify: exec failed\n");
    sc3(60, 127, 0, 0); for(;;){}
  }
  int status = 0;
  if (pid > 0) { sc4(61 /*wait4*/, pid, (long)&status, 0, 0); }
  puts_("probe_child_status="); putn(status);
  /* 2. probe /dev/fb0 */
  long fd = sc3(2, (long)"/dev/fb0", 2, 0);
  puts_("probe_open="); putn(fd);
  if (fd < 0) { sc3(60,1,0,0); for(;;){} }
  uint32_t var[40]; for (int i=0;i<40;i++) var[i]=0;
  sc3(16, fd, 0x4600, (long)var);
  uint32_t w = var[0], h = var[1];
  puts_("probe_geom="); putn(w); putn(h);
  uint32_t row[200];
  sc6(17, fd, (long)row, 800, 3*800, 0, 0);
  uint32_t p = row[3];
  puts_("probe_bg="); putn((p>>16)&255); putn((p>>8)&255); putn(p&255);
  int red=0, green=0, dark=0, bright=0;
  for (int y=0; y<(int)h && y<140; y++) {
    long got = sc6(17, fd, (long)row, 800, (long)y*800, 0, 0);
    if (got < 800) continue;
    for (int x=0; x<200; x++) {
      uint32_t c = row[x];
      uint32_t r=(c>>16)&255, g=(c>>8)&255, b=c&255;
      if (r>200 && g<60 && b<60) red++;
      if (g>200 && r<60 && b<60) green++;
      if (r<40 && g<40 && b<40) dark++;
      if (r>200 && g>200 && b>200) bright++;
    }
  }
  puts_("probe_red="); putn(red); puts_("probe_green="); putn(green);
  puts_("probe_dark="); putn(dark); puts_("probe_bright="); putn(bright);
  if (red > 100 && green > 100 && bright > 20) puts_("FB_PROBE_OK\n"); else puts_("FB_PROBE_FAIL\n");
  sc3(60,0,0,0); for(;;){}
}
__asm__(".global _start\n_start:\n and $~15, %rsp\n call fb_main\n hlt\n");
