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
	.quad	0x4000000000000000              # double 2
.LCPI0_9:
	.quad	0x3f847ae140000000              # double 0.0099999997764825821
	.section	.rodata.cst16,"aM",@progbits,16
	.p2align	4, 0x0
.LCPI0_10:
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
	movq	%rax, %r13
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
	movq	%r13, %rsi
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
	movq	%rax, %rbp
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
	movq	%rbp, %rsi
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
	movq	%rbp, %rdi
	callq	nova_shard_weight@PLT
	xorl	%r15d, %r15d
	movq	%r13, 64(%rsp)                  # 8-byte Spill
	movq	%rbp, 48(%rsp)                  # 8-byte Spill
	jmp	.LBB0_13
	.p2align	4
.LBB0_17:                               #   in Loop: Header=BB0_13 Depth=1
	movq	%rbx, %rdi
	movsd	.LCPI0_9(%rip), %xmm0           # xmm0 = [9.9999997764825821E-3,0.0E+0]
	callq	nova_adam_step@PLT
	movq	%rbp, %rdi
	movsd	.LCPI0_9(%rip), %xmm0           # xmm0 = [9.9999997764825821E-3,0.0E+0]
	callq	nova_adam_step@PLT
	incl	%r15d
	cmpl	$5, %r15d
	movq	64(%rsp), %r13                  # 8-byte Reload
	je	.LBB0_18
