	.file	"tensor-parallel.nova"
	.section	.rodata.cst8,"aM",@progbits,8
	.p2align	3, 0x0                          # -- Begin function main
.LCPI0_0:
	.quad	0x3fd7ae1480000000              # double 0.37000000476837158
.LCPI0_1:
	.quad	0xbff0000000000000              # double -1
.LCPI0_2:
	.quad	0x3ff0000000000000              # double 1
.LCPI0_3:
	.quad	0xbfe0000000000000              # double -0.5
.LCPI0_4:
	.quad	0x3fd28f5c20000000              # double 0.28999999165534973
.LCPI0_5:
	.quad	0x3fdb851ec0000000              # double 0.43000000715255737
.LCPI0_6:
	.quad	0x3fda3d70a0000000              # double 0.40999999642372131
.LCPI0_7:
	.quad	0x3fc99999a0000000              # double 0.20000000298023224
.LCPI0_8:
	.quad	0xbfb99999a0000000              # double -0.10000000149011612
.LCPI0_9:
	.quad	0x3f847ae140000000              # double 0.0099999997764825821
	.section	.rodata.cst16,"aM",@progbits,16
	.p2align	4, 0x0
.LCPI0_10:
	.zero	16
	.text
	.globl	main
	.p2align	4
	.type	main,@function
main:                                   # @main
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	pushq	%r15
	.cfi_def_cfa_offset 24
	pushq	%r14
	.cfi_def_cfa_offset 32
	pushq	%r13
	.cfi_def_cfa_offset 40
	pushq	%r12
	.cfi_def_cfa_offset 48
	pushq	%rbx
	.cfi_def_cfa_offset 56
	subq	$104, %rsp
	.cfi_def_cfa_offset 160
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	.cfi_offset %rbp, -16
	leaq	nova_source_file_name(%rip), %rdi
	callq	nova_set_source_file@PLT
	xorps	%xmm0, %xmm0
	movups	%xmm0, (%rsp)
	xorl	%r14d, %r14d
	movl	$64, %edx
	movl	$16, %ecx
	movl	$28, %edi
	movl	$2, %esi
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_zeros@PLT
	movq	%rax, %rbx
	xorps	%xmm0, %xmm0
	movaps	%xmm0, 32(%rsp)                 # 16-byte Spill
	movsd	.LCPI0_0(%rip), %xmm0           # xmm0 = [3.7000000476837158E-1,0.0E+0]
	movsd	.LCPI0_1(%rip), %xmm2           # xmm2 = [-1.0E+0,0.0E+0]
	movsd	.LCPI0_2(%rip), %xmm3           # xmm3 = [1.0E+0,0.0E+0]
	movsd	.LCPI0_3(%rip), %xmm4           # xmm4 = [-5.0E-1,0.0E+0]
	.p2align	4
.LBB0_1:                                # %.preheader8
                                        # =>This Loop Header: Depth=1
                                        #     Child Loop BB0_2 Depth 2
	xorl	%r15d, %r15d
	movapd	32(%rsp), %xmm5                 # 16-byte Reload
	.p2align	4
.LBB0_2:                                #   Parent Loop BB0_1 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addsd	%xmm0, %xmm5
	movapd	%xmm5, %xmm1
	addsd	%xmm2, %xmm1
	movapd	%xmm3, %xmm0
	cmpltsd	%xmm5, %xmm0
	andpd	%xmm0, %xmm1
	andnpd	%xmm5, %xmm0
	orpd	%xmm1, %xmm0
	movapd	%xmm0, 32(%rsp)                 # 16-byte Spill
	addsd	%xmm4, %xmm0
	xorpd	%xmm1, %xmm1
	movupd	%xmm1, (%rsp)
	movq	$0, 16(%rsp)
	movl	$35, %edi
	movq	%rbx, %rsi
	movl	$2, %edx
	movq	%r14, %rcx
	movq	%r15, %r8
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movaps	32(%rsp), %xmm5                 # 16-byte Reload
	movsd	.LCPI0_3(%rip), %xmm4           # xmm4 = [-5.0E-1,0.0E+0]
	movsd	.LCPI0_2(%rip), %xmm3           # xmm3 = [1.0E+0,0.0E+0]
	movsd	.LCPI0_1(%rip), %xmm2           # xmm2 = [-1.0E+0,0.0E+0]
	movsd	.LCPI0_0(%rip), %xmm0           # xmm0 = [3.7000000476837158E-1,0.0E+0]
	incq	%r15
	cmpq	$16, %r15
	jne	.LBB0_2
