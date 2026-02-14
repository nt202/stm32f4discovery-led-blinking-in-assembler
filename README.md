```sh
arm-none-eabi-as -o blink.o blink.s
arm-none-eabi-ld -T link.ld -o blink.elf blink.o
arm-none-eabi-objcopy -O binary blink.elf blink.bin
st-flash write blink.bin 0x08000000
```
