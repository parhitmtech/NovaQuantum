	.file	"zero.nova"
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
	.quad	0x3fd0000000000000              # double 0.25
.LCPI0_8:
	.quad	0x3f847ae140000000              # double 0.0099999997764825821
	.section	.rodata.cst16,"aM",@progbits,16
	.p2align	4, 0x0
.LCPI0_9:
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
	subq	$120, %rsp
	.cfi_def_cfa_offset 176
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	.cfi_offset %rbp, -16
	xorps	%xmm0, %xmm0
	movups	%xmm0, (%rsp)
	xorl	%ebx, %ebx
	movl	$64, %edx
	movl	$16, %ecx
	movl	$39, %edi
	movl	$2, %esi
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_zeros@PLT
	movq	%rax, %r14
	xorps	%xmm0, %xmm0
	movaps	%xmm0, 32(%rsp)                 # 16-byte Spill
	movsd	.LCPI0_0(%rip), %xmm1           # xmm1 = [3.7000000476837158E-1,0.0E+0]
	movsd	.LCPI0_1(%rip), %xmm0           # xmm0 = [-1.0E+0,0.0E+0]
	movsd	.LCPI0_2(%rip), %xmm2           # xmm2 = [1.0E+0,0.0E+0]
	movsd	.LCPI0_3(%rip), %xmm3           # xmm3 = [-5.0E-1,0.0E+0]
	.p2align	4
.LBB0_1:                                # %.preheader7
                                        # =>This Loop Header: Depth=1
                                        #     Child Loop BB0_2 Depth 2
	xorl	%r15d, %r15d
	movapd	32(%rsp), %xmm4                 # 16-byte Reload
	.p2align	4
.LBB0_2:                                #   Parent Loop BB0_1 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addsd	%xmm1, %xmm4
	movapd	%xmm4, %xmm1
	addsd	%xmm0, %xmm1
	movapd	%xmm2, %xmm0
	cmpltsd	%xmm4, %xmm0
	andpd	%xmm0, %xmm1
	andnpd	%xmm4, %xmm0
	orpd	%xmm1, %xmm0
	movapd	%xmm0, 32(%rsp)                 # 16-byte Spill
	addsd	%xmm3, %xmm0
	xorpd	%xmm1, %xmm1
	movupd	%xmm1, (%rsp)
	movq	$0, 16(%rsp)
	movl	$46, %edi
	movq	%r14, %rsi
	movl	$2, %edx
	movq	%rbx, %rcx
	movq	%r15, %r8
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movaps	32(%rsp), %xmm4                 # 16-byte Reload
	movsd	.LCPI0_0(%rip), %xmm1           # xmm1 = [3.7000000476837158E-1,0.0E+0]
	movsd	.LCPI0_3(%rip), %xmm3           # xmm3 = [-5.0E-1,0.0E+0]
	movsd	.LCPI0_2(%rip), %xmm2           # xmm2 = [1.0E+0,0.0E+0]
	movsd	.LCPI0_1(%rip), %xmm0           # xmm0 = [-1.0E+0,0.0E+0]
	incq	%r15
	cmpq	$16, %r15
	jne	.LBB0_2
# %bb.3:                                #   in Loop: Header=BB0_1 Depth=1
	incq	%rbx
	cmpq	$64, %rbx
	jne	.LBB0_1
# %bb.4:
	xorpd	%xmm1, %xmm1
	movupd	%xmm1, (%rsp)
	xorl	%ebx, %ebx
	movl	$64, %edx
	movl	$1, %ecx
	movl	$47, %edi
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
	movl	$52, %edi
	movq	%rbp, %rsi
	movl	$2, %edx
	movq	%rbx, %rcx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movapd	32(%rsp), %xmm2                 # 16-byte Reload
	incq	%rbx
	cmpq	$64, %rbx
	jne	.LBB0_5
# %bb.6:
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	xorl	%r15d, %r15d
	movl	$16, %edx
	movl	$32, %ecx
	movl	$53, %edi
	movl	$2, %esi
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_zeros@PLT
	movq	%rax, %rbx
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
	movl	$59, %edi
	movq	%rbx, %rsi
	movl	$2, %edx
	movq	%r15, %rcx
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movapd	32(%rsp), %xmm2                 # 16-byte Reload
	movsd	.LCPI0_5(%rip), %xmm1           # xmm1 = [4.3000000715255737E-1,0.0E+0]
	incq	%r12
	cmpq	$32, %r12
	jne	.LBB0_8
# %bb.9:                                #   in Loop: Header=BB0_7 Depth=1
	incq	%r15
	cmpq	$16, %r15
	jne	.LBB0_7
