
/* desktop_fb_verify — runs the multi-window desktop compositor app
 * (tests/ui/desktop_fb.swift.macho) inside easyos; the app composites two
 * windows + menu bar + Dock through the window server and presents the scene
 * to /dev/fb0.  Then reads /dev/fb0 back and verifies the pixels. */
#include <stdint.h>
#include <stddef.h>
static long sc3(long n,long a,long b,long c){long r;__asm__ volatile("syscall":"=a"(r):"a"(n),"D"(a),"S"(b),"d"(c):"rcx","r11","memory");return r;}
static long sc4(long n,long a,long b,long c,long d){long r;register long r10 __asm__("r10")=d;__asm__ volatile("syscall":"=a"(r):"a"(n),"D"(a),"S"(b),"d"(c),"r"(r10):"rcx","r11","memory");return r;}
static long sc6(long n,long a,long b,long c,long d,long e,long f){long r;register long r10 __asm__("r10")=d;register long r8 __asm__("r8")=e;register long r9 __asm__("r9")=f;__asm__ volatile("syscall":"=a"(r):"a"(n),"D"(a),"S"(b),"d"(c),"r"(r10),"r"(r8),"r"(r9):"rcx","r11","memory");return r;}
static void puts_(const char*s){ long n=0; while(s[n]) n++; sc3(1, (long)1, (long)s, n); }
static void putn(long v){ char b[24]; int n=0; if(v<0){ b[n++]='-'; v=-v; } char t[24]; int m=0; if(v==0) t[m++]='0'; while(v>0){ t[m++]='0'+v%10; v/=10; } while(m>0) b[n++]=t[--m]; b[n++]='\n'; sc3(1,1,(long)b,n); }
void desktop_main(void){
  long pid = sc3(57 /*fork*/, 0, 0, 0);
  if (pid == 0) {
    static char *argv[] = { "/dw/darwulator-rt", "/dw/tests/desktop_fb.swift.macho", 0 };
    static char *envp[] = {
      "DARWULATOR_LIBDIRS=/dw/tests/swiftlibs:/dw/tests/foundation:/dw/tests/ui/libs",
      "TZ=UTC", "PATH=/usr/bin:/bin", 0
    };
    sc3(59 /*execve*/, (long)"/dw/darwulator-rt", (long)argv, (long)envp);
    puts_("desktop_fb_verify: exec failed\n");
    sc3(60, 127, 0, 0); for(;;){}
  }
  int status = 0;
  if (pid > 0) { sc4(61 /*wait4*/, pid, (long)&status, 0, 0); }
  puts_("desk_child_status="); putn(status);
  long fd = sc3(2, (long)"/dev/fb0", 2, 0);
  puts_("desk_open="); putn(fd);
  if (fd < 0) { sc3(60,1,0,0); for(;;){} }
  uint32_t var[40]; for (int i=0;i<40;i++) var[i]=0;
  sc3(16, fd, 0x4600, (long)var);
  uint32_t w = var[0], h = var[1];
  puts_("desk_geom="); putn(w); putn(h);
  uint32_t row[200];
  long got = sc6(17, fd, (long)row, 800, 66L*800, 0, 0);
  uint32_t c_red = got >= 800 ? row[20] : 0;
  got = sc6(17, fd, (long)row, 800, 96L*800, 0, 0);
  uint32_t c_blue = got >= 800 ? row[70] : 0;
  got = sc6(17, fd, (long)row, 800, 5L*800, 0, 0);
  uint32_t c_mb = got >= 800 ? row[5] : 0;
  got = sc6(17, fd, (long)row, 800, 125L*800, 0, 0);
  uint32_t c_dock = got >= 800 ? row[190] : 0;
  got = sc6(17, fd, (long)row, 800, 67L*800, 0, 0);
  uint32_t c_tb = got >= 800 ? row[100] : 0;
  uint32_t rr = (c_red >> 16) & 255, rg = (c_red >> 8) & 255, rb = c_red & 255;
  uint32_t br = (c_blue >> 16) & 255, bg = (c_blue >> 8) & 255, bb = c_blue & 255;
  uint32_t mr = (c_mb >> 16) & 255;
  uint32_t dr = (c_dock >> 16) & 255;
  uint32_t tr = (c_tb >> 16) & 255;
  puts_("desk_red="); putn(rr); putn(rg); putn(rb);
  puts_("desk_blue="); putn(br); putn(bg); putn(bb);
  puts_("desk_menubar_r="); putn(mr);
  puts_("desk_dock_r="); putn(dr);
  puts_("desk_titlebar_r="); putn(tr);
  if (status == 0 && w == 200 && h == 140 && rr > 200 && rg < 40 && rb < 40
      && br < 40 && bg < 40 && bb > 200 && mr > 200 && dr < 80 && tr > 200)
    puts_("DESKTOP_FB_PROBE_OK\n");
  else
    puts_("DESKTOP_FB_PROBE_FAIL\n");
  sc3(60,0,0,0); for(;;){}
}
__asm__(".global _start\n_start:\n and $~15, %rsp\n call desktop_main\n hlt\n");
