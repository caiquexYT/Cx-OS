// Só para o teste (A-08): um programa do Windows que só põe um ícone na bandeja e fica esperando.
#include <windows.h>
#include <shellapi.h>

static LRESULT CALLBACK janela(HWND h, UINT m, WPARAM w, LPARAM l) { return DefWindowProcA(h, m, w, l); }

int WINAPI WinMain(HINSTANCE i, HINSTANCE anterior, LPSTR linha, int mostrar) {
    WNDCLASSA c = {0};
    c.lpfnWndProc = janela;
    c.hInstance = i;
    c.lpszClassName = "cxteste";
    RegisterClassA(&c);
    NOTIFYICONDATAA n = {0};
    n.cbSize = sizeof n;
    n.hWnd = CreateWindowA("cxteste", "cxteste", 0, 0, 0, 0, 0, NULL, NULL, i, NULL);
    n.uID = 1;
    n.uFlags = NIF_ICON | NIF_TIP;
    n.hIcon = LoadIconA(NULL, (LPCSTR)IDI_WARNING);
    lstrcpynA(n.szTip, "Programa de teste do Windows", sizeof n.szTip);
    Shell_NotifyIconA(NIM_ADD, &n);
    MSG msg;
    while (GetMessageA(&msg, NULL, 0, 0) > 0)
        DispatchMessageA(&msg);
    (void)anterior, (void)linha, (void)mostrar;
    return 0;
}
