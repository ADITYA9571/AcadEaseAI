#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>
#include <winhttp.h>
#include <filesystem>
#include <string>
#include <vector>
#include "flutter_window.h"
#include "utils.h"

#pragma comment(lib, "winhttp.lib")

namespace {

bool IsBackendReady() {
  HINTERNET session = WinHttpOpen(
      L"AcadEaseAI",
      WINHTTP_ACCESS_TYPE_NO_PROXY,
      WINHTTP_NO_PROXY_NAME,
      WINHTTP_NO_PROXY_BYPASS,
      0);

  if (!session) return false;

  HINTERNET connection =
      WinHttpConnect(session, L"127.0.0.1", 8000, 0);

  if (!connection) {
    WinHttpCloseHandle(session);
    return false;
  }

  HINTERNET request = WinHttpOpenRequest(
      connection, L"GET", L"/health", nullptr,
      WINHTTP_NO_REFERER, WINHTTP_DEFAULT_ACCEPT_TYPES, 0);

  bool ready = false;

  if (request &&
      WinHttpSendRequest(request, WINHTTP_NO_ADDITIONAL_HEADERS, 0,
                         WINHTTP_NO_REQUEST_DATA, 0, 0, 0) &&
      WinHttpReceiveResponse(request, nullptr)) {
    DWORD status = 0;
    DWORD size = sizeof(status);

    ready = WinHttpQueryHeaders(
                request,
                WINHTTP_QUERY_STATUS_CODE | WINHTTP_QUERY_FLAG_NUMBER,
                WINHTTP_HEADER_NAME_BY_INDEX,
                &status, &size, WINHTTP_NO_HEADER_INDEX) &&
            status == 200;
  }

  if (request) WinHttpCloseHandle(request);
  WinHttpCloseHandle(connection);
  WinHttpCloseHandle(session);

  return ready;
}

bool StartBackend(PROCESS_INFORMATION* process_info) {
  wchar_t executable_path[32768];

  DWORD length = GetModuleFileNameW(
      nullptr, executable_path,
      static_cast<DWORD>(std::size(executable_path)));

  if (length == 0 || length >= std::size(executable_path)) {
    return false;
  }

  std::filesystem::path app_dir =
      std::filesystem::path(executable_path).parent_path();

  std::filesystem::path backend_dir = app_dir / L"backend";
  std::filesystem::path backend_exe =
      backend_dir / L"AcadEaseBackend.exe";

  if (!std::filesystem::exists(backend_exe)) {
    MessageBoxW(
        nullptr,
        L"AcadEaseBackend.exe was not found in the backend folder.",
        L"AcadEase AI", MB_OK | MB_ICONERROR);
    return false;
  }

  STARTUPINFOW startup_info{};
  startup_info.cb = sizeof(startup_info);

  std::wstring command = L"\"" + backend_exe.wstring() + L"\"";
  std::vector<wchar_t> command_buffer(
      command.begin(), command.end());
  command_buffer.push_back(L'\0');

  if (!CreateProcessW(
          backend_exe.c_str(), command_buffer.data(),
          nullptr, nullptr, FALSE, CREATE_NO_WINDOW,
          nullptr, backend_dir.c_str(),
          &startup_info, process_info)) {
    MessageBoxW(
        nullptr,
        L"Could not start the FastAPI backend.",
        L"AcadEase AI", MB_OK | MB_ICONERROR);
    return false;
  }

  return true;
}

}  // namespace

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t* command_line, _In_ int show_command) {
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) &&
      ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  PROCESS_INFORMATION backend_process{};
  bool started_backend = false;

  // Reuse an already-running backend; otherwise launch the packaged one.
  if (!IsBackendReady()) {
    if (!StartBackend(&backend_process)) {
      ::CoUninitialize();
      return EXIT_FAILURE;
    }

    started_backend = true;

    bool ready = false;

    for (int attempt = 0; attempt < 60; ++attempt) {
      if (IsBackendReady()) {
        ready = true;
        break;
      }

      if (WaitForSingleObject(backend_process.hProcess, 0) ==
          WAIT_OBJECT_0) {
        break;
      }

      Sleep(500);
    }

    if (!ready) {
      TerminateProcess(backend_process.hProcess, 1);
      CloseHandle(backend_process.hThread);
      CloseHandle(backend_process.hProcess);

      MessageBoxW(
          nullptr,
          L"The FastAPI backend did not become ready. "
          L"Check that Ollama is installed and the backend files "
          L"are present.",
          L"AcadEase AI", MB_OK | MB_ICONERROR);

      ::CoUninitialize();
      return EXIT_FAILURE;
    }
  }

  flutter::DartProject project(L"data");

  std::vector<std::string> command_line_arguments =
      GetCommandLineArguments();

  project.set_dart_entrypoint_arguments(
      std::move(command_line_arguments));

  FlutterWindow window(project);
  Win32Window::Point origin(10, 10);
  Win32Window::Size size(1280, 720);

  if (!window.Create(L"AcadEase AI", origin, size)) {
    if (started_backend) {
      TerminateProcess(backend_process.hProcess, 0);
      CloseHandle(backend_process.hThread);
      CloseHandle(backend_process.hProcess);
    }

    ::CoUninitialize();
    return EXIT_FAILURE;
  }

  window.SetQuitOnClose(true);

  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  // Stop only the backend process that this app launched.
  if (started_backend) {
    TerminateProcess(backend_process.hProcess, 0);
    WaitForSingleObject(backend_process.hProcess, 5000);
    CloseHandle(backend_process.hThread);
    CloseHandle(backend_process.hProcess);
  }

  ::CoUninitialize();
  return EXIT_SUCCESS;
}