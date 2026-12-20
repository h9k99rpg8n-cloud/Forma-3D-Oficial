// Puente mínimo CPython embebido, patrón adaptado de blender-local (MIT,
// yu314-coder): PyPreConfig utf8, home en el bundle, sys.executable = binario
// de la app (el loader .fwork resuelve relativo a él), GIL liberado al final.
#include <Python/Python.h>
#include <stdlib.h>
#include <string.h>
#include "FormaPython.h"

static int g_started = 0;
static char g_version[256] = {0};

static const char *kBootstrap =
    "import sys, io\n"
    "class _FormaOut(io.TextIOBase):\n"
    "    def __init__(self): self.parts = []\n"
    "    def write(self, s):\n"
    "        self.parts.append(s)\n"
    "        return len(s)\n"
    "    def writable(self): return True\n"
    "    def drain(self):\n"
    "        out = ''.join(self.parts); self.parts.clear(); return out\n"
    "_forma_out = _FormaOut()\n"
    "sys.stdout = _forma_out\n"
    "sys.stderr = _forma_out\n"
    "__forma_globals__ = {'__name__': '__main__', '__builtins__': __builtins__}\n";

int forma_python_start(const char *home, const char *pythonpath, const char *executable) {
    if (g_started) return 0;
    PyPreConfig preconfig;
    PyPreConfig_InitPythonConfig(&preconfig);
    preconfig.utf8_mode = 1;
    if (PyStatus_Exception(Py_PreInitialize(&preconfig))) return -1;
    PyConfig config;
    PyConfig_InitPythonConfig(&config);
    config.write_bytecode = 0;
    config.user_site_directory = 0;
    config.install_signal_handlers = 0;
    config.buffered_stdio = 0;
    PyStatus status = PyConfig_SetBytesString(&config, &config.home, home);
    if (PyStatus_Exception(status)) { PyConfig_Clear(&config); return -1; }
    if (executable && *executable) {
        status = PyConfig_SetBytesString(&config, &config.executable, executable);
        if (PyStatus_Exception(status)) { PyConfig_Clear(&config); return -1; }
    }
    config.module_search_paths_set = 1;
    char *paths = strdup(pythonpath);
    for (char *p = strtok(paths, ":"); p; p = strtok(NULL, ":")) {
        wchar_t *w = Py_DecodeLocale(p, NULL);
        if (!w) continue;
        status = PyWideStringList_Append(&config.module_search_paths, w);
        PyMem_RawFree(w);
        if (PyStatus_Exception(status)) { free(paths); PyConfig_Clear(&config); return -1; }
    }
    free(paths);
    status = Py_InitializeFromConfig(&config);
    PyConfig_Clear(&config);
    if (PyStatus_Exception(status)) return -1;
    if (PyRun_SimpleString(kBootstrap) != 0) return -2;
    snprintf(g_version, sizeof(g_version), "%s", Py_GetVersion());
    g_started = 1;
    PyEval_SaveThread();
    return 0;
}

char *forma_python_run(const char *source, int *ok) {
    if (!g_started) { *ok = 0; return strdup("Python no arrancó"); }
    PyGILState_STATE gil = PyGILState_Ensure();
    PyObject *globals = PyDict_GetItemString(PyImport_GetModuleDict(), "__main__");
    PyObject *dict = globals ? PyModule_GetDict(globals) : NULL;
    // __forma_globals__ vive en __main__ tras el bootstrap.
    PyObject *formaGlobals = dict ? PyDict_GetItemString(dict, "__forma_globals__") : NULL;
    if (!formaGlobals) formaGlobals = dict;
    PyObject *result = PyRun_String(source, Py_file_input, formaGlobals, formaGlobals);
    *ok = result != NULL;
    if (!result) PyErr_Print();
    Py_XDECREF(result);
    PyObject *out = PyRun_String("_forma_out.drain()", Py_eval_input, formaGlobals, formaGlobals);
    const char *text = out ? PyUnicode_AsUTF8(out) : "";
    char *copy = strdup(text ? text : "");
    Py_XDECREF(out);
    PyGILState_Release(gil);
    return copy;
}

const char *forma_python_version(void) { return g_version; }
