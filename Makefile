CC = arm-none-eabi-gcc -c
LD = arm-none-eabi-gcc
OC = arm-none-eabi-objcopy
OS = arm-none-eabi-size

TARGET = FreeRTOS_bp
LIBNAME_OPENCM3 = opencm3_stm32f4

OPT = -O0
DEFS += -DSTM32F4
DIR_OPENCM3 = ./lib/libopencm3
DIR_FREERTOS = ./lib/FreeRTOS-Kernel
DIR_OBJ = ./obj

DEBUG = -ggdb3
LDSCRIPT = stm32f4.ld

vpath %.c ./src $(DIR_FREERTOS) $(DIR_FREERTOS)/portable/MemMang $(DIR_FREERTOS)/portable/GCC/ARM_CM4F

DIR_FLAGS = -I./src -I./include -I$(DIR_OPENCM3)/include -I$(DIR_FREERTOS)/include -I$(DIR_FREERTOS)/portable/GCC/ARM_CM4F

ARCH_FLAGS = -mthumb -mcpu=cortex-m4 -mfloat-abi=hard -mfpu=fpv4-sp-d16

LDFLAGS	+= --static -nostartfiles
LDFLAGS	+= -T$(LDSCRIPT)
LDFLAGS	+= $(ARCH_FLAGS) $(DEBUG)
LDFLAGS	+= -Wl,-Map=$(TARGET).map -Wl,--cref
LDFLAGS	+= -Wl,--gc-sections
ifeq ($(V),99)
LDFLAGS		+= -Wl,--print-gc-sections
endif
LDFLAGS += -u _printf_float
LDFLAGS += -L$(DIR_OPENCM3)/lib

LDLIBS += -l$(LIBNAME_OPENCM3)
LDLIBS += -Wl,--start-group -lc -lgcc -lnosys -Wl,--end-group

CFLAGS += $(OPT) $(DEBUG) $(ARCH_FLAGS)
CFLAGS += -Wextra -Wshadow -Wimplicit-function-declaration
CFLAGS += -Wredundant-decls -Wmissing-prototypes -Wstrict-prototypes
CFLAGS += -fno-common -ffunction-sections -fdata-sections
CFLAGS += -std=c11 -MMD -MP

PREPFLAGS = -MD -Wall -Wundef $(DEFS)

BINFLAGS = -O binary

FREERTOS_SRC = \
    $(DIR_FREERTOS)/list.c \
    $(DIR_FREERTOS)/queue.c \
    $(DIR_FREERTOS)/tasks.c \
    $(DIR_FREERTOS)/timers.c \
    $(DIR_FREERTOS)/event_groups.c \
    $(DIR_FREERTOS)/portable/MemMang/heap_4.c \
    $(DIR_FREERTOS)/portable/GCC/ARM_CM4F/port.c

SRCS = ./src/main.c ./src/assert.c ./src/system_handlers.c $(FREERTOS_SRC)

OBJ_NAMES = $(notdir $(SRCS:.c=.o))

OBJS = $(addprefix $(DIR_OBJ)/,$(OBJ_NAMES))

all : $(TARGET).bin

$(TARGET).bin : $(OBJS) $(LDSCRIPT)	
	$(LD) $(LDFLAGS) $(OBJS) $(LDLIBS) -o $(TARGET).elf
	$(OC) $(TARGET).elf $(BINFLAGS) $@

$(DIR_OBJ) :	
	mkdir -p $(DIR_OBJ)

$(LIBNAME_OPENCM3) :
	make -C $(DIR_OPENCM3)

$(DIR_OBJ)/%.o: %.c | $(DIR_OBJ) $(LIBNAME_OPENCM3)
	$(CC) $(CFLAGS) $(DIR_FLAGS) $(PREPFLAGS) $< -o $@

clean :
	rm -rf $(DIR_OBJ) *.bin *.elf *.map *.d

-include $(OBJS:.o=.d)