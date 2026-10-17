OUTPUT_ARCH("riscv")
ENTRY(_start)

MEMORY {
    ROM (rx)  : ORIGIN = 0x00400000, LENGTH = 4K
    RAM (rwx) : ORIGIN = 0x10010000, LENGTH = 8K
}

SECTIONS {
    . = 0x00400000;
    .text : {
        *(.text.init)
        *(.text)
        *(.text.*)
    } > ROM

    .data : {
        *(.data)
        *(.data.*)
        *(.rodata)
        *(.rodata.*)
        *(.sdata)
        *(.sdata.*)
    } > RAM

    .bss : {
        *(.sbss)
        *(.sbss.*)
        *(.bss)
        *(.bss.*)
    } > RAM

    /DISCARD/ : {
        *(.comment)
        *(.riscv.attributes)
    }
}
