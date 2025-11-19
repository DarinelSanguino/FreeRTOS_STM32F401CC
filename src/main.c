#include "FreeRTOS.h"
#include "task.h"
#include <stdio.h>
#include <libopencm3/cm3/scb.h>  
#include <libopencm3/stm32/rcc.h>
#include <libopencm3/stm32/gpio.h>


#define GPIO_LED                GPIO13

#define VT_ADDR                 0x08000000


void led_task(void *);

void led_task(void *)
{
    TickType_t xTimeInTicks = pdMS_TO_TICKS( 1000 );

    while (true) {
        gpio_set(GPIOC, GPIO_LED);
        vTaskDelay(xTimeInTicks);
        gpio_clear(GPIOC, GPIO_LED);
        vTaskDelay(xTimeInTicks);
    }
}

static void gpio_setup(void)
{
    rcc_periph_clock_enable(RCC_GPIOC);
    gpio_mode_setup(GPIOC, GPIO_MODE_OUTPUT, GPIO_PUPD_NONE, GPIO_LED);
    gpio_set_output_options(GPIOC, GPIO_OTYPE_PP, GPIO_OSPEED_2MHZ, GPIO_LED);
}

int main (void)
{
    SCB_VTOR = (uint32_t) VT_ADDR;
    scb_set_priority_grouping(SCB_AIRCR_PRIGROUP_GROUP16_NOSUB);    

    rcc_clock_setup_pll(&rcc_hse_25mhz_3v3[RCC_CLOCK_3V3_84MHZ]);

    gpio_setup();
    if(xTaskCreate(led_task, "LED_Task", 512, NULL, 1, NULL) == pdPASS)
    {
        vTaskStartScheduler();
    }   

    while(1){};

}
