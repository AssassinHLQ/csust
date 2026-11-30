#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <initializer_list>
#include <string>

namespace {
constexpr wchar_t title[] = L"爱丽丝梦游长理";
constexpr wchar_t log_name[] = L"启动日志.txt";

struct GameWindow {
    DWORD process_id;
    HWND handle = nullptr;
};

BOOL CALLBACK find_game_window(HWND window, LPARAM data) {
    auto &game = *reinterpret_cast<GameWindow *>(data);
    DWORD owner = 0;
    GetWindowThreadProcessId(window, &owner);
    wchar_t name[256] = {};
    if (owner == game.process_id && GetWindowTextW(window, name, 256) &&
        std::wstring(name).find(title) != std::wstring::npos) {
        game.handle = window;
        return FALSE;
    }
    return TRUE;
}

std::string read_log(const std::wstring &path) {
    HANDLE file = CreateFileW(path.c_str(), GENERIC_READ,
        FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE, nullptr,
        OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, nullptr);
    if (file == INVALID_HANDLE_VALUE) {
        return {};
    }
    // The marker is written during startup. Only the tail is needed.
    LARGE_INTEGER size = {};
    if (GetFileSizeEx(file, &size) && size.QuadPart > 65536) {
        LARGE_INTEGER offset;
        offset.QuadPart = -65536;
        SetFilePointerEx(file, offset, nullptr, FILE_END);
    }
    std::string result(65536, '\0');
    DWORD bytes = 0;
    ReadFile(file, result.data(), static_cast<DWORD>(result.size()), &bytes, nullptr);
    CloseHandle(file);
    result.resize(bytes);
    return result;
}

int report(const std::wstring &message, const std::wstring &log, bool probe) {
    if (!probe) {
        MessageBoxW(nullptr, (message + L"\n\n启动日志：\n" + log).c_str(),
            title, MB_OK | MB_ICONERROR);
    }
    return 1;
}
}

int WINAPI wWinMain(HINSTANCE, HINSTANCE, PWSTR args, int) {
    const bool verify_hidden = std::wstring(args) == L"--verify-hidden";
    const bool verify_window = std::wstring(args) == L"--verify-window";
    const bool probe = verify_hidden || verify_window;
    wchar_t module[32768] = {};
    const DWORD length = GetModuleFileNameW(nullptr, module, 32768);
    if (length == 0 || length >= 32768) {
        return report(L"无法读取启动器所在目录。", L"无", probe);
    }
    const std::wstring module_path(module, length);
    const std::wstring directory = module_path.substr(0, module_path.find_last_of(L"\\/"));
    const std::wstring exe = directory + L"\\arisu.bin";
    const std::wstring pack = directory + L"\\arisu.pck";
    const std::wstring log = directory + L"\\" + log_name;
    if (GetFileAttributesW(exe.c_str()) == INVALID_FILE_ATTRIBUTES ||
        GetFileAttributesW(pack.c_str()) == INVALID_FILE_ATTRIBUTES) {
        return report(L"请把启动游戏.exe、arisu.bin 和 arisu.pck 放在同一目录。", log, probe);
    }

    const std::wstring data = directory + L"\\_userdata";
    if (!CreateDirectoryW(data.c_str(), nullptr) && GetLastError() != ERROR_ALREADY_EXISTS) {
        return report(L"无法在游戏目录创建 _userdata。请把游戏放在可写目录。", log, probe);
    }
    const DWORD data_attributes = GetFileAttributesW(data.c_str());
    if (data_attributes == INVALID_FILE_ATTRIBUTES || !(data_attributes & FILE_ATTRIBUTE_DIRECTORY) ||
        (data_attributes & FILE_ATTRIBUTE_REPARSE_POINT)) {
        return report(L"_userdata 必须是游戏目录下的普通文件夹。", log, probe);
    }
    // Godot creates user:// and initializes caches before project scripts run.
    // These settings are local to this launcher and its child process.
    for (const auto *variable : {L"APPDATA", L"LOCALAPPDATA", L"TEMP", L"TMP"}) {
        if (!SetEnvironmentVariableW(variable, data.c_str())) {
            return report(L"无法设置游戏数据目录。", log, probe);
        }
    }

    // Claim the log before creating the process so a stale log cannot satisfy the readiness check.
    HANDLE log_file = CreateFileW(log.c_str(), GENERIC_WRITE, FILE_SHARE_READ, nullptr,
        CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL, nullptr);
    if (log_file == INVALID_HANDLE_VALUE) {
        return report(L"无法写入启动日志。请把游戏放在可写目录。", log, probe);
    }
    CloseHandle(log_file);
    std::wstring command = L"\"" + exe + L"\" --render-thread safe --log-file \"" + log + L"\" -- --pv-warmup=off";
    if (probe) {
        command += L" --no-capture";
    }
    STARTUPINFOW startup = {};
    startup.cb = sizeof(startup);
    startup.dwFlags = STARTF_USESHOWWINDOW;
    startup.wShowWindow = SW_HIDE;
    PROCESS_INFORMATION child = {};
    if (!CreateProcessW(exe.c_str(), command.data(), nullptr, nullptr, FALSE,
            CREATE_NO_WINDOW, nullptr, directory.c_str(), &startup, &child)) {
        return report(L"Windows 无法创建游戏进程。错误 " + std::to_wstring(GetLastError()), log, probe);
    }
    CloseHandle(child.hThread);
    GameWindow game{child.dwProcessId};
    bool shown = false;
    int result = 1;
    std::wstring error = L"等待游戏启动超时。";
    const auto deadline = GetTickCount64() + 120000;
    while (GetTickCount64() < deadline) {
        if (WaitForSingleObject(child.hProcess, 125) == WAIT_OBJECT_0) {
            DWORD exit_code = 0;
            GetExitCodeProcess(child.hProcess, &exit_code);
            wchar_t code[16] = {};
            wsprintfW(code, L"0x%08lX", exit_code);
            error = std::wstring(L"游戏启动后提前退出，错误码 ") + code;
            break;
        }
        const auto contents = read_log(log);
        if (!game.handle) {
            EnumWindows(find_game_window, reinterpret_cast<LPARAM>(&game));
        }
        if (!game.handle) {
            continue;
        }
        const bool ready = contents.find(u8"[TitleIntro] 载入完成") != std::string::npos;
        const bool opening = contents.find(u8"[Game] 开场 PV：开始") != std::string::npos;
        if (!shown && !verify_hidden && (opening || ready)) {
            // Let the game draw its own loading screen before waiting for the title.
            if (verify_window) {
                shown = SetWindowPos(game.handle, nullptr, -4000, -4000, 960, 540,
                    SWP_NOZORDER | SWP_NOACTIVATE | SWP_ASYNCWINDOWPOS | SWP_SHOWWINDOW);
            } else {
                shown = ShowWindowAsync(game.handle, SW_SHOW);
            }
        }
        if ((verify_hidden && ready) ||
            (shown && IsWindowVisible(game.handle) && (!verify_window || ready))) {
            result = 0;
            break;
        }
    }
    if (probe || result != 0) {
        if (WaitForSingleObject(child.hProcess, 0) == WAIT_TIMEOUT) {
            TerminateProcess(child.hProcess, 1);
            WaitForSingleObject(child.hProcess, 5000);
        }
    }
    CloseHandle(child.hProcess);
    return result == 0 ? 0 : report(error, log, probe);
}
