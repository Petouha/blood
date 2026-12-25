#include <sys/syscall.h>
#include <unistd.h>
#include <fcntl.h>
#include <time.h>
static void nap(void){ struct timespec t={0,300000000}; nanosleep(&t,0); }
int unlink(const char *p){ nap(); return syscall(SYS_unlink,p); }
int unlinkat(int d,const char *p,int f){ nap(); return syscall(SYS_unlinkat,d,p,f); }
