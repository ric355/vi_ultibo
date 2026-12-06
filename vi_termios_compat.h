/*
 * Internal terminal state used by the VI_LIBRARY build.
 *
 * Ultibo's shell owns the Telnet terminal mode, so the library never passes
 * this structure to the host C runtime.  Keep only the fields and symbolic
 * values needed by the editor's existing internal code; this is deliberately
 * not an implementation of the POSIX termios API.
 */
#ifndef VI_TERMIOS_COMPAT_H
#define VI_TERMIOS_COMPAT_H

struct termios {
	unsigned long c_iflag;
	unsigned long c_oflag;
	unsigned long c_cflag;
	unsigned long c_lflag;
	unsigned char c_cc[32];
};

#define ICRNL	(1UL << 0)
#define IUCLC	(1UL << 1)
#define ONLCR	(1UL << 0)
#define TABDLY	(3UL << 1)
#define TAB3	(1UL << 1)
#define XTABS	TAB3
#define ECHO	(1UL << 0)
#define ICANON	(1UL << 1)

#define B0	0
#define B300	7
#define B1200	9
#define B2400	11
#define B9600	13

#define VINTR	0
#define VQUIT	1
#define VERASE	2
#define VKILL	3
#define VEOF	4
#define VMIN	5
#define VTIME	6
#define VSUSP	7
#define VDSUSP	8
#define VREPRINT	9
#define VDISCRD	10
#define VWERASE	11
#define VLNEXT	12
#define VSTATUS	13
#define VSTART	14
#define VSTOP	15

#endif /* VI_TERMIOS_COMPAT_H */