# %bb.3:                                #   in Loop: Header=BB0_1 Depth=1
	incq	%r14
	cmpq	$64, %r14
	jne	.LBB0_1
# %bb.4:
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	xorl	%r14d, %r14d
	movl	$64, %edx
	movl	$1, %ecx
	movl	$36, %edi
	movl	$2, %esi
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_zeros@PLT
	movq	%rax, %r15
	movapd	32(%rsp), %xmm2                 # 16-byte Reload
	.p2align	4
.LBB0_5:                                # =>This Inner Loop Header: Depth=1
	addsd	.LCPI0_4(%rip), %xmm2
	movapd	%xmm2, %xmm1
	addsd	.LCPI0_1(%rip), %xmm1
	movsd	.LCPI0_2(%rip), %xmm0           # xmm0 = [1.0E+0,0.0E+0]
	cmpltsd	%xmm2, %xmm0
	andpd	%xmm0, %xmm1
	andnpd	%xmm2, %xmm0
	orpd	%xmm1, %xmm0
	movapd	%xmm0, 32(%rsp)                 # 16-byte Spill
	xorpd	%xmm1, %xmm1
	movupd	%xmm1, (%rsp)
	movq	$0, 16(%rsp)
	movl	$41, %edi
	movq	%r15, %rsi
	movl	$2, %edx
	movq	%r14, %rcx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movapd	32(%rsp), %xmm2                 # 16-byte Reload
	incq	%r14
	cmpq	$64, %r14
	jne	.LBB0_5
# %bb.6:
	movq	%r15, 72(%rsp)                  # 8-byte Spill
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	xorl	%r14d, %r14d
	movl	$16, %edx
	movl	$32, %ecx
	movl	$42, %edi
	movl	$2, %esi
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_zeros@PLT
	movq	%rax, %rbp
	movsd	.LCPI0_5(%rip), %xmm1           # xmm1 = [4.3000000715255737E-1,0.0E+0]
	.p2align	4
.LBB0_7:                                # %.preheader
                                        # =>This Loop Header: Depth=1
                                        #     Child Loop BB0_8 Depth 2
	xorl	%r15d, %r15d
	movapd	32(%rsp), %xmm2                 # 16-byte Reload
	.p2align	4
.LBB0_8:                                #   Parent Loop BB0_7 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addsd	%xmm1, %xmm2
	movapd	%xmm2, %xmm1
	addsd	.LCPI0_1(%rip), %xmm1
	movsd	.LCPI0_2(%rip), %xmm0           # xmm0 = [1.0E+0,0.0E+0]
	cmpltsd	%xmm2, %xmm0
	andpd	%xmm0, %xmm1
	andnpd	%xmm2, %xmm0
	orpd	%xmm1, %xmm0
	movapd	%xmm0, 32(%rsp)                 # 16-byte Spill
	addsd	.LCPI0_3(%rip), %xmm0
	xorpd	%xmm1, %xmm1
	movupd	%xmm1, (%rsp)
	movq	$0, 16(%rsp)
	movl	$48, %edi
	movq	%rbp, %rsi
	movl	$2, %edx
	movq	%r14, %rcx
	movq	%r15, %r8
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movapd	32(%rsp), %xmm2                 # 16-byte Reload
	movsd	.LCPI0_5(%rip), %xmm1           # xmm1 = [4.3000000715255737E-1,0.0E+0]
	incq	%r15
	cmpq	$32, %r15
	jne	.LBB0_8
# %bb.9:                                #   in Loop: Header=BB0_7 Depth=1
	incq	%r14
	cmpq	$16, %r14
	jne	.LBB0_7
# %bb.10:
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	xorl	%r14d, %r14d
	movl	$32, %edx
	movl	$1, %ecx
	movl	$49, %edi
	movl	$2, %esi
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_zeros@PLT
	movq	%rax, %r13
	.p2align	4
