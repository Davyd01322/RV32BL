OUTPUT_ARCH("riscv")
ENTRY(_start)

MEMORY {
    ROM (rx)  : ORIGIN = 0x00400000, LENGTH = 2K   /* 512 palavras de 32 bits (0x00400000 a 0x004007FC) */
    RAM (rwx) : ORIGIN = 0x10010000, LENGTH = 1K   /* 256 palavras de 32 bits (0x10010000 a 0x100103FC) */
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
