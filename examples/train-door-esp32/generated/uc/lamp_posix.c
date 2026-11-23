/* Host build. The lamp is printed on stdout. */
#include <stdio.h>
#include "lamp.h"

int32_t setLamp(int32_t mask)
{
    printf("LAMP %s\n", mask == LAMP_GREEN ? "green" : mask == LAMP_RED ? "red" : "off");
    fflush(stdout);
    return mask;
}
