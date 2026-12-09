`timescale 1ns / 1ps

module tb_aes_decryptor;

    logic clk, rst_n, start;
    logic [127:0] ciphertext, key, plaintext;
    logic valid_out;

    // Instantiate your AES decryption pipeline
    AESPipelineDecryptor uut (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .ciphertext(ciphertext),
        .key(key),
        .plaintext(plaintext),
        .valid_out(valid_out)
    );

    // Clock generation
    initial clk = 0;
    always #5 clk = ~clk;

    // AES test vector
    logic [127:0] expected_plaintext = 128'h00112233445566778899aabbccddeeff;
    logic [127:0] test_ciphertext    = 128'h69c4e0d86a7b0430d8cdb78070b4c55a;
    logic [127:0] test_key           = 128'h000102030405060708090a0b0c0d0e0f;

    initial begin
        $display("----- AES Decryption Pipeline Test -----");
        rst_n = 0;
        start = 0;
        #20;
        rst_n = 1;

        // Apply inputs
        key        = test_key;
        ciphertext = test_ciphertext;

        #20;
        start = 1;
        #10;
        start = 0;

        // Wait for valid output
        wait (valid_out);
        #10;
        $display("Decrypted Plaintext: %h", plaintext);

        if (plaintext == expected_plaintext)
            $display("PASS: Decryption is correct.");
        else
            $display("FAIL: Decryption mismatch!");

        #20;
        $finish;
    end

endmodule
