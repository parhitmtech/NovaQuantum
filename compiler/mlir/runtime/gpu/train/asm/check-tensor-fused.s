	.file	"tensor-parallel.nova"
	.section	.rodata.cst8,"aM",@progbits,8
	.p2align	3, 0x0                          # -- Begin function nova_rank_main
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
	.quad	0x4000000000000000              # double 2
.LCPI0_10:
	.quad	0x3f847ae140000000              # double 0.0099999997764825821
	.section	.rodata.cst16,"aM",@progbits,16
	.p2align	4, 0x0
.LCPI0_11:
	.zero	16
	.text
	.globl	nova_rank_main
	.p2align	4
	.type	nova_rank_main,@function
nova_rank_main:                         # @nova_rank_main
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
	movq	%rax, %rbp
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
	movq	%rbp, %rsi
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
	movq	%rax, %r15
	movsd	.LCPI0_5(%rip), %xmm1           # xmm1 = [4.3000000715255737E-1,0.0E+0]
	.p2align	4
.LBB0_7:                                # %.preheader
                                        # =>This Loop Header: Depth=1
                                        #     Child Loop BB0_8 Depth 2
	xorl	%r12d, %r12d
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
	movq	%r15, %rsi
	movl	$2, %edx
	movq	%r14, %rcx
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movapd	32(%rsp), %xmm2                 # 16-byte Reload
	movsd	.LCPI0_5(%rip), %xmm1           # xmm1 = [4.3000000715255737E-1,0.0E+0]
	incq	%r12
	cmpq	$32, %r12
	jne	.LBB0_8
# %bb.9:                                #   in Loop: Header=BB0_7 Depth=1
	incq	%r14
	cmpq	$16, %r14
	jne	.LBB0_7
# %bb.10:
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	xorl	%r12d, %r12d
	movl	$32, %edx
	movl	$1, %ecx
	movl	$49, %edi
	movl	$2, %esi
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_zeros@PLT
	movq	%rax, %r14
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
	movq	%r14, %rsi
	movl	$2, %edx
	movq	%r12, %rcx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	incq	%r12
	cmpq	$32, %r12
	jne	.LBB0_11
# %bb.12:
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	xorl	%r13d, %r13d
	movl	$1, %edx
	movl	$32, %ecx
	movl	$55, %edi
	movl	$2, %esi
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_zeros@PLT
	movq	%rax, %r12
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
	movq	%r13, %r8
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	incq	%r13
	movapd	32(%rsp), %xmm1                 # 16-byte Reload
	cmpq	$32, %r13
	jne	.LBB0_13
# %bb.14:
	movl	$1, %edx
	movl	$61, %edi
	movq	%r15, %rsi
	callq	nova_tp_slice@PLT
	movq	%rax, 56(%rsp)                  # 8-byte Spill
	movq	%r15, %rdi
	callq	nova_release@PLT
	movl	$1, %edx
	movl	$63, %edi
	movq	%r12, %rsi
	callq	nova_tp_slice@PLT
	movq	%rax, %r13
	movq	%r12, %rdi
	movq	56(%rsp), %r12                  # 8-byte Reload
	callq	nova_release@PLT
	movq	$0, 32(%rsp)                    # 8-byte Folded Spill
	movl	$64, %edi
	movq	%r14, %rsi
	xorl	%edx, %edx
	callq	nova_tp_slice@PLT
	movq	%rax, %r15
	movq	%r14, %rdi
	callq	nova_release@PLT
	movq	%rbp, 72(%rsp)                  # 8-byte Spill
	movq	%r13, 64(%rsp)                  # 8-byte Spill
	jmp	.LBB0_15
	.p2align	4
.LBB0_19:                               #   in Loop: Header=BB0_15 Depth=1
	movq	%r12, %rdi
	movsd	.LCPI0_10(%rip), %xmm0          # xmm0 = [9.9999997764825821E-3,0.0E+0]
	callq	nova_adam_step@PLT
	movq	%r13, %rdi
	movsd	.LCPI0_10(%rip), %xmm0          # xmm0 = [9.9999997764825821E-3,0.0E+0]
	callq	nova_adam_step@PLT
	movq	%rbp, %r15
	movq	%rbp, %rdi
	movsd	.LCPI0_10(%rip), %xmm0          # xmm0 = [9.9999997764825821E-3,0.0E+0]
	callq	nova_adam_step@PLT
	movq	32(%rsp), %rax                  # 8-byte Reload
	incl	%eax
	movq	%rax, 32(%rsp)                  # 8-byte Spill
	cmpl	$3, %eax
	movq	72(%rsp), %rbp                  # 8-byte Reload
	je	.LBB0_20
