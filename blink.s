.syntax unified
.cpu cortex-m4
.thumb

/* Адреса периферии */
.equ RCC_BASE,      0x40023800
.equ RCC_AHB1ENR,   (RCC_BASE + 0x30)   /* Включение тактирования портов */

.equ GPIOD_BASE,    0x40020C00
.equ GPIOD_MODER,   (GPIOD_BASE + 0x00) /* Режим работы пинов */
.equ GPIOD_ODR,     (GPIOD_BASE + 0x14) /* Выходной регистр */

.equ LED_PIN,       13                   /* PD13 – оранжевый LED (LD4) */
.equ LED_MASK,      (1 << LED_PIN)

/* Размер ОЗУ и вершина стека */
.equ SRAM_SIZE,     (128 * 1024)          /* 128 КБ */
.equ SRAM_START,    0x20000000
.equ SRAM_END,      (SRAM_START + SRAM_SIZE)

/* Векторная таблица */
.section .vectors, "a"
.word SRAM_END              /* Вершина стека */
.word Reset_Handler         /* Сброс */
.word Default_Handler       /* NMI */
.word Default_Handler       /* Hard Fault */
.word Default_Handler       /* MemManage */
.word Default_Handler       /* Bus Fault */
.word Default_Handler       /* Usage Fault */
.word 0                     /* Зарезервировано */
.word 0
.word 0
.word 0
.word Default_Handler       /* SVC */
.word Default_Handler       /* DebugMon */
.word 0
.word Default_Handler       /* PendSV */
.word Default_Handler       /* SysTick */

/* Заполняем остальные 82 вектора прерываний (IRQ) */
.rept 82
.word Default_Handler
.endr

/* Код программы */
.section .text
.thumb_func
Reset_Handler:
    /* 1. Включение тактирования порта D */
    ldr r0, =RCC_AHB1ENR
    ldr r1, [r0]
    orr r1, r1, #(1 << 3)   /* GPIODEN = 1 (бит 3) */
    str r1, [r0]

    /* 2. Настройка PD13 как выход */
    ldr r0, =GPIOD_MODER
    ldr r1, [r0]
    bic r1, r1, #(3 << (LED_PIN*2))   /* Очистить поле MODER13 */
    orr r1, r1, #(1 << (LED_PIN*2))   /* Установить 01 (General purpose output) */
    str r1, [r0]

    /* 3. Основной цикл */
loop:
    ldr r0, =GPIOD_ODR
    ldr r1, [r0]
    eor r1, r1, #LED_MASK    /* Инвертируем состояние светодиода */
    str r1, [r0]

    /* 4. Программная задержка */
    ldr r2, =4000000          /* Приблизительно 250 мс при частоте 16 МГц */
delay_loop:
    subs r2, r2, #1
    bne delay_loop

    b loop                    /* Повтор */

/* Обработчик по умолчанию (бесконечный цикл) */
Default_Handler:
    b Default_Handler

.end