.LBB0_13:                               # =>This Inner Loop Header: Depth=1
	movq	%r15, 32(%rsp)                  # 8-byte Spill
	callq	nova_rank@PLT
	movq	%rax, %r15
	movq	%rax, 112(%rsp)                 # 8-byte Spill
	shlq	$4, %r15
	leaq	16(%r15), %r12
	movl	$72, %edi
	movq	%r13, %rsi
	movq	%r15, %rdx
	movq	%r12, %rcx
	callq	nova_slice_rows@PLT
	movq	%rax, 80(%rsp)                  # 8-byte Spill
	movl	$72, %edi
	movq	%r14, %rsi
	movq	%r15, %rdx
	movq	%r12, %rcx
	callq	nova_slice_rows@PLT
	movq	%rax, %r12
	movq	%rax, 56(%rsp)                  # 8-byte Spill
	movl	$69, %edi
	movq	%rbx, %rsi
	callq	nova_gather_weight@PLT
	movq	%rax, %r15
	movl	$69, %edi
	movq	%r12, %rsi
	movq	%rax, %rdx
	callq	nova_matmul@PLT
	movq	%rax, %r12
	movq	%rax, 104(%rsp)                 # 8-byte Spill
	movq	%r15, %rdi
	callq	nova_release@PLT
	movl	$69, %edi
	movq	%r12, %rsi
	callq	nova_relu@PLT
	movq	%rax, %r15
	movq	%rax, 96(%rsp)                  # 8-byte Spill
	movl	$70, %edi
	movq	%rbp, %rsi
	callq	nova_gather_weight@PLT
	movq	%rax, %r12
	movl	$70, %edi
	movq	%r15, %rsi
	movq	%rax, %rdx
	callq	nova_matmul@PLT
	movq	%rax, %rbp
	movq	%r12, %rdi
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
	movq	%rax, %r12
	movl	$72, %edi
	movq	%rax, %rsi
	movsd	.LCPI0_7(%rip), %xmm0           # xmm0 = [2.5E-1,0.0E+0]
	callq	nova_scale@PLT
	movq	%rax, %rbp
	movq	%rax, 88(%rsp)                  # 8-byte Spill
	movq	%r12, %rdi
	callq	nova_release@PLT
	movl	$72, %edi
	movq	%rbp, %rsi
	callq	nova_ones_like@PLT
	movq	%rax, %rbp
	movl	$72, %edi
	movq	%rax, %rsi
	movsd	.LCPI0_7(%rip), %xmm0           # xmm0 = [2.5E-1,0.0E+0]
	callq	nova_scale@PLT
	movq	%rax, %r12
	movq	%rbp, %rdi
	callq	nova_release@PLT
	movq	%r13, %rdi
	callq	nova_kernel_size@PLT
	xorps	%xmm0, %xmm0
	cvtsi2sd	%rax, %xmm0
	movsd	.LCPI0_8(%rip), %xmm1           # xmm1 = [2.0E+0,0.0E+0]
	divsd	%xmm0, %xmm1
	movsd	%xmm1, 72(%rsp)                 # 8-byte Spill
	movq	%r12, %rdi
	callq	nova_kernel_tensor@PLT
	movq	%r13, %rdi
	callq	nova_kernel_tensor@PLT
	movq	%r15, %rdi
	callq	nova_kernel_tensor@PLT
	movsd	72(%rsp), %xmm0                 # 8-byte Reload
                                        # xmm0 = mem[0],zero
	callq	nova_kernel_number@PLT
	movl	$72, %edi
	movq	%r13, %rsi
	movq	nova_kernel_0@GOTPCREL(%rip), %rdx
	leaq	nova_kernels_ptx(%rip), %rcx
	leaq	nova_kernel_0_name(%rip), %r8
	callq	nova_kernel_run@PLT
	movq	%rax, %rbp
	movq	%r12, %rdi
	callq	nova_release@PLT
	movq	%r13, %rdi
	callq	nova_release@PLT
	movq	%r15, %rdi
	callq	nova_release@PLT
	movl	$72, %edi
	movq	48(%rsp), %rsi                  # 8-byte Reload
	callq	nova_gather_weight@PLT
	movq	%rax, %r13
	movl	$72, %edi
	movq	%rbp, %rsi
	movq	96(%rsp), %r15                  # 8-byte Reload
	movq	%r15, %rdx
	movq	%rax, %rcx
	callq	nova_matmul_grad_lhs@PLT
	movq	%rax, %r12
	movq	%r13, %rdi
	callq	nova_release@PLT
	movl	$72, %edi
	movq	%rbp, %rsi
	movq	%r15, %rdx
	movq	48(%rsp), %rcx                  # 8-byte Reload
	callq	nova_matmul_grad_rhs@PLT
	movq	%rax, %r13
	movq	%rbp, %rdi
	callq	nova_release@PLT
	movq	%r15, %rdi
	callq	nova_release@PLT
	movl	$72, %edi
	movq	48(%rsp), %rsi                  # 8-byte Reload
	movq	%r13, %rdx
	callq	nova_accumulate_grad@PLT
	movq	%r13, %rdi
	movq	88(%rsp), %r13                  # 8-byte Reload
	callq	nova_release@PLT
	movl	$72, %edi
	movq	%r12, %rsi
	movq	104(%rsp), %rbp                 # 8-byte Reload
	movq	%rbp, %rdx
	callq	nova_relu_grad@PLT
	movq	%rax, %r15
	movq	%r12, %rdi
	callq	nova_release@PLT
	movq	%rbp, %rdi
	callq	nova_release@PLT
	movl	$72, %edi
	movq	%r15, %rsi
	movq	56(%rsp), %rbp                  # 8-byte Reload
	movq	%rbp, %rdx
	movq	%rbx, %rcx
	callq	nova_matmul_grad_rhs@PLT
	movq	%rax, %r12
	movq	%r15, %rdi
	movq	32(%rsp), %r15                  # 8-byte Reload
	callq	nova_release@PLT
	movq	%rbp, %rdi
	callq	nova_release@PLT
	movl	$72, %edi
	movq	%rbx, %rsi
	movq	%r12, %rdx
	callq	nova_accumulate_grad@PLT
	movq	%r12, %rdi
	movq	112(%rsp), %r12                 # 8-byte Reload
	callq	nova_release@PLT
	movq	48(%rsp), %rdi                  # 8-byte Reload
	movq	%rdi, %rbp
	callq	nova_bucket_add@PLT
	movq	%rbx, %rdi
	callq	nova_bucket_add@PLT
	callq	nova_bucket_start@PLT
	callq	nova_grads_wait@PLT
	movl	$72, %edi
	movq	%r13, %rsi
	callq	nova_all_reduce@PLT
	testq	%r12, %r12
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
	movq	%r13, %rsi
	movl	$2, %edx
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	movsd	%xmm0, 56(%rsp)                 # 8-byte Spill
	movq	%r13, %rdi
	callq	nova_release@PLT
	testq	%r12, %r12
	jne	.LBB0_17
# %bb.16:                               #   in Loop: Header=BB0_13 Depth=1
	movsd	56(%rsp), %xmm0                 # 8-byte Reload
                                        # xmm0 = mem[0],zero
	callq	nova_print_f64@PLT
	jmp	.LBB0_17
.LBB0_18:
	movq	%r13, %rdi
	callq	nova_release@PLT
	movq	%r14, %rdi
	callq	nova_release@PLT
	movl	$76, %edi
	movq	%rbp, %rsi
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
	movq	%rbp, %rsi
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
	movq	%rbp, %rsi
	callq	nova_gather_weight@PLT
	movq	%rax, %r15
	movq	%rbp, %rdi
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
	movl	$3, %edi
	callq	nova_set_zero@PLT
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
	.asciz	"../../../test/Run/zero.nova"
	.size	nova_source_file_name, 28

	.section	".note.GNU-stack","",@progbits