.LBB0_11:                               # =>This Inner Loop Header: Depth=1
	movapd	32(%rsp), %xmm2                 # 16-byte Reload
	addsd	.LCPI0_6(%rip), %xmm2
	movapd	%xmm2, %xmm1
	addsd	.LCPI0_1(%rip), %xmm1
	movsd	.LCPI0_2(%rip), %xmm0           # xmm0 = [1.0E+0,0.0E+0]
	cmpltsd	%xmm2, %xmm0
	andpd	%xmm0, %xmm1
	andnpd	%xmm2, %xmm0
	orpd	%xmm1, %xmm0
	movapd	%xmm0, 32(%rsp)                 # 16-byte Spill
	addsd	.LCPI0_3(%rip), %xmm0
	xorpd	%xmm1, %xmm1
	movupd	%xmm1, (%rsp)
	movq	$0, 16(%rsp)
	movl	$54, %edi
	movq	%r13, %rsi
	movl	$2, %edx
	movq	%r14, %rcx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	incq	%r14
	cmpq	$32, %r14
	jne	.LBB0_11
# %bb.12:
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	xorl	%r14d, %r14d
	movl	$1, %edx
	movl	$32, %ecx
	movl	$55, %edi
	movl	$2, %esi
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_zeros@PLT
	movq	%rax, %r12
	movq	72(%rsp), %r15                  # 8-byte Reload
	movapd	32(%rsp), %xmm1                 # 16-byte Reload
	.p2align	4
.LBB0_13:                               # =>This Inner Loop Header: Depth=1
	addsd	.LCPI0_0(%rip), %xmm1
	movapd	%xmm1, %xmm0
	addsd	.LCPI0_1(%rip), %xmm0
	movsd	.LCPI0_2(%rip), %xmm2           # xmm2 = [1.0E+0,0.0E+0]
	cmpltsd	%xmm1, %xmm2
	andpd	%xmm2, %xmm0
	andnpd	%xmm1, %xmm2
	orpd	%xmm0, %xmm2
	movapd	%xmm2, 32(%rsp)                 # 16-byte Spill
	movapd	%xmm2, %xmm0
	mulsd	.LCPI0_7(%rip), %xmm0
	addsd	.LCPI0_8(%rip), %xmm0
	xorpd	%xmm1, %xmm1
	movupd	%xmm1, (%rsp)
	movq	$0, 16(%rsp)
	movl	$60, %edi
	movq	%r12, %rsi
	movl	$2, %edx
	xorl	%ecx, %ecx
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	incq	%r14
	movapd	32(%rsp), %xmm1                 # 16-byte Reload
	cmpq	$32, %r14
	jne	.LBB0_13
# %bb.14:
	movl	$61, %edi
	movq	%rbp, %rsi
	callq	nova_copy@PLT
	movq	%rax, 32(%rsp)                  # 8-byte Spill
	movq	%rbp, %rdi
	callq	nova_release@PLT
	xorl	%r14d, %r14d
	movq	%r12, 64(%rsp)                  # 8-byte Spill
	movq	%r13, 80(%rsp)                  # 8-byte Spill
	.p2align	4
