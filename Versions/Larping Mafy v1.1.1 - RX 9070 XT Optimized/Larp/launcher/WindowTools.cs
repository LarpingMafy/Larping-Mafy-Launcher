using System;
using System.Diagnostics;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;
using System.Threading;
using System.Windows.Forms;
namespace Mafy {
 public static class WindowTools {
  [DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")] static extern short GetAsyncKeyState(int key);
  [DllImport("user32.dll", SetLastError=true)] static extern bool PostMessage(IntPtr h,uint msg,IntPtr w,IntPtr l);
  [DllImport("user32.dll")] static extern uint MapVirtualKey(uint code,uint map);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern IntPtr SendMessageTimeout(IntPtr h,uint msg,IntPtr w,string s,uint flags,uint timeout,out IntPtr result);
  [DllImport("user32.dll")] static extern bool GetClientRect(IntPtr h,out RECT rect);
  [DllImport("user32.dll")] static extern bool ClientToScreen(IntPtr h,ref POINT p);
  [StructLayout(LayoutKind.Sequential)] struct RECT {public int L,T,R,B;}
  [StructLayout(LayoutKind.Sequential)] struct POINT {public int X,Y;}
  static bool Down(int key){return (GetAsyncKeyState(key)&0x8000)!=0;}
  static void PressF9(IntPtr h){int scan=(int)MapVirtualKey(0x78,0); int lp=1|(scan<<16); PostMessage(h,0x100,(IntPtr)0x78,(IntPtr)lp); PostMessage(h,0x101,(IntPtr)0x78,(IntPtr)(lp|unchecked((int)0xC0000000)));}
  static void Capture(IntPtr h){RECT r;POINT p=new POINT();if(!GetClientRect(h,out r)||!ClientToScreen(h,ref p))return;int w=r.R-r.L,ht=r.B-r.T;if(w<=0||ht<=0||w>10000||ht>10000)return;
   using(Bitmap bmp=new Bitmap(w,ht,PixelFormat.Format32bppArgb)){using(Graphics g=Graphics.FromImage(bmp))g.CopyFromScreen(p.X,p.Y,0,0,new Size(w,ht));
    Thread t=new Thread(delegate(){try{Clipboard.SetImage(bmp);}catch{}});t.SetApartmentState(ApartmentState.STA);t.Start();t.Join();}}
  public static void Watch(Process proc,string title){bool f3=Down(0x72), shot=Down(0x32);IntPtr named=IntPtr.Zero;while(!proc.HasExited){IntPtr h=GetForegroundWindow();uint pid=0;GetWindowThreadProcessId(h,out pid);bool focused=pid==(uint)proc.Id&&h!=IntPtr.Zero;bool a=Down(0x72),b=Down(0x32);
   if(focused){if(h!=named){IntPtr ignored;SendMessageTimeout(h,0x000C,IntPtr.Zero,title,2,100,out ignored);named=h;}
    if(a&&!f3)PressF9(h);if(b&&!shot&&Down(0x10)){try{Capture(h);}catch{}}}
   f3=a;shot=b;Thread.Sleep(40);}}
 }
}