.LBB0_15:                               # =>This Inner Loop Header: Depth=1
	movl	$66, %edi
	movq	%rbx, %rsi
	movq	%r12, %rdx
	callq	nova_matmul@PLT
	movq	%rax, 48(%rsp)                  # 8-byte Spill
	movl	$66, %edi
	movq	%rax, %rsi
	movq	%r13, %rdx
	callq	nova_add@PLT
	movq	%rax, 88(%rsp)                  # 8-byte Spill
	movl	$66, %edi
	movq	%rax, %rsi
	callq	nova_relu@PLT
	movq	%rax, %r13
	movl	$67, %edi
	movq	%rax, %rsi
	movq	%r15, %rdx
	callq	nova_matmul@PLT
	movq	%rax, %r14
	movl	$67, %edi
	movq	%rax, %rsi
	callq	nova_tp_all_reduce@PLT
	movq	%r15, %r12
	movq	%rax, %r15
	movq	%r14, %rdi
	callq	nova_release@PLT
	movl	$67, %edi
	movq	%r15, %rsi
	callq	nova_sigmoid@PLT
	movq	%rax, %r14
	movq	%r15, %rdi
	callq	nova_release@PLT
	movl	$68, %edi
	movq	%r14, %rsi
	movq	%rbp, %rdx
	callq	nova_mse_loss@PLT
	movl	$69, %edi
	movq	%rax, 96(%rsp)                  # 8-byte Spill
	movq	%rax, %rsi
	callq	nova_ones_like@PLT
	movq	%rax, %r15
	movq	%r14, %rdi
	callq	nova_kernel_size@PLT
	xorps	%xmm0, %xmm0
	cvtsi2sd	%rax, %xmm0
	movsd	.LCPI0_9(%rip), %xmm1           # xmm1 = [2.0E+0,0.0E+0]
	divsd	%xmm0, %xmm1
	movsd	%xmm1, 80(%rsp)                 # 8-byte Spill
	movq	%r15, %rdi
	callq	nova_kernel_tensor@PLT
	movq	%r14, %rdi
	callq	nova_kernel_tensor@PLT
	movq	%rbp, %rdi
	callq	nova_kernel_tensor@PLT
	movsd	80(%rsp), %xmm0                 # 8-byte Reload
                                        # xmm0 = mem[0],zero
	callq	nova_kernel_number@PLT
	movl	$69, %edi
	movq	%r14, %rsi
	movq	nova_kernel_0@GOTPCREL(%rip), %rdx
	leaq	nova_kernels_ptx(%rip), %rcx
	leaq	nova_kernel_0_name(%rip), %r8
	callq	nova_kernel_run@PLT
	movq	%rax, %rbp
	movq	%r15, %rdi
	callq	nova_release@PLT
	movq	%r14, %rdi
	callq	nova_release@PLT
	movl	$69, %edi
	movq	%rbp, %rsi
	movq	%r13, %rdx
	movq	%r12, %rcx
	callq	nova_matmul_grad_lhs@PLT
	movq	%rax, %r14
	movl	$69, %edi
	movq	%rbp, %rsi
	movq	%r13, %rdx
	movq	%r12, %rcx
	callq	nova_matmul_grad_rhs@PLT
	movq	%rax, %r15
	movq	%rbp, %rdi
	callq	nova_release@PLT
	movq	%r13, %rdi
	movq	64(%rsp), %r13                  # 8-byte Reload
	callq	nova_release@PLT
	movl	$69, %edi
	movq	%r12, %rbp
	movq	%r12, %rsi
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
	movq	48(%rsp), %r12                  # 8-byte Reload
	movq	%r12, %rdx
	callq	nova_sum_to@PLT
	movq	%rax, %r14
	movq	%r12, %rdi
	callq	nova_release@PLT
	movl	$69, %edi
	movq	%r15, %rsi
	movq	%r13, %rdx
	callq	nova_sum_to@PLT
	movq	%rax, %r12
	movq	%r15, %rdi
	callq	nova_release@PLT
	movl	$69, %edi
	movq	%r13, %rsi
	movq	%r12, %rdx
	callq	nova_accumulate_grad@PLT
	movq	%r12, %rdi
	movq	56(%rsp), %r12                  # 8-byte Reload
	callq	nova_release@PLT
	movl	$69, %edi
	movq	%r14, %rsi
	movq	%rbx, %rdx
	movq	%r12, %rcx
	callq	nova_matmul_grad_rhs@PLT
	movq	%rax, %r15
	movq	%r14, %rdi
	callq	nova_release@PLT
	movl	$69, %edi
	movq	%r12, %rsi
	movq	%r15, %rdx
	callq	nova_accumulate_grad@PLT
	movq	%r15, %rdi
	callq	nova_release@PLT
	callq	nova_rank@PLT
	movq	%rax, %r14
	testq	%rax, %rax
	jne	.LBB0_17
