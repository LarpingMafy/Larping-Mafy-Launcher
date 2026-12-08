/* Native, dependency-free Windows GUI bootstrap. The launcher script lives beside it. */
typedef unsigned long DWORD; typedef int BOOL; typedef unsigned short WCHAR; typedef void *HANDLE; typedef const WCHAR *LPCWSTR; typedef WCHAR *LPWSTR;
typedef struct { DWORD cb; LPWSTR lpReserved,lpDesktop,lpTitle; DWORD dwX,dwY,dwXSize,dwYSize,dwXCountChars,dwYCountChars,dwFillAttribute,dwFlags; unsigned short wShowWindow,cbReserved2; unsigned char *lpReserved2; HANDLE hStdInput,hStdOutput,hStdError;} STARTUPINFO;
typedef struct {HANDLE hProcess,hThread;DWORD dwProcessId,dwThreadId;} PROCESSINFO;
__declspec(dllimport) DWORD __stdcall GetModuleFileNameW(HANDLE,LPWSTR,DWORD);
__declspec(dllimport) unsigned int __stdcall GetSystemDirectoryW(LPWSTR,unsigned int);
__declspec(dllimport) DWORD __stdcall WaitForSingleObject(HANDLE,DWORD);
__declspec(dllimport) BOOL __stdcall GetExitCodeProcess(HANDLE,DWORD*);
__declspec(dllimport) BOOL __stdcall CreateProcessW(LPCWSTR,LPWSTR,void*,void*,BOOL,DWORD,void*,LPCWSTR,STARTUPINFO*,PROCESSINFO*);
__declspec(dllimport) BOOL __stdcall CloseHandle(HANDLE);
__declspec(dllimport) void __stdcall ExitProcess(DWORD);
__declspec(dllimport) int __stdcall MessageBoxW(HANDLE,LPCWSTR,LPCWSTR,unsigned int);
static WCHAR path[32768],cmd[32768],ps[1024]; static STARTUPINFO si; static PROCESSINFO pi;
static unsigned int len(const WCHAR *s){unsigned int n=0;while(s[n])n++;return n;}
static void append(const WCHAR *s){unsigned int n=len(cmd),i=0;while(s[i]&&n<32766)cmd[n++]=s[i++];cmd[n]=0;}
void entry(void){DWORD n=GetModuleFileNameW(0,path,32768);if(!n||n>32000)ExitProcess(1);while(n&&path[n-1]!=L'\\')n--;if(!n)ExitProcess(1);path[n-1]=0;
 unsigned int k=GetSystemDirectoryW(ps,900);if(!k||k>900)ExitProcess(1);
 const WCHAR *tail=L"\\WindowsPowerShell\\v1.0\\powershell.exe";for(unsigned int j=0;tail[j];j++)ps[k++]=tail[j];ps[k]=0;
 append(L"\"");append(ps);append(L"\" -NoProfile -STA -ExecutionPolicy Bypass -WindowStyle Hidden -File \"");append(path);append(L"\\launcher\\Launcher.ps1\"");
 si.cb=sizeof(si);si.dwFlags=1;si.wShowWindow=0;
 if(!CreateProcessW(ps,cmd,0,0,0,0x08000000,0,path,&si,&pi)){MessageBoxW(0,L"Could not start Windows PowerShell. Use Larping Mafy.cmd for diagnostic output.",L"Larping Mafy",0x10);ExitProcess(1);}CloseHandle(pi.hThread);WaitForSingleObject(pi.hProcess,0xffffffff);DWORD code=1;GetExitCodeProcess(pi.hProcess,&code);CloseHandle(pi.hProcess);ExitProcess(code);
}
