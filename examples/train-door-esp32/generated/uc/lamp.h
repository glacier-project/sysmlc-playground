#ifndef LAMP_H
#define LAMP_H

#include <stdint.h>

/* Shows the door state on one lamp: off 0, red 1 (blocked), green 2 (opened).
 * Returns the mask it applied. Each platform has its own implementation.
 * The signature matches what Rosetta generates for this SysML:
 *   calc def setLamp { in mask : Integer; return : Integer; }
 */
enum { LAMP_OFF = 0, LAMP_RED = 1, LAMP_GREEN = 2 };

int32_t setLamp(int32_t mask);

#endif
