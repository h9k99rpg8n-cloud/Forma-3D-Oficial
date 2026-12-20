#pragma once
#ifdef __cplusplus
extern "C" {
#endif
int forma_python_start(const char *home, const char *pythonpath, const char *executable);
char *forma_python_run(const char *source, int *ok);
const char *forma_python_version(void);
#ifdef __cplusplus
}
#endif