# %bb.16:                               #   in Loop: Header=BB0_15 Depth=1
	leaq	nova_text_0(%rip), %rdi
	callq	nova_print_text_sp@PLT
	movq	32(%rsp), %rdi                  # 8-byte Reload
                                        # kill: def $edi killed $edi killed $rdi
	callq	nova_print_i32_sp@PLT
.LBB0_17:                               #   in Loop: Header=BB0_15 Depth=1
	xorps	%xmm0, %xmm0
	movups	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$70, %edi
	movq	96(%rsp), %r15                  # 8-byte Reload
	movq	%r15, %rsi
	movl	$2, %edx
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	movsd	%xmm0, 48(%rsp)                 # 8-byte Spill
	movq	%r15, %rdi
	callq	nova_release@PLT
	testq	%r14, %r14
	jne	.LBB0_19
# %bb.18:                               #   in Loop: Header=BB0_15 Depth=1
	movsd	48(%rsp), %xmm0                 # 8-byte Reload
                                        # xmm0 = mem[0],zero
	callq	nova_print_f64@PLT
	jmp	.LBB0_19
.LBB0_20:
	movq	%rbp, %rdi
	callq	nova_release@PLT
	movq	%rbx, %rdi
	callq	nova_release@PLT
	movl	$74, %edi
	movq	%r15, %rsi
	xorl	%edx, %edx
	callq	nova_tp_all_gather@PLT
	movq	%rax, %r14
	movq	%r15, %rdi
	callq	nova_release@PLT
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$74, %edi
	movq	%r14, %rsi
	movl	$2, %edx
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	movsd	%xmm0, 32(%rsp)                 # 8-byte Spill
	callq	nova_rank@PLT
	movq	%rax, %rbx
	testq	%rax, %rax
	je	.LBB0_22
# %bb.21:
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$1, %ecx
	movl	$74, %edi
	movq	%r14, %rsi
	movl	$2, %edx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	jmp	.LBB0_23
.LBB0_22:
	movsd	32(%rsp), %xmm0                 # 8-byte Reload
                                        # xmm0 = mem[0],zero
	callq	nova_print_f64_sp@PLT
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$1, %ecx
	movl	$74, %edi
	movq	%r14, %rsi
	movl	$2, %edx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	callq	nova_print_f64_sp@PLT
.LBB0_23:
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$2, %ecx
	movl	$74, %edi
	movq	%r14, %rsi
	movl	$2, %edx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	movsd	%xmm0, 32(%rsp)                 # 8-byte Spill
	movq	%r14, %rdi
	callq	nova_release@PLT
	testq	%rbx, %rbx
	jne	.LBB0_25
# %bb.24:
	movsd	32(%rsp), %xmm0                 # 8-byte Reload
                                        # xmm0 = mem[0],zero
	callq	nova_print_f64@PLT
.LBB0_25:
	movl	$1, %edx
	movl	$75, %edi
	movq	%r12, %rsi
	callq	nova_tp_all_gather@PLT
	movq	%rax, %r14
	movq	%r12, %rdi
	callq	nova_release@PLT
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$75, %edi
	movq	%r14, %rsi
	movl	$2, %edx
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	testq	%rbx, %rbx
	jne	.LBB0_27
# %bb.26:
	callq	nova_print_f64_sp@PLT
.LBB0_27:
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$3, %ecx
	movl	$7, %r8d
	movl	$75, %edi
	movq	%r14, %rsi
	movl	$2, %edx
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	movsd	%xmm0, 32(%rsp)                 # 8-byte Spill
	movq	%r14, %rdi
	callq	nova_release@PLT
	testq	%rbx, %rbx
	jne	.LBB0_29
