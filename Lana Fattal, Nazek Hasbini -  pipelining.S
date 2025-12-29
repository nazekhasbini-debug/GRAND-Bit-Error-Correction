 .data
test_cases:
    .word 0b1101000 
    .word 0b1101001 
    .word 0b0010110 
.align 4
result_valid:    
    .word 0
result_abandon:  
    .word 0
result_codeword:
    .word 0
result_message:  
    .word 0

.align 4
pipe_stage1_valid:
    .word 0
pipe_stage1_received:
    .word 0
pipe_stage1_noise:
    .word 0

pipe_stage2_valid:
    .word 0
pipe_stage2_received:
    .word 0
pipe_stage2_noise:
    .word 0
pipe_stage2_candidate:
    .word 0

pipe_stage3_valid:
    .word 0
pipe_stage3_candidate:
    .word 0
pipe_stage3_noise:
    .word 0
pipe_stage3_cmc_result:
    .word 0

pipe_stage4_valid:
    .word 0
pipe_stage4_candidate:
    .word 0
pipe_stage4_noise:
    .word 0
pipe_stage4_decision:
    .word 0 

pipe_stage5_valid:
    .word 0
pipe_stage5_codeword:
    .word 0
pipe_stage5_abandon:
    .word 0
pipe_stage5_message:
    .word 0

noise_patterns:
    .half 0b0000000 #weight 0
    .half 0b0000001 #weight 1
    .half 0b0000010 
    .half 0b0000100 
    .half 0b0001000 
    .half 0b0010000 
    .half 0b0100000 
    .half 0b1000000 
    .half 0b0000011 #weight 2
    .half 0b0000101 
    .half 0b0000110 
    .half 0b0001001 
    .half 0b0001010 
    .half 0b0001100 
    .half 0b0010001 
    .half 0b0010010 
    .half 0b0010100 
    .half 0b0011000 
    .half 0b0100001 
    .half 0b0100010 
    .half 0b0100100 
    .half 0b0101000 
    .half 0b0110000 
    .half 0b1000001 
    .half 0b1000010 
    .half 0b1000100 
    .half 0b1001000 
    .half 0b1010000 
    .half 0b1100000 

max_iterations:
    .word 128 
current_iteration:
    .word 0
pipeline_running:
    .word 0
pipeline_flush:
    .word 0

.text
.globl _start
_start:
    la t0, test_cases
    li t1, 3 
    
test_loop:
    beq t1, zero, end_program
    lw a0, 0(t0) 
    addi t0, t0, 4 
    addi t1, t1, -1 
 
    jal ra, init_pipeline

    jal ra, process_test_case
    
    jal ra, store_results
    
    j test_loop

init_pipeline:
    li t0, 1
    la t1, pipeline_running
    sw t0, 0(t1) 
    
    li t0, 0
    la t1, current_iteration
    sw t0, 0(t1) 
    
    li t0, 0
    la t1, pipeline_flush
    sw t0, 0(t1) 
 
    li t0, 0
    la t1, pipe_stage1_valid
    sw t0, 0(t1)
    la t1, pipe_stage2_valid
    sw t0, 0(t1)
    la t1, pipe_stage3_valid
    sw t0, 0(t1)
    la t1, pipe_stage4_valid
    sw t0, 0(t1)
    la t1, pipe_stage5_valid
    sw t0, 0(t1)
    
    li t0, 1
    la t1, pipe_stage1_valid
    sw t0, 0(t1) 
    
    la t1, pipe_stage1_received
    sw a0, 0(t1) 
    
    li t0, 0
    la t1, pipe_stage1_noise
    sw t0, 0(t1) 
    
    jalr zero, 0(ra)

 
process_test_case:
    addi sp, sp, -4
    sw ra, 0(sp)
    
pipeline_loop:
    la t0, pipeline_running
    lw t0, 0(t0)
    beqz t0, pipeline_done
 
    jal ra, pipeline_stage5
    jal ra, pipeline_stage4
    jal ra, pipeline_stage3
    jal ra, pipeline_stage2
    jal ra, pipeline_stage1
 
    la t0, pipeline_flush
    lw t0, 0(t0)
    beqz t0, pipeline_loop
 
    li t0, 0
    la t1, pipeline_running
    sw t0, 0(t1)
    
    j pipeline_loop

pipeline_done:
    lw ra, 0(sp)
    addi sp, sp, 4
    jalr zero, 0(ra)

pipeline_stage1:
    la t0, pipe_stage1_valid
    lw t0, 0(t0)
    beqz t0, stage1_done
 
    la t0, current_iteration
    lw t1, 0(t0)
    addi t1, t1, 1
    sw t1, 0(t0)
    
    la t0, max_iterations
    lw t0, 0(t0)
    la t1, current_iteration
    lw t1, 0(t1)
    bge t1, t0, stage1_abandon
 
    la t0, current_iteration
    lw t0, 0(t0)
    slli t0, t0, 1 
    la t1, noise_patterns
    add t1, t1, t0
    lh t2, 0(t1) 
 
    la t0, pipe_stage1_received
    lw t3, 0(t0)
    
    li t0, 1
    la t1, pipe_stage2_valid
    sw t0, 0(t1)
    
    la t1, pipe_stage2_received
    sw t3, 0(t1)
    
    la t1, pipe_stage2_noise
    sw t2, 0(t1)
    
    j stage1_done