# %bb.10:
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	xorl	%r15d, %r15d
	movl	$32, %edx
	movl	$1, %ecx
	movl	$60, %edi
	movl	$2, %esi
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_zeros@PLT
	movq	%rax, %r12
	movapd	32(%rsp), %xmm1                 # 16-byte Reload
	.p2align	4
.LBB0_11:                               # =>This Inner Loop Header: Depth=1
	addsd	.LCPI0_6(%rip), %xmm1
	movapd	%xmm1, %xmm0
	addsd	.LCPI0_1(%rip), %xmm0
	movsd	.LCPI0_2(%rip), %xmm2           # xmm2 = [1.0E+0,0.0E+0]
	cmpltsd	%xmm1, %xmm2
	andpd	%xmm2, %xmm0
	andnpd	%xmm1, %xmm2
	orpd	%xmm0, %xmm2
	movapd	%xmm2, 32(%rsp)                 # 16-byte Spill
	movapd	%xmm2, %xmm0
	addsd	.LCPI0_3(%rip), %xmm0
	xorpd	%xmm1, %xmm1
	movupd	%xmm1, (%rsp)
	movq	$0, 16(%rsp)
	movl	$65, %edi
	movq	%r12, %rsi
	movl	$2, %edx
	movq	%r15, %rcx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	incq	%r15
	movapd	32(%rsp), %xmm1                 # 16-byte Reload
	cmpq	$32, %r15
	jne	.LBB0_11
# %bb.12:
	movq	%rbx, %rdi
	callq	nova_shard_weight@PLT
	movq	%r12, %rdi
	callq	nova_shard_weight@PLT
	xorl	%r15d, %r15d
	movq	%rbp, 72(%rsp)                  # 8-byte Spill
	movq	%r12, 56(%rsp)                  # 8-byte Spill
	jmp	.LBB0_13
	.p2align	4
.LBB0_17:                               #   in Loop: Header=BB0_13 Depth=1
	movq	%rbx, %rdi
	movsd	.LCPI0_8(%rip), %xmm0           # xmm0 = [9.9999997764825821E-3,0.0E+0]
	callq	nova_adam_step@PLT
	movq	%r12, %rdi
	movsd	.LCPI0_8(%rip), %xmm0           # xmm0 = [9.9999997764825821E-3,0.0E+0]
	callq	nova_adam_step@PLT
	incl	%r15d
	cmpl	$5, %r15d
	movq	72(%rsp), %rbp                  # 8-byte Reload
	je	.LBB0_18