# %bb.28:
	movsd	32(%rsp), %xmm0                 # 8-byte Reload
                                        # xmm0 = mem[0],zero
	callq	nova_print_f64_sp@PLT
.LBB0_29:
	movl	$1, %edx
	movl	$75, %edi
	movq	%r13, %rsi
	callq	nova_tp_all_gather@PLT
	movq	%rax, %r14
	movq	%r13, %rdi
	callq	nova_release@PLT
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$5, %r8d
	movl	$75, %edi
	movq	%r14, %rsi
	movl	$2, %edx
	xorl	%ecx, %ecx
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	movsd	%xmm0, 32(%rsp)                 # 8-byte Spill
	movq	%r14, %rdi
	callq	nova_release@PLT
	testq	%rbx, %rbx
	jne	.LBB0_31
# %bb.30:
	movsd	32(%rsp), %xmm0                 # 8-byte Reload
                                        # xmm0 = mem[0],zero
	callq	nova_print_f64@PLT
.LBB0_31:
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
	.size	nova_rank_main, .Lfunc_end0-nova_rank_main
	.cfi_endproc
                                        # -- End function
	.section	.rodata.cst16,"aM",@progbits,16
	.p2align	4, 0x0                          # -- Begin function nova_kernel_0
.LCPI1_0:
	.quad	0x3ff0000000000000              # double 1
	.quad	0x3ff0000000000000              # double 1
	.section	.rodata.cst8,"aM",@progbits,8
	.p2align	3, 0x0
.LCPI1_1:
	.quad	0x3ff0000000000000              # double 1
	.text
	.globl	nova_kernel_0
	.p2align	4
	.type	nova_kernel_0,@function
nova_kernel_0:                          # @nova_kernel_0
# %bb.0:
	movq	%rsi, %r9
	subq	%rdi, %r9
	jle	.LBB1_14
# %bb.1:                                # %.lr.ph.preheader
	pushq	%r14
	pushq	%rbx
	movq	16(%rdx), %rax
	movq	24(%rdx), %r10
	movq	40(%rdx), %rcx
	movq	56(%rdx), %r8
	movsd	72(%rdx), %xmm0                 # xmm0 = mem[0],zero
	mulsd	(%r10), %xmm0
	cmpq	$4, %r9
	jb	.LBB1_2
# %bb.3:                                # %vector.memcheck
	movq	%rax, %rdx
	subq	%rcx, %rdx
	cmpq	$32, %rdx
	setb	%dl
	movq	%rax, %r10
	subq	%r8, %r10
	cmpq	$32, %r10
	setb	%r10b
	orb	%dl, %r10b
	je	.LBB1_5
.LBB1_2:
	movq	%rdi, %rdx
.LBB1_8:                                # %.lr.ph.preheader5
	movl	%esi, %r9d
	subl	%edx, %r9d
	leaq	1(%rdx), %rdi
	testb	$1, %r9b
	je	.LBB1_10
# %bb.9:                                # %.lr.ph.prol
	movsd	(%rcx,%rdx,8), %xmm1            # xmm1 = mem[0],zero
	movapd	%xmm1, %xmm2
	subsd	(%r8,%rdx,8), %xmm2
	mulsd	%xmm0, %xmm2
	mulsd	%xmm1, %xmm2
	movsd	.LCPI1_1(%rip), %xmm3           # xmm3 = [1.0E+0,0.0E+0]
	subsd	%xmm1, %xmm3
	mulsd	%xmm2, %xmm3
	movsd	%xmm3, (%rax,%rdx,8)
	movq	%rdi, %rdx
.LBB1_10:                               # %.lr.ph.prol.loopexit
	cmpq	%rdi, %rsi
	je	.LBB1_13
# %bb.11:                               # %.lr.ph.preheader6
	movsd	.LCPI1_1(%rip), %xmm1           # xmm1 = [1.0E+0,0.0E+0]
	.p2align	4
