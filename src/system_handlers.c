#include <libopencm3/cm3/nvic.h> 

extern void vPortSVCHandler(void);
extern void xPortPendSVHandler(void);
extern void xPortSysTickHandler(void);


void sv_call_handler(void) __attribute__((naked));
void pend_sv_handler(void) __attribute__((naked));

void nmi_handler(void)
{
	while(1);
}

void hard_fault_handler(void)
{
	while(1);
}

void sv_call_handler(void) 
{
	__asm volatile ("b vPortSVCHandler");
}

void pend_sv_handler(void)
{
	__asm volatile ("b xPortPendSVHandler");
}

void sys_tick_handler(void)
{
	xPortSysTickHandler();
}