.LBB0_15:                               # =>This Inner Loop Header: Depth=1
	movq	%r14, 48(%rsp)                  # 8-byte Spill
	movl	$66, %edi
	movq	%rbx, %rsi
	movq	32(%rsp), %rdx                  # 8-byte Reload
	callq	nova_matmul@PLT
	movq	%rax, 56(%rsp)                  # 8-byte Spill
	movl	$66, %edi
	movq	%rax, %rsi
	movq	%r12, %rdx
	callq	nova_add@PLT
	movq	%rax, 88(%rsp)                  # 8-byte Spill
	movl	$66, %edi
	movq	%rax, %rsi
	callq	nova_relu@PLT
	movq	%rax, %r12
	movl	$67, %edi
	movq	%rax, %rsi
	movq	%r13, %rdx
	callq	nova_matmul@PLT
	movq	%r13, %rbp
	movq	%rax, %r13
	movl	$67, %edi
	movq	%rax, %rsi
	callq	nova_sigmoid@PLT
	movq	%rax, %r14
	movq	%r13, %rdi
	callq	nova_release@PLT
	movl	$68, %edi
	movq	%r14, %rsi
	movq	%r15, %rdx
	callq	nova_mse_loss@PLT
	movq	%rax, 96(%rsp)                  # 8-byte Spill
	movl	$69, %edi
	movq	%rax, %rsi
	callq	nova_ones_like@PLT
	movq	%rax, %r13
	movl	$69, %edi
	movq	%rax, %rsi
	movq	%r14, %rdx
	movq	%r15, %rcx
	callq	nova_mse_loss_grad@PLT
	movq	%rax, %r15
	movq	%r13, %rdi
	callq	nova_release@PLT
	movl	$69, %edi
	movq	%r15, %rsi
	movq	%r14, %rdx
	callq	nova_sigmoid_grad@PLT
	movq	%rax, %r13
	movq	%r15, %rdi
	callq	nova_release@PLT
	movq	%r14, %rdi
	callq	nova_release@PLT
	movl	$69, %edi
	movq	%r13, %rsi
	movq	%r12, %rdx
	movq	%rbp, %rcx
	callq	nova_matmul_grad_lhs@PLT
	movq	%rax, %r14
	movl	$69, %edi
	movq	%r13, %rsi
	movq	%r12, %rdx
	movq	%rbp, %rcx
	callq	nova_matmul_grad_rhs@PLT
	movq	%rax, %r15
	movq	%r13, %rdi
	callq	nova_release@PLT
	movq	%r12, %rdi
	callq	nova_release@PLT
	movl	$69, %edi
	movq	%rbp, %rsi
	movq	%r15, %rdx
	callq	nova_accumulate_grad@PLT
	movq	%r15, %rdi
	callq	nova_release@PLT
	movl	$69, %edi
	movq	%r14, %rsi
	movq	88(%rsp), %r12                  # 8-byte Reload
	movq	%r12, %rdx
	callq	nova_relu_grad@PLT
	movq	%rax, %r15
	movq	%r14, %rdi
	callq	nova_release@PLT
	movq	%r12, %rdi
	callq	nova_release@PLT
	movl	$69, %edi
	movq	%r15, %rsi
	movq	56(%rsp), %r12                  # 8-byte Reload
	movq	%r12, %rdx
	callq	nova_sum_to@PLT
	movq	%rax, %r14
	movq	%r12, %rdi
	callq	nova_release@PLT
	movl	$69, %edi
	movq	%r15, %rsi
	movq	64(%rsp), %rdx                  # 8-byte Reload
	callq	nova_sum_to@PLT
	movq	%rax, %r12
	movq	%r15, %rdi
	callq	nova_release@PLT
	movl	$69, %edi
	movq	64(%rsp), %rsi                  # 8-byte Reload
	movq	%r12, %rdx
	callq	nova_accumulate_grad@PLT
	movq	%r12, %rdi
	movq	64(%rsp), %r12                  # 8-byte Reload
	callq	nova_release@PLT
	movl	$69, %edi
	movq	%r14, %rsi
	movq	%rbx, %rdx
	movq	32(%rsp), %rbp                  # 8-byte Reload
	movq	%rbp, %rcx
	callq	nova_matmul_grad_rhs@PLT
	movq	%rax, %r15
	movq	%r14, %rdi
	movq	48(%rsp), %r14                  # 8-byte Reload
	callq	nova_release@PLT
	movl	$69, %edi
	movq	%rbp, %rsi
	movq	%r15, %rdx
	callq	nova_accumulate_grad@PLT
	movq	%r15, %rdi
	movq	72(%rsp), %r15                  # 8-byte Reload
	callq	nova_release@PLT
	leaq	nova_text_0(%rip), %rdi
	callq	nova_print_text_sp@PLT
	movl	%r14d, %edi
	callq	nova_print_i32_sp@PLT
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$70, %edi
	movq	96(%rsp), %r13                  # 8-byte Reload
	movq	%r13, %rsi
	movl	$2, %edx
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	movsd	%xmm0, 56(%rsp)                 # 8-byte Spill
	movq	%r13, %rdi
	callq	nova_release@PLT
	movsd	56(%rsp), %xmm0                 # 8-byte Reload
                                        # xmm0 = mem[0],zero
	callq	nova_print_f64@PLT
	movq	%rbp, %rdi
	movsd	.LCPI0_9(%rip), %xmm0           # xmm0 = [9.9999997764825821E-3,0.0E+0]
	callq	nova_adam_step@PLT
	movq	%r12, %rdi
	movsd	.LCPI0_9(%rip), %xmm0           # xmm0 = [9.9999997764825821E-3,0.0E+0]
	callq	nova_adam_step@PLT
	movq	80(%rsp), %rdi                  # 8-byte Reload
	movq	%rdi, %r13
	movsd	.LCPI0_9(%rip), %xmm0           # xmm0 = [9.9999997764825821E-3,0.0E+0]
	callq	nova_adam_step@PLT
	incl	%r14d
	cmpl	$3, %r14d
	jne	.LBB0_15