.LBB1_12:                               # %.lr.ph
                                        # =>This Inner Loop Header: Depth=1
	movsd	(%rcx,%rdx,8), %xmm2            # xmm2 = mem[0],zero
	movapd	%xmm2, %xmm3
	subsd	(%r8,%rdx,8), %xmm3
	mulsd	%xmm0, %xmm3
	mulsd	%xmm2, %xmm3
	movapd	%xmm1, %xmm4
	subsd	%xmm2, %xmm4
	mulsd	%xmm3, %xmm4
	movsd	%xmm4, (%rax,%rdx,8)
	movsd	8(%rcx,%rdx,8), %xmm2           # xmm2 = mem[0],zero
	movapd	%xmm2, %xmm3
	subsd	8(%r8,%rdx,8), %xmm3
	mulsd	%xmm0, %xmm3
	mulsd	%xmm2, %xmm3
	movapd	%xmm1, %xmm4
	subsd	%xmm2, %xmm4
	mulsd	%xmm3, %xmm4
	movsd	%xmm4, 8(%rax,%rdx,8)
	addq	$2, %rdx
	cmpq	%rdx, %rsi
	jne	.LBB1_12
	jmp	.LBB1_13
.LBB1_5:                                # %vector.ph
	movq	%r9, %r10
	andq	$-4, %r10
	leaq	(%rdi,%r10), %rdx
	movapd	%xmm0, %xmm1
	unpcklpd	%xmm0, %xmm1                    # xmm1 = xmm1[0],xmm0[0]
	leaq	(%rcx,%rdi,8), %r11
	addq	$16, %r11
	leaq	(%r8,%rdi,8), %rbx
	addq	$16, %rbx
	leaq	(%rax,%rdi,8), %rdi
	addq	$16, %rdi
	xorl	%r14d, %r14d
	movapd	.LCPI1_0(%rip), %xmm2           # xmm2 = [1.0E+0,1.0E+0]
	.p2align	4
.LBB1_6:                                # %vector.body
                                        # =>This Inner Loop Header: Depth=1
	movupd	-16(%r11,%r14,8), %xmm3
	movupd	(%r11,%r14,8), %xmm4
	movupd	-16(%rbx,%r14,8), %xmm5
	movupd	(%rbx,%r14,8), %xmm6
	movapd	%xmm3, %xmm7
	subpd	%xmm5, %xmm7
	movapd	%xmm4, %xmm5
	subpd	%xmm6, %xmm5
	mulpd	%xmm1, %xmm7
	mulpd	%xmm1, %xmm5
	mulpd	%xmm3, %xmm7
	mulpd	%xmm4, %xmm5
	movapd	%xmm2, %xmm6
	subpd	%xmm3, %xmm6
	mulpd	%xmm7, %xmm6
	movapd	%xmm2, %xmm3
	subpd	%xmm4, %xmm3
	mulpd	%xmm5, %xmm3
	movupd	%xmm6, -16(%rdi,%r14,8)
	movupd	%xmm3, (%rdi,%r14,8)
	addq	$4, %r14
	cmpq	%r14, %r10
	jne	.LBB1_6
# %bb.7:                                # %middle.block
	cmpq	%r10, %r9
	jne	.LBB1_8
.LBB1_13:
	popq	%rbx
	popq	%r14
.LBB1_14:                               # %._crit_edge
	retq
.Lfunc_end1:
	.size	nova_kernel_0, .Lfunc_end1-nova_kernel_0
                                        # -- End function
	.globl	main                            # -- Begin function main
	.p2align	4
	.type	main,@function
main:                                   # @main
	.cfi_startproc
# %bb.0:
	pushq	%rax
	.cfi_def_cfa_offset 16
	leaq	nova_source_file_name(%rip), %rdi
	callq	nova_set_source_file@PLT
	movq	nova_rank_main@GOTPCREL(%rip), %rsi
	movl	$4, %edi
	popq	%rax
	.cfi_def_cfa_offset 8
	jmp	nova_spmd@PLT                   # TAILCALL
.Lfunc_end2:
	.size	main, .Lfunc_end2-main
	.cfi_endproc
                                        # -- End function
	.type	nova_text_0,@object             # @nova_text_0
	.section	.rodata,"a",@progbits
nova_text_0:
	.asciz	"step"
	.size	nova_text_0, 5

	.type	nova_kernel_0_name,@object      # @nova_kernel_0_name
nova_kernel_0_name:
	.asciz	"nova_kernel_0"
	.size	nova_kernel_0_name, 14

	.type	nova_kernels_ptx,@object        # @nova_kernels_ptx
	.p2align	4, 0x0
