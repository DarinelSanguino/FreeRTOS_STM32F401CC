#include "FreeRTOS.h"
#include "task.h"

#include <stdint.h>

void vAssertCalled( const char *file, uint32_t line )
{
    taskDISABLE_INTERRUPTS();

    while(1);
}