# %bb.16:
	movq	%r15, %rdi
	callq	nova_release@PLT
	movq	%rbx, %rdi
	callq	nova_release@PLT
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$74, %edi
	movq	%r13, %rsi
	movl	$2, %edx
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	callq	nova_print_f64_sp@PLT
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$1, %ecx
	movl	$74, %edi
	movq	%r13, %rsi
	movl	$2, %edx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	callq	nova_print_f64_sp@PLT
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$2, %ecx
	movl	$74, %edi
	movq	%r13, %rsi
	movl	$2, %edx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	movsd	%xmm0, 48(%rsp)                 # 8-byte Spill
	movq	%r13, %rdi
	callq	nova_release@PLT
	movsd	48(%rsp), %xmm0                 # 8-byte Reload
                                        # xmm0 = mem[0],zero
	callq	nova_print_f64@PLT
	xorps	%xmm0, %xmm0
	movups	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$75, %edi
	movq	32(%rsp), %rbx                  # 8-byte Reload
	movq	%rbx, %rsi
	movl	$2, %edx
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	callq	nova_print_f64_sp@PLT
	xorps	%xmm0, %xmm0
	movups	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$3, %ecx
	movl	$7, %r8d
	movl	$75, %edi
	movq	%rbx, %rsi
	movl	$2, %edx
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	movsd	%xmm0, 48(%rsp)                 # 8-byte Spill
	movq	%rbx, %rdi
	callq	nova_release@PLT
	movsd	48(%rsp), %xmm0                 # 8-byte Reload
                                        # xmm0 = mem[0],zero
	callq	nova_print_f64_sp@PLT
	xorps	%xmm0, %xmm0
	movups	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$5, %r8d
	movl	$75, %edi
	movq	%r12, %rsi
	movl	$2, %edx
	xorl	%ecx, %ecx
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	movsd	%xmm0, 32(%rsp)                 # 8-byte Spill
	movq	%r12, %rdi
	callq	nova_release@PLT
	movsd	32(%rsp), %xmm0                 # 8-byte Reload
                                        # xmm0 = mem[0],zero
	callq	nova_print_f64@PLT
	xorl	%eax, %eax
	addq	$104, %rsp
	.cfi_def_cfa_offset 56
	popq	%rbx
	.cfi_def_cfa_offset 48
	popq	%r12
	.cfi_def_cfa_offset 40
	popq	%r13
	.cfi_def_cfa_offset 32
	popq	%r14
	.cfi_def_cfa_offset 24
	popq	%r15
	.cfi_def_cfa_offset 16
	popq	%rbp
	.cfi_def_cfa_offset 8
	retq
.Lfunc_end0:
	.size	main, .Lfunc_end0-main
	.cfi_endproc
                                        # -- End function
	.type	nova_text_0,@object             # @nova_text_0
	.section	.rodata,"a",@progbits
nova_text_0:
	.asciz	"step"
	.size	nova_text_0, 5

	.type	nova_source_file_name,@object   # @nova_source_file_name
	.p2align	4, 0x0
nova_source_file_name:
	.asciz	"../../../test/Run/tensor-parallel.nova"
	.size	nova_source_file_name, 39

	.section	".note.GNU-stack","",@progbits