nova_kernels_ptx:
	.asciz	"//\n// Generated by LLVM NVPTX Back-End\n//\n\n.version 7.0\n.target sm_80\n.address_size 64\n\n\t// .globl\tnova_kernel_0\n\n.visible .entry nova_kernel_0(\n\t.param .u64 nova_kernel_0_param_0,\n\t.param .u64 nova_kernel_0_param_1,\n\t.param .u64 .ptr .align 1 nova_kernel_0_param_2,\n\t.param .u64 .ptr .align 1 nova_kernel_0_param_3,\n\t.param .u64 nova_kernel_0_param_4,\n\t.param .u64 .ptr .align 1 nova_kernel_0_param_5,\n\t.param .u64 nova_kernel_0_param_6,\n\t.param .u64 .ptr .align 1 nova_kernel_0_param_7,\n\t.param .u64 nova_kernel_0_param_8,\n\t.param .f64 nova_kernel_0_param_9\n)\n{\n\t.reg .pred \t%p<3>;\n\t.reg .b32 \t%r<5>;\n\t.reg .b64 \t%rd<25>;\n\t.reg .f64 \t%fd<12>;\n\n\tld.param.u64 \t%rd12, [nova_kernel_0_param_0];\n\tld.param.u64 \t%rd13, [nova_kernel_0_param_7];\n\tcvta.to.global.u64 \t%rd1, %rd13;\n\tld.param.u64 \t%rd14, [nova_kernel_0_param_5];\n\tcvta.to.global.u64 \t%rd2, %rd14;\n\tld.param.u64 \t%rd15, [nova_kernel_0_param_2];\n\tld.param.u64 \t%rd16, [nova_kernel_0_param_3];\n\tcvta.to.global.u64 \t%rd17, %rd16;\n\tcvta.to.global.u64 \t%rd3, %rd15;\n\tmov.u32 \t%r1, %ctaid.x;\n\tmov.u32 \t%r2, %ntid.x;\n\tmov.u32 \t%r3, %tid.x;\n\tcvt.u64.u32 \t%rd18, %r3;\n\tmul.wide.u32 \t%rd19, %r1, %r2;\n\tadd.s64 \t%rd23, %rd19, %rd18;\n\tsetp.ge.s64 \t%p1, %rd23, %rd12;\n\t@%p1 bra \t$L__BB0_3;\n\tld.param.f64 \t%fd2, [nova_kernel_0_param_9];\n\tmov.u32 \t%r4, %nctaid.x;\n\tmul.wide.u32 \t%rd5, %r4, %r2;\n\tld.global.f64 \t%fd3, [%rd17];\n\tmul.rn.f64 \t%fd1, %fd2, %fd3;\n\tshl.b64 \t%rd24, %rd23, 3;\n\tshl.b64 \t%rd7, %rd5, 3;\n$L__BB0_2:\n\tadd.s64 \t%rd20, %rd2, %rd24;\n\tld.global.f64 \t%fd4, [%rd20];\n\tadd.s64 \t%rd21, %rd1, %rd24;\n\tld.global.f64 \t%fd5, [%rd21];\n\tsub.rn.f64 \t%fd6, %fd4, %fd5;\n\tmul.rn.f64 \t%fd7, %fd1, %fd6;\n\tmul.rn.f64 \t%fd8, %fd4, %fd7;\n\tmov.f64 \t%fd9, 0d3FF0000000000000;\n\tsub.rn.f64 \t%fd10, %fd9, %fd4;\n\tmul.rn.f64 \t%fd11, %fd10, %fd8;\n\tadd.s64 \t%rd22, %rd3, %rd24;\n\tst.global.f64 \t[%rd22], %fd11;\n\tadd.s64 \t%rd24, %rd24, %rd7;\n\tadd.s64 \t%rd23, %rd23, %rd5;\n\tsetp.lt.s64 \t%p2, %rd23, %rd12;\n\t@%p2 bra \t$L__BB0_2;\n$L__BB0_3:\n\tret;\n\n}\n"
	.size	nova_kernels_ptx, 1976

	.type	nova_source_file_name,@object   # @nova_source_file_name
	.p2align	4, 0x0
nova_source_file_name:
	.asciz	"../../../test/Run/tensor-parallel.nova"
	.size	nova_source_file_name, 39

	.section	".note.GNU-stack","",@progbits
