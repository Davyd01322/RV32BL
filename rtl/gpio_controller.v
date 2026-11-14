`timescale 1ns/1ps

// =============================================================================
// ChampionCHIP eXperience - Fase 4
// Equipe: 1155_do_Ceará
// Módulo: Controlador MMIO GPIO (gpio_controller)
// Arquivo: rtl/gpio_controller.v
//
// Função:
//   Controlador de 8 pinos de entrada e saída mapeados em memória (MMIO).
//   Endereço base: 0x10012000 (oficial), 0x10020000, 0x20000000.
//   Offset 0x0 (GPIO_DATA): Escrita atualiza gpio_out_reg, leitura retorna pins_i
//   Offset 0x4 (GPIO_DIR) : Escrita atualiza gpio_oe_reg, leitura retorna gpio_oe_reg
//   Offset 0x8 (GPIO_IN)  : Leitura direta de pins_i
//   Offset 0xC (GPIO_OUT) : Leitura/escrita de gpio_out_reg
// =============================================================================

module gpio_controller (
    input  wire        clk,
    input  wire        rst,

    // Interface com o Barramento de Memória
    input  wire        we_i,            // Habilitação de escrita (vem do decoder)
    input  wire        oe_i,            // Habilitação de leitura (vem do decoder)
    input  wire [3:0]  addr_i,          // Bits menos significativos do endereço (offset)
    input  wire [31:0] wdata_i,         // Dado a ser escrito (vem da LSU)
    output reg  [31:0] rdata_o,         // Dado lido enviado de volta ao decoder

    // Interface com os Pinos Físicos (Trinca para Pad Bidirecional)
    input  wire [7:0]  pins_i,          // Entrada: leitura contínua do pino externo
    output wire [7:0]  pins_o,          // Saída: dado enviado ao pino externo
    output wire [7:0]  pins_oe          // Controle: habilitação de saída (1=saída, 0=entrada)
);

    reg [7:0] gpio_out_reg;
    reg [7:0] gpio_oe_reg;

    assign pins_o  = gpio_out_reg;
    assign pins_oe = gpio_oe_reg;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            gpio_out_reg <= 8'h00;
            gpio_oe_reg  <= 8'h00; // Reset seguro: todos os pinos como entrada
        end else if (we_i) begin
            case (addr_i)
                4'h0: gpio_out_reg <= wdata_i[7:0]; // GPIO_DATA
                4'h4: gpio_oe_reg  <= wdata_i[7:0]; // GPIO_DIR
                4'hC: gpio_out_reg <= wdata_i[7:0]; // GPIO_OUT
                default: ;
            endcase
        end
    end

    always @(*) begin
        case (addr_i)
            4'h0:    rdata_o = {24'h000000, pins_i};
            4'h4:    rdata_o = {24'h000000, gpio_oe_reg};
            4'h8:    rdata_o = {24'h000000, pins_i};
            4'hC:    rdata_o = {24'h000000, gpio_out_reg};
            default: rdata_o = 32'h00000000;
        endcase
    end

endmodule