stage1_abandon:
    li t0, 1
    la t1, pipe_stage2_valid
    sw t0, 0(t1)
    
    la t0, pipe_stage1_received
    lw t1, 0(t0)
    la t2, pipe_stage2_received
    sw t1, 0(t2)
    
    la t0, pipe_stage1_noise
    lw t1, 0(t0)
    la t2, pipe_stage2_noise
    sw t1, 0(t2)
    
    li t0, 1
    la t1, pipeline_flush
    sw t0, 0(t1)

stage1_done:
    jalr zero, 0(ra)

pipeline_stage2:
    la t0, pipe_stage2_valid
    lw t0, 0(t0)
    beqz t0, stage2_done
    
    li t0, 0
    la t1, pipe_stage2_valid
    sw t0, 0(t1)
 
    la t0, pipe_stage2_received
    lw t1, 0(t0)
    la t0, pipe_stage2_noise
    lw t2, 0(t0)
    xor t3, t1, t2 
 
    li t0, 1
    la t1, pipe_stage3_valid
    sw t0, 0(t1)
    
    la t1, pipe_stage3_candidate
    sw t3, 0(t1)
    
    la t0, pipe_stage2_noise
    lw t1, 0(t0)
    la t2, pipe_stage3_noise
    sw t1, 0(t2)

stage2_done:
    jalr zero, 0(ra)

pipeline_stage3:
    la t0, pipe_stage3_valid
    lw t0, 0(t0)
    beqz t0, stage3_done
    
    li t0, 0
    la t1, pipe_stage3_valid
    sw t0, 0(t1)
    
    la t0, pipe_stage3_candidate
    lw a0, 0(t0)
    jal a5, cmc_checker
    
    la t1, pipe_stage3_cmc_result
    sw a0, 0(t1)
    
    li t0, 1
    la t1, pipe_stage4_valid
    sw t0, 0(t1)
    
    la t0, pipe_stage3_candidate
    lw t1, 0(t0)
    la t2, pipe_stage4_candidate
    sw t1, 0(t2)
    
    la t0, pipe_stage3_noise
    lw t1, 0(t0)
    la t2, pipe_stage4_noise
    sw t1, 0(t2)
    
    la t0, pipe_stage3_cmc_result
    lw t1, 0(t0)
    la t2, pipe_stage4_decision
    sw t1, 0(t2) 

stage3_done:
    jalr zero, 0(ra)

pipeline_stage4:
    la t0, pipe_stage4_valid
    lw t0, 0(t0)
    beqz t0, stage4_done
 
    li t0, 0
    la t1, pipe_stage4_valid
    sw t0, 0(t1)
 
    la t0, pipe_stage4_decision
    lw t0, 0(t0)
    beqz t0, stage4_continue
 
    li t0, 1
    la t1, pipe_stage5_valid
    sw t0, 0(t1)
    
    la t0, pipe_stage4_candidate
    lw t1, 0(t0)
    la t2, pipe_stage5_codeword
    sw t1, 0(t2)
    
    li t0, 0 
    la t1, pipe_stage5_abandon
    sw t0, 0(t1)
    
    la t0, pipe_stage4_candidate
    lw t1, 0(t0)
    srli t1, t1, 2
    andi t1, t1, 0x1F 
    la t2, pipe_stage5_message
    sw t1, 0(t2)
 
    li t0, 1
    la t1, pipeline_flush
    sw t0, 0(t1)
    
    j stage4_done

stage4_continue:
    la t0, pipeline_flush
    lw t0, 0(t0)
    beqz t0, stage4_done
 
    li t0, 1
    la t1, pipe_stage5_valid
    sw t0, 0(t1)
    
    la t0, pipe_stage4_candidate
    lw t1, 0(t0)
    la t2, pipe_stage5_codeword
    sw t1, 0(t2)
    
    li t0, 1 
    la t1, pipe_stage5_abandon
    sw t0, 0(t1)
    
    li t0, 0
    la t1, pipe_stage5_message
    sw t0, 0(t1)

stage4_done:
    jalr zero, 0(ra)

pipeline_stage5:
    la t0, pipe_stage5_valid
    lw t0, 0(t0)
    beqz t0, stage5_done
    
    li t0, 0
    la t1, pipe_stage5_valid
    sw t0, 0(t1)
 
    la t0, pipe_stage5_codeword
    lw t1, 0(t0)
    la t2, result_codeword
    sw t1, 0(t2)
    
    la t0, pipe_stage5_abandon
    lw t1, 0(t0)
    la t2, result_abandon
    sw t1, 0(t2)
    
    la t0, pipe_stage5_message
    lw t1, 0(t0)
    la t2, result_message
    sw t1, 0(t2)
    
    la t0, pipe_stage5_abandon
    lw t1, 0(t0)
    xori t1, t1, 1
    la t2, result_valid
    sw t1, 0(t2)
    
    li t0, 0
    la t1, pipeline_running
    sw t0, 0(t1)

stage5_done:
    jalr zero, 0(ra)

cmc_checker:
    andi t0, a0, 1 
    srli t1, a0, 2
    andi t1, t1, 1 
    srli t2, a0, 4
    andi t2, t2, 1 
    xor t3, t0, t1
    xor t3, t3, t2 
    
    srli t1, a0, 1
    andi t1, t1, 1 
    srli t2, a0, 5
    andi t2, t2, 1 
    xor t4, t0, t1
    xor t4, t4, t2 
    
    srli t0, a0, 2
    andi t0, t0, 1 
    srli t1, a0, 6
    andi t1, t1, 1 
    xor t5, t1, t0
    xor t5, t5, t2 
    
    or t6, t3, t4
    or t6, t6, t5 
    seqz a0, t6 
    
    jalr zero, 0(a5)
 
store_results:
    jalr zero, 0(ra)

end_program:
    nop