.LBB0_13:                               # =>This Inner Loop Header: Depth=1
	movq	%r15, 32(%rsp)                  # 8-byte Spill
	callq	nova_rank@PLT
	movq	%rax, %r15
	movq	%rax, 104(%rsp)                 # 8-byte Spill
	shlq	$4, %r15
	leaq	16(%r15), %r13
	movl	$72, %edi
	movq	%rbp, %rsi
	movq	%r15, %rdx
	movq	%r13, %rcx
	callq	nova_slice_rows@PLT
	movq	%rax, 80(%rsp)                  # 8-byte Spill
	movl	$72, %edi
	movq	%r14, %rsi
	movq	%r15, %rdx
	movq	%r13, %rcx
	callq	nova_slice_rows@PLT
	movq	%rax, %r13
	movq	%rax, 64(%rsp)                  # 8-byte Spill
	movl	$69, %edi
	movq	%rbx, %rsi
	callq	nova_gather_weight@PLT
	movq	%rax, %r15
	movl	$69, %edi
	movq	%r13, %rsi
	movq	%rax, %rdx
	callq	nova_matmul@PLT
	movq	%rax, %r13
	movq	%rax, 112(%rsp)                 # 8-byte Spill
	movq	%r15, %rdi
	callq	nova_release@PLT
	movl	$69, %edi
	movq	%r13, %rsi
	callq	nova_relu@PLT
	movq	%rax, %r15
	movq	%rax, 96(%rsp)                  # 8-byte Spill
	movl	$70, %edi
	movq	%r12, %rsi
	callq	nova_gather_weight@PLT
	movq	%rax, %r13
	movl	$70, %edi
	movq	%r15, %rsi
	movq	%rax, %rdx
	callq	nova_matmul@PLT
	movq	%rax, %rbp
	movq	%r13, %rdi
	callq	nova_release@PLT
	movl	$70, %edi
	movq	%rbp, %rsi
	callq	nova_sigmoid@PLT
	movq	%rax, %r13
	movq	%rbp, %rdi
	callq	nova_release@PLT
	movl	$71, %edi
	movq	%r13, %rsi
	movq	80(%rsp), %r15                  # 8-byte Reload
	movq	%r15, %rdx
	callq	nova_mse_loss@PLT
	movq	%rax, %rbp
	movl	$72, %edi
	movq	%rax, %rsi
	movsd	.LCPI0_7(%rip), %xmm0           # xmm0 = [2.5E-1,0.0E+0]
	callq	nova_scale@PLT
	movq	%rax, %r12
	movq	%rax, 88(%rsp)                  # 8-byte Spill
	movq	%rbp, %rdi
	callq	nova_release@PLT
	movl	$72, %edi
	movq	%r12, %rsi
	callq	nova_ones_like@PLT
	movq	%rax, %rbp
	movl	$72, %edi
	movq	%rax, %rsi
	movsd	.LCPI0_7(%rip), %xmm0           # xmm0 = [2.5E-1,0.0E+0]
	callq	nova_scale@PLT
	movq	%rax, %r12
	movq	%rbp, %rdi
	callq	nova_release@PLT
	movl	$72, %edi
	movq	%r12, %rsi
	movq	%r13, %rdx
	movq	%r15, %rbp
	movq	%r15, %rcx
	callq	nova_mse_loss_grad@PLT
	movq	%rax, %r15
	movq	%r12, %rdi
	callq	nova_release@PLT
	movq	%rbp, %rdi
	callq	nova_release@PLT
	movl	$72, %edi
	movq	%r15, %rsi
	movq	%r13, %rdx
	callq	nova_sigmoid_grad@PLT
	movq	%rax, %rbp
	movq	%r15, %rdi
	callq	nova_release@PLT
	movq	%r13, %rdi
	callq	nova_release@PLT
	movl	$72, %edi
	movq	56(%rsp), %rsi                  # 8-byte Reload
	callq	nova_gather_weight@PLT
	movq	%rax, %r15
	movl	$72, %edi
	movq	%rbp, %rsi
	movq	96(%rsp), %r13                  # 8-byte Reload
	movq	%r13, %rdx
	movq	%rax, %rcx
	callq	nova_matmul_grad_lhs@PLT
	movq	%rax, %r12
	movq	%r15, %rdi
	callq	nova_release@PLT
	movl	$72, %edi
	movq	%rbp, %rsi
	movq	%r13, %rdx
	movq	56(%rsp), %rcx                  # 8-byte Reload
	callq	nova_matmul_grad_rhs@PLT
	movq	%rax, %r15
	movq	%rbp, %rdi
	movq	88(%rsp), %rbp                  # 8-byte Reload
	callq	nova_release@PLT
	movq	%r13, %rdi
	callq	nova_release@PLT
	movl	$72, %edi
	movq	56(%rsp), %rsi                  # 8-byte Reload
	movq	%r15, %rdx
	callq	nova_accumulate_grad@PLT
	movq	%r15, %rdi
	callq	nova_release@PLT
	movl	$72, %edi
	movq	%r12, %rsi
	movq	112(%rsp), %r13                 # 8-byte Reload
	movq	%r13, %rdx
	callq	nova_relu_grad@PLT
	movq	%rax, %r15
	movq	%r12, %rdi
	callq	nova_release@PLT
	movq	%r13, %rdi
	callq	nova_release@PLT
	movl	$72, %edi
	movq	%r15, %rsi
	movq	64(%rsp), %r13                  # 8-byte Reload
	movq	%r13, %rdx
	movq	%rbx, %rcx
	callq	nova_matmul_grad_rhs@PLT
	movq	%rax, %r12
	movq	%r15, %rdi
	movq	32(%rsp), %r15                  # 8-byte Reload
	callq	nova_release@PLT
	movq	%r13, %rdi
	callq	nova_release@PLT
	movl	$72, %edi
	movq	%rbx, %rsi
	movq	%r12, %rdx
	callq	nova_accumulate_grad@PLT
	movq	%r12, %rdi
	movq	56(%rsp), %r13                  # 8-byte Reload
	callq	nova_release@PLT
	movq	%r13, %r12
	movq	%r13, %rdi
	callq	nova_bucket_add@PLT
	movq	%rbx, %rdi
	callq	nova_bucket_add@PLT
	callq	nova_bucket_start@PLT
	callq	nova_grads_wait@PLT
	movl	$72, %edi
	movq	%rbp, %rsi
	callq	nova_all_reduce@PLT
	movq	104(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %r13
	testq	%rax, %rax
	jne	.LBB0_15
# %bb.14:                               #   in Loop: Header=BB0_13 Depth=1
	leaq	nova_text_0(%rip), %rdi
	callq	nova_print_text_sp@PLT
	movl	%r15d, %edi
	callq	nova_print_i32_sp@PLT
.LBB0_15:                               #   in Loop: Header=BB0_13 Depth=1
	xorps	%xmm0, %xmm0
	movups	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$73, %edi
	movq	%rbp, %rsi
	movl	$2, %edx
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	movsd	%xmm0, 64(%rsp)                 # 8-byte Spill
	movq	%rbp, %rdi
	callq	nova_release@PLT
	testq	%r13, %r13
	jne	.LBB0_17
# %bb.16:                               #   in Loop: Header=BB0_13 Depth=1
	movsd	64(%rsp), %xmm0                 # 8-byte Reload
                                        # xmm0 = mem[0],zero
	callq	nova_print_f64@PLT
	jmp	.LBB0_17
.LBB0_18:
	movq	%rbp, %rdi
	callq	nova_release@PLT
	movq	%r14, %rdi
	callq	nova_release@PLT
	movl	$76, %edi
	movq	%r12, %rsi
	callq	nova_gather_weight@PLT
	movq	%rax, %r14
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$76, %edi
	movq	%rax, %rsi
	movl	$2, %edx
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	movsd	%xmm0, 32(%rsp)                 # 8-byte Spill
	movq	%r14, %rdi
	callq	nova_release@PLT
	callq	nova_rank@PLT
	movq	%rax, %r14
	testq	%rax, %rax
	jne	.LBB0_20
# %bb.19:
	movsd	32(%rsp), %xmm0                 # 8-byte Reload
                                        # xmm0 = mem[0],zero
	callq	nova_print_f64_sp@PLT
.LBB0_20:
	movl	$76, %edi
	movq	%r12, %rsi
	callq	nova_gather_weight@PLT
	movq	%rax, %r15
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$1, %ecx
	movl	$76, %edi
	movq	%rax, %rsi
	movl	$2, %edx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	movsd	%xmm0, 32(%rsp)                 # 8-byte Spill
	movq	%r15, %rdi
	callq	nova_release@PLT
	testq	%r14, %r14
	jne	.LBB0_22
# %bb.21:
	movsd	32(%rsp), %xmm0                 # 8-byte Reload
                                        # xmm0 = mem[0],zero
	callq	nova_print_f64_sp@PLT
.LBB0_22:
	movl	$76, %edi
	movq	%r12, %rsi
	callq	nova_gather_weight@PLT
	movq	%rax, %r15
	movq	%r12, %rdi
	callq	nova_release@PLT
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$2, %ecx
	movl	$76, %edi
	movq	%r15, %rsi
	movl	$2, %edx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	movsd	%xmm0, 32(%rsp)                 # 8-byte Spill
	movq	%r15, %rdi
	callq	nova_release@PLT
	testq	%r14, %r14
	jne	.LBB0_24
# %bb.23:
	movsd	32(%rsp), %xmm0                 # 8-byte Reload
                                        # xmm0 = mem[0],zero
	callq	nova_print_f64@PLT
.LBB0_24:
	movl	$77, %edi
	movq	%rbx, %rsi
	callq	nova_gather_weight@PLT
	movq	%rax, %r15
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$77, %edi
	movq	%rax, %rsi
	movl	$2, %edx
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	movsd	%xmm0, 32(%rsp)                 # 8-byte Spill
	movq	%r15, %rdi
	callq	nova_release@PLT
	testq	%r14, %r14
	jne	.LBB0_26
# %bb.25:
	movsd	32(%rsp), %xmm0                 # 8-byte Reload
                                        # xmm0 = mem[0],zero
	callq	nova_print_f64_sp@PLT
.LBB0_26:
	movl	$77, %edi
	movq	%rbx, %rsi
	callq	nova_gather_weight@PLT
	movq	%rax, %r15
	movq	%rbx, %rdi
	callq	nova_release@PLT
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$3, %ecx
	movl	$7, %r8d
	movl	$77, %edi
	movq	%r15, %rsi
	movl	$2, %edx
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	movsd	%xmm0, 32(%rsp)                 # 8-byte Spill
	movq	%r15, %rdi
	callq	nova_release@PLT
	testq	%r14, %r14
	jne	.LBB0_28
# %bb.27:
	movsd	32(%rsp), %xmm0                 # 8-byte Reload
                                        # xmm0 = mem[0],zero
	callq	nova_print_f64@PLT
.LBB0_28:
	xorl	%eax, %eax
	addq	$120, %rsp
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
	movl	$3, %edi
	callq	nova_set_zero@PLT
	movq	nova_rank_main@GOTPCREL(%rip), %rsi
	movl	$4, %edi
	popq	%rax
	.cfi_def_cfa_offset 8
	jmp	nova_spmd@PLT                   # TAILCALL
.Lfunc_end1:
	.size	main, .Lfunc_end1-main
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
	.asciz	"../../../test/Run/zero.nova"
	.size	nova_source_file_name, 28

	.section	".note.GNU-stack","",@progbits
