/*
 * C interface for the Ultibo vi library port.
 *
 * The Ultibo shell owns the Telnet session.  The functions below are supplied
 * by the Pascal application and are called by the editor for terminal I/O.
 * Implementations should be exported with FPC's `cdecl; public name` syntax.
 *
 * All integer values in this interface are 32-bit on the ARMv7 target and
 * correspond to Pascal LongInt/LongWord values.  Keep these declarations in
 * sync with the Pascal exports.
 */

#ifndef VI_PORT_H
#define VI_PORT_H

#ifdef __cplusplus
extern "C" {
#endif

/*
 * Run one visual editing session for a NUL-terminated filename.
 *
 * Return 0 when the editor exits normally; return a nonzero value on an
 * initialization or I/O error.  This library-only entry point sets up the
 * visual session and returns to TVIShellCommand.DoCommand when the user quits.
 */
int vi(const char *filename);

/*
 * Pascal terminal callbacks, implemented by the Ultibo application.
 *
 * ultibo_vi_read_key blocks until one decoded terminal byte is available,
 * returns a value in 0..255, or returns -1 on end of input/error.
 *
 * ultibo_vi_write sends length bytes to the active Telnet session and returns
 * 0 on success or a nonzero value on failure.  The bytes are terminal data;
 * Telnet framing remains the session's responsibility.
 *
 * ultibo_vi_get_screen_size stores the current rows and columns and returns 0
 * on success or a nonzero value if the size is unavailable.
 */
int ultibo_vi_read_key(void);
int ultibo_vi_write(const unsigned char *data, unsigned int length);
int ultibo_vi_get_screen_size(unsigned int *rows, unsigned int *columns);

#ifdef __cplusplus
}
#endif

#endif /* VI_PORT_H */
