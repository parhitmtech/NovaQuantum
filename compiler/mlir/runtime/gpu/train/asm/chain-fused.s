	.file	"chain.nova"
	.section	.rodata.cst8,"aM",@progbits,8
	.p2align	3, 0x0                          # -- Begin function step
.LCPI0_0:
	.quad	0x3ff8000000000000              # double 1.5
.LCPI0_1:
	.quad	0x3fb99999a0000000              # double 0.10000000149011612
.LCPI0_2:
	.quad	0x3fd0000000000000              # double 0.25
.LCPI0_3:
	.quad	0x3fecccccc0000000              # double 0.89999997615814208
	.text
	.globl	step
	.p2align	4
	.type	step,@function
step:                                   # @step
	.cfi_startproc
# %bb.0:
	pushq	%r15
	.cfi_def_cfa_offset 16
	pushq	%r14
	.cfi_def_cfa_offset 24
	pushq	%r12
	.cfi_def_cfa_offset 32
	pushq	%rbx
	.cfi_def_cfa_offset 40
	pushq	%rax
	.cfi_def_cfa_offset 48
	.cfi_offset %rbx, -40
	.cfi_offset %r12, -32
	.cfi_offset %r14, -24
	.cfi_offset %r15, -16
	movq	%rdx, %r14
	movq	%rsi, %rbx
	movq	%rdi, %r12
	movl	$4, %edi
	movl	$43, %esi
	movq	%r12, %rdx
	movq	%r14, %rcx
	callq	nova_kernel_shape@PLT
	movl	$5, %edi
	movl	$42, %esi
	movq	%rax, %rdx
	movq	%rbx, %rcx
	callq	nova_kernel_shape@PLT
	movl	$5, %edi
	movl	$45, %esi
	movq	%rax, %rdx
	movq	%r12, %rcx
	callq	nova_kernel_shape@PLT
	movl	$6, %edi
	movl	$43, %esi
	movq	%rax, %rdx
	movq	%rbx, %rcx
	callq	nova_kernel_shape@PLT
	movq	%rax, %r15
	movq	%r12, %rdi
	callq	nova_kernel_tensor@PLT
	movq	%r14, %rdi
	callq	nova_kernel_tensor@PLT
	movq	%rbx, %rdi
	callq	nova_kernel_tensor@PLT
	movsd	.LCPI0_0(%rip), %xmm0           # xmm0 = [1.5E+0,0.0E+0]
	callq	nova_kernel_number@PLT
	movsd	.LCPI0_1(%rip), %xmm0           # xmm0 = [1.0000000149011612E-1,0.0E+0]
	callq	nova_kernel_number@PLT
	movsd	.LCPI0_2(%rip), %xmm0           # xmm0 = [2.5E-1,0.0E+0]
	callq	nova_kernel_number@PLT
	movsd	.LCPI0_3(%rip), %xmm0           # xmm0 = [8.9999997615814208E-1,0.0E+0]
	callq	nova_kernel_number@PLT
	movq	nova_kernel_0@GOTPCREL(%rip), %rdx
	leaq	nova_kernels_ptx(%rip), %rcx
	leaq	nova_kernel_0_name(%rip), %r8
	movl	$6, %edi
	movq	%r15, %rsi
	addq	$8, %rsp
	.cfi_def_cfa_offset 40
	popq	%rbx
	.cfi_def_cfa_offset 32
	popq	%r12
	.cfi_def_cfa_offset 24
	popq	%r14
	.cfi_def_cfa_offset 16
	popq	%r15
	.cfi_def_cfa_offset 8
	jmp	nova_kernel_run@PLT             # TAILCALL
.Lfunc_end0:
	.size	step, .Lfunc_end0-step
	.cfi_endproc
                                        # -- End function
	.section	.rodata.cst8,"aM",@progbits,8
	.p2align	3, 0x0                          # -- Begin function main
.LCPI1_0:
	.quad	0x3fd7cd35a0000000              # double 0.37189999222755432
.LCPI1_1:
	.quad	0xbff0000000000000              # double -1
.LCPI1_2:
	.quad	0x3ff0000000000000              # double 1
.LCPI1_3:
	.quad	0xbfe0000000000000              # double -0.5
.LCPI1_4:
	.quad	0x3fe0000000000000              # double 0.5
	.section	.rodata.cst16,"aM",@progbits,16
	.p2align	4, 0x0
.LCPI1_5:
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
	subq	$56, %rsp
	.cfi_def_cfa_offset 112
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	.cfi_offset %rbp, -16
	leaq	nova_source_file_name(%rip), %rdi
	callq	nova_set_source_file@PLT
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	xorl	%r14d, %r14d
	movl	$1, %edx
	movl	$4096, %ecx                     # imm = 0x1000
	movl	$9, %edi
	movl	$2, %esi
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_zeros@PLT
	movq	%rax, %r12
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	movl	$1, %edx
	movl	$4096, %ecx                     # imm = 0x1000
	movl	$10, %edi
	movl	$2, %esi
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_zeros@PLT
	movq	%rax, %rbx
	xorpd	%xmm0, %xmm0
	.p2align	4
.LBB1_1:                                # =>This Inner Loop Header: Depth=1
	addsd	.LCPI1_0(%rip), %xmm0
	movapd	%xmm0, %xmm1
	addsd	.LCPI1_1(%rip), %xmm1
	movsd	.LCPI1_2(%rip), %xmm2           # xmm2 = [1.0E+0,0.0E+0]
	cmpltsd	%xmm0, %xmm2
	andpd	%xmm2, %xmm1
	andnpd	%xmm0, %xmm2
	orpd	%xmm1, %xmm2
	movapd	%xmm2, 32(%rsp)                 # 16-byte Spill
	movapd	%xmm2, %xmm0
	addsd	.LCPI1_3(%rip), %xmm0
	xorpd	%xmm1, %xmm1
	movupd	%xmm1, (%rsp)
	movq	$0, 16(%rsp)
	movl	$16, %edi
	movq	%r12, %rsi
	movl	$2, %edx
	xorl	%ecx, %ecx
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movapd	32(%rsp), %xmm0                 # 16-byte Reload
	mulsd	.LCPI1_4(%rip), %xmm0
	xorpd	%xmm1, %xmm1
	movupd	%xmm1, (%rsp)
	movq	$0, 16(%rsp)
	movl	$17, %edi
	movq	%rbx, %rsi
	movl	$2, %edx
	xorl	%ecx, %ecx
	movq	%r14, %r8
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	incq	%r14
	movapd	32(%rsp), %xmm0                 # 16-byte Reload
	cmpq	$4096, %r14                     # imm = 0x1000
	jne	.LBB1_1
# %bb.2:
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	xorl	%r14d, %r14d
	movl	$4096, %edx                     # imm = 0x1000
	movl	$4096, %ecx                     # imm = 0x1000
	movl	$18, %edi
	movl	$2, %esi
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_zeros@PLT
	movq	%rax, %r13
	movl	$18, %edi
	movq	%rax, %rsi
	movq	%r12, %rdx
	callq	nova_add@PLT
	movq	%rax, %r15
	movq	%r13, %rdi
	callq	nova_release@PLT
	movq	%r12, %rdi
	callq	nova_release@PLT
	movsd	.LCPI1_4(%rip), %xmm0           # xmm0 = [5.0E-1,0.0E+0]
	movl	$19, %edi
	movq	%r15, %rsi
	callq	nova_scale@PLT
	movq	%rax, %r12
	leaq	nova_text_0(%rip), %r13
	.p2align	4
.LBB1_3:                                # =>This Inner Loop Header: Depth=1
	movq	%r15, %rdi
	movq	%r12, %rsi
	movq	%rbx, %rdx
	callq	step@PLT
	movq	%rax, %rbp
	movq	%r12, %rdi
	callq	nova_release@PLT
	movl	$22, %edi
	movq	%r15, %rsi
	movsd	.LCPI1_2(%rip), %xmm0           # xmm0 = [1.0E+0,0.0E+0]
	callq	nova_scale@PLT
	movq	%rax, %r12
	movq	%r15, %rdi
	callq	nova_release@PLT
	movl	$23, %edi
	movq	%rbp, %rsi
	movsd	.LCPI1_4(%rip), %xmm0           # xmm0 = [5.0E-1,0.0E+0]
	callq	nova_scale@PLT
	movq	%rax, %r15
	movq	%rbp, %rdi
	callq	nova_release@PLT
	movq	%r13, %rdi
	callq	nova_print_text_sp@PLT
	movl	%r14d, %edi
	callq	nova_print_i32_sp@PLT
	xorps	%xmm0, %xmm0
	movups	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$7, %ecx
	movl	$11, %r8d
	movl	$24, %edi
	movq	%r15, %rsi
	movl	$2, %edx
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	callq	nova_print_f64_sp@PLT
	xorps	%xmm0, %xmm0
	movups	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$4095, %ecx                     # imm = 0xFFF
	movl	$4095, %r8d                     # imm = 0xFFF
	movl	$24, %edi
	movq	%r15, %rsi
	movl	$2, %edx
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	callq	nova_print_f64@PLT
	incl	%r14d
	cmpl	$30, %r14d
	jne	.LBB1_3
# %bb.4:
	movq	%r15, %rdi
	callq	nova_release@PLT
	movq	%r12, %rdi
	callq	nova_release@PLT
	movq	%rbx, %rdi
	callq	nova_release@PLT
	xorl	%eax, %eax
	addq	$56, %rsp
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
.Lfunc_end1:
	.size	main, .Lfunc_end1-main
	.cfi_endproc
                                        # -- End function
	.section	.rodata.cst16,"aM",@progbits,16
	.p2align	4, 0x0                          # -- Begin function nova_kernel_0
.LCPI2_0:
	.quad	0x8000000000000000              # double -0
	.quad	0x8000000000000000              # double -0
.LCPI2_1:
	.quad	0x3ff0000000000000              # double 1
	.quad	0x3ff0000000000000              # double 1
.LCPI2_4:
	.zero	16
	.section	.rodata.cst8,"aM",@progbits,8
	.p2align	3, 0x0
.LCPI2_2:
	.quad	0x3ff0000000000000              # double 1
.LCPI2_3:
	.quad	0x0000000000000000              # double 0
	.text
	.globl	nova_kernel_0
	.p2align	4
	.type	nova_kernel_0,@function
nova_kernel_0:                          # @nova_kernel_0
# %bb.0:
	pushq	%rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	subq	$264, %rsp                      # imm = 0x108
	movq	%rdi, %r14
	movq	16(%rdx), %rdi
	movq	24(%rdx), %rax
	movq	%rax, 24(%rsp)                  # 8-byte Spill
	movq	32(%rdx), %rbp
	movq	40(%rdx), %rax
	movq	%rax, 8(%rsp)                   # 8-byte Spill
	movq	48(%rdx), %r13
	movq	56(%rdx), %rax
	movq	%rax, 16(%rsp)                  # 8-byte Spill
	movq	64(%rdx), %r12
	movsd	72(%rdx), %xmm0                 # xmm0 = mem[0],zero
	movaps	%xmm0, 96(%rsp)                 # 16-byte Spill
	movsd	80(%rdx), %xmm0                 # xmm0 = mem[0],zero
	movsd	88(%rdx), %xmm1                 # xmm1 = mem[0],zero
	movsd	96(%rdx), %xmm2                 # xmm2 = mem[0],zero
	movq	%r13, %rax
	andq	%rbp, %rax
	testq	%r12, %rax
	movq	%rsi, 88(%rsp)                  # 8-byte Spill
	movq	%rdi, 80(%rsp)                  # 8-byte Spill
	movapd	%xmm0, 160(%rsp)                # 16-byte Spill
	movapd	%xmm1, 144(%rsp)                # 16-byte Spill
	movapd	%xmm2, 128(%rsp)                # 16-byte Spill
	je	.LBB2_10
# %bb.1:                                # %.preheader5
	movq	%rsi, %r8
	subq	%r14, %r8
	jle	.LBB2_16
# %bb.2:                                # %.lr.ph.preheader
	cmpq	$2, %r8
	jae	.LBB2_4
# %bb.3:
	movq	%r14, %r15
	movq	24(%rsp), %rbx                  # 8-byte Reload
	movq	8(%rsp), %r14                   # 8-byte Reload
	movq	16(%rsp), %r12                  # 8-byte Reload
	jmp	.LBB2_9
.LBB2_10:                               # %.preheader
	cmpq	%r14, %rsi
	jle	.LBB2_16
# %bb.11:
	movq	8(%rdx), %rbx
	jmp	.LBB2_12
	.p2align	4
.LBB2_14:                               #   in Loop: Header=BB2_12 Depth=1
	movq	%r14, %rax
	xorl	%edx, %edx
	divq	%rbx
	movq	%rdx, %r15
.LBB2_15:                               #   in Loop: Header=BB2_12 Depth=1
	movq	8(%rsp), %rdx                   # 8-byte Reload
	movapd	96(%rsp), %xmm0                 # 16-byte Reload
	testq	%rbp, %rbp
	movq	%r14, %rax
	cmoveq	%r15, %rax
	testq	%r13, %r13
	movq	24(%rsp), %rcx                  # 8-byte Reload
	movsd	(%rcx,%rax,8), %xmm1            # xmm1 = mem[0],zero
	movsd	%xmm1, 32(%rsp)                 # 8-byte Spill
	movq	%r14, %rax
	cmoveq	%r15, %rax
	mulsd	%xmm1, %xmm0
	addsd	(%rdx,%rax,8), %xmm0
	xorpd	.LCPI2_0(%rip), %xmm0
	callq	exp@PLT
	testq	%r12, %r12
	movsd	.LCPI2_2(%rip), %xmm1           # xmm1 = [1.0E+0,0.0E+0]
	addsd	%xmm1, %xmm0
	divsd	%xmm0, %xmm1
	movsd	%xmm1, 48(%rsp)                 # 8-byte Spill
	cmovneq	%r14, %r15
	movq	16(%rsp), %rax                  # 8-byte Reload
	movsd	(%rax,%r15,8), %xmm0            # xmm0 = mem[0],zero
	movsd	%xmm0, 64(%rsp)                 # 8-byte Spill
	callq	tanh@PLT
	mulsd	48(%rsp), %xmm0                 # 8-byte Folded Reload
	movsd	32(%rsp), %xmm1                 # 8-byte Reload
                                        # xmm1 = mem[0],zero
	mulsd	160(%rsp), %xmm1                # 16-byte Folded Reload
	subsd	%xmm1, %xmm0
	addsd	144(%rsp), %xmm0                # 16-byte Folded Reload
	maxsd	.LCPI2_3(%rip), %xmm0
	mulsd	128(%rsp), %xmm0                # 16-byte Folded Reload
	addsd	64(%rsp), %xmm0                 # 8-byte Folded Reload
	movq	80(%rsp), %rax                  # 8-byte Reload
	movsd	%xmm0, (%rax,%r14,8)
	incq	%r14
	cmpq	%r14, 88(%rsp)                  # 8-byte Folded Reload
	je	.LBB2_16
.LBB2_12:                               # =>This Inner Loop Header: Depth=1
	movq	%r14, %rax
	orq	%rbx, %rax
	shrq	$32, %rax
	jne	.LBB2_14
# %bb.13:                               #   in Loop: Header=BB2_12 Depth=1
	movl	%r14d, %eax
	xorl	%edx, %edx
	divl	%ebx
	movl	%edx, %r15d
	jmp	.LBB2_15
.LBB2_4:                                # %vector.memcheck
	movq	%rdi, %rax
	movq	24(%rsp), %rdx                  # 8-byte Reload
	subq	%rdx, %rax
	cmpq	$16, %rax
	setb	%al
	movq	%rdi, %rcx
	movq	8(%rsp), %rsi                   # 8-byte Reload
	subq	%rsi, %rcx
	cmpq	$16, %rcx
	setb	%cl
	orb	%al, %cl
	movq	%rdi, %rax
	movq	16(%rsp), %r12                  # 8-byte Reload
	subq	%r12, %rax
	cmpq	$16, %rax
	setb	%al
	orb	%cl, %al
	je	.LBB2_6
# %bb.5:
	movq	%r14, %r15
	movq	%rdx, %rbx
	movq	%rsi, %r14
	jmp	.LBB2_9
.LBB2_6:                                # %vector.ph
	movq	%r8, 112(%rsp)                  # 8-byte Spill
	movq	%r8, %rbx
	andq	$-2, %rbx
	leaq	(%r14,%rbx), %r15
	movaps	96(%rsp), %xmm3                 # 16-byte Reload
	movlhps	%xmm3, %xmm3                    # xmm3 = xmm3[0,0]
	movaps	%xmm3, 224(%rsp)                # 16-byte Spill
	unpcklpd	%xmm0, %xmm0                    # xmm0 = xmm0[0,0]
	movapd	%xmm0, 208(%rsp)                # 16-byte Spill
	unpcklpd	%xmm1, %xmm1                    # xmm1 = xmm1[0,0]
	movapd	%xmm1, 192(%rsp)                # 16-byte Spill
	unpcklpd	%xmm2, %xmm2                    # xmm2 = xmm2[0,0]
	movapd	%xmm2, 176(%rsp)                # 16-byte Spill
	leaq	(%rdx,%r14,8), %rax
	movq	%rax, 120(%rsp)                 # 8-byte Spill
	leaq	(%rsi,%r14,8), %r13
	leaq	(%r12,%r14,8), %rbp
	leaq	(%rdi,%r14,8), %r14
	xorl	%r12d, %r12d
	.p2align	4
.LBB2_7:                                # %vector.body
                                        # =>This Inner Loop Header: Depth=1
	movq	120(%rsp), %rax                 # 8-byte Reload
	movupd	(%rax,%r12,8), %xmm1
	movapd	%xmm1, 64(%rsp)                 # 16-byte Spill
	movapd	224(%rsp), %xmm2                # 16-byte Reload
	mulpd	%xmm1, %xmm2
	movupd	(%r13,%r12,8), %xmm0
	addpd	%xmm2, %xmm0
	xorpd	.LCPI2_0(%rip), %xmm0
	movapd	%xmm0, 48(%rsp)                 # 16-byte Spill
	callq	exp@PLT
	movapd	%xmm0, 32(%rsp)                 # 16-byte Spill
	pshufd	$238, 48(%rsp), %xmm0           # 16-byte Folded Reload
                                        # xmm0 = mem[2,3,2,3]
	callq	exp@PLT
	movdqa	32(%rsp), %xmm1                 # 16-byte Reload
	punpcklqdq	%xmm0, %xmm1            # xmm1 = xmm1[0],xmm0[0]
	movapd	.LCPI2_1(%rip), %xmm0           # xmm0 = [1.0E+0,1.0E+0]
	addpd	%xmm0, %xmm1
	divpd	%xmm1, %xmm0
	movapd	%xmm0, 48(%rsp)                 # 16-byte Spill
	movups	(%rbp,%r12,8), %xmm0
	movaps	%xmm0, 32(%rsp)                 # 16-byte Spill
	callq	tanh@PLT
	movaps	%xmm0, 240(%rsp)                # 16-byte Spill
	movapd	32(%rsp), %xmm0                 # 16-byte Reload
	unpckhpd	%xmm0, %xmm0                    # xmm0 = xmm0[1,1]
	callq	tanh@PLT
	movapd	240(%rsp), %xmm1                # 16-byte Reload
	unpcklpd	%xmm0, %xmm1                    # xmm1 = xmm1[0],xmm0[0]
	mulpd	48(%rsp), %xmm1                 # 16-byte Folded Reload
	movapd	64(%rsp), %xmm0                 # 16-byte Reload
	mulpd	208(%rsp), %xmm0                # 16-byte Folded Reload
	subpd	%xmm0, %xmm1
	addpd	192(%rsp), %xmm1                # 16-byte Folded Reload
	maxpd	.LCPI2_4(%rip), %xmm1
	mulpd	176(%rsp), %xmm1                # 16-byte Folded Reload
	addpd	32(%rsp), %xmm1                 # 16-byte Folded Reload
	movupd	%xmm1, (%r14,%r12,8)
	addq	$2, %r12
	cmpq	%r12, %rbx
	jne	.LBB2_7
# %bb.8:                                # %middle.block
	cmpq	%rbx, 112(%rsp)                 # 8-byte Folded Reload
	movq	24(%rsp), %rbx                  # 8-byte Reload
	movq	8(%rsp), %r14                   # 8-byte Reload
	movq	16(%rsp), %r12                  # 8-byte Reload
	je	.LBB2_16
	.p2align	4
.LBB2_9:                                # %.lr.ph
                                        # =>This Inner Loop Header: Depth=1
	movsd	(%rbx,%r15,8), %xmm1            # xmm1 = mem[0],zero
	movsd	%xmm1, 32(%rsp)                 # 8-byte Spill
	movapd	96(%rsp), %xmm0                 # 16-byte Reload
	mulsd	%xmm1, %xmm0
	addsd	(%r14,%r15,8), %xmm0
	xorpd	.LCPI2_0(%rip), %xmm0
	callq	exp@PLT
	movsd	.LCPI2_2(%rip), %xmm1           # xmm1 = [1.0E+0,0.0E+0]
	addsd	%xmm1, %xmm0
	divsd	%xmm0, %xmm1
	movsd	%xmm1, 48(%rsp)                 # 8-byte Spill
	movsd	(%r12,%r15,8), %xmm0            # xmm0 = mem[0],zero
	movsd	%xmm0, 64(%rsp)                 # 8-byte Spill
	callq	tanh@PLT
	mulsd	48(%rsp), %xmm0                 # 8-byte Folded Reload
	movsd	32(%rsp), %xmm1                 # 8-byte Reload
                                        # xmm1 = mem[0],zero
	mulsd	160(%rsp), %xmm1                # 16-byte Folded Reload
	subsd	%xmm1, %xmm0
	addsd	144(%rsp), %xmm0                # 16-byte Folded Reload
	maxsd	.LCPI2_3(%rip), %xmm0
	mulsd	128(%rsp), %xmm0                # 16-byte Folded Reload
	addsd	64(%rsp), %xmm0                 # 8-byte Folded Reload
	movq	80(%rsp), %rax                  # 8-byte Reload
	movsd	%xmm0, (%rax,%r15,8)
	incq	%r15
	cmpq	%r15, 88(%rsp)                  # 8-byte Folded Reload
	jne	.LBB2_9
.LBB2_16:                               # %.loopexit
	addq	$264, %rsp                      # imm = 0x108
	popq	%rbx
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	retq
.Lfunc_end2:
	.size	nova_kernel_0, .Lfunc_end2-nova_kernel_0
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
	.asciz	"//\n// Generated by LLVM NVPTX Back-End\n//\n\n.version 7.0\n.target sm_80\n.address_size 64\n\n\t// .globl\tnova_kernel_0\n\n.visible .entry nova_kernel_0(\n\t.param .u64 nova_kernel_0_param_0,\n\t.param .u64 nova_kernel_0_param_1,\n\t.param .u64 .ptr .align 1 nova_kernel_0_param_2,\n\t.param .u64 .ptr .align 1 nova_kernel_0_param_3,\n\t.param .u64 nova_kernel_0_param_4,\n\t.param .u64 .ptr .align 1 nova_kernel_0_param_5,\n\t.param .u64 nova_kernel_0_param_6,\n\t.param .u64 .ptr .align 1 nova_kernel_0_param_7,\n\t.param .u64 nova_kernel_0_param_8,\n\t.param .f64 nova_kernel_0_param_9,\n\t.param .f64 nova_kernel_0_param_10,\n\t.param .f64 nova_kernel_0_param_11,\n\t.param .f64 nova_kernel_0_param_12\n)\n{\n\t.reg .pred \t%p<20>;\n\t.reg .b32 \t%r<52>;\n\t.reg .f32 \t%f<13>;\n\t.reg .b64 \t%rd<56>;\n\t.reg .f64 \t%fd<175>;\n\n\tld.param.f64 \t%fd28, [nova_kernel_0_param_12];\n\tld.param.f64 \t%fd27, [nova_kernel_0_param_11];\n\tld.param.f64 \t%fd26, [nova_kernel_0_param_10];\n\tld.param.f64 \t%fd25, [nova_kernel_0_param_9];\n\tld.param.u64 \t%rd26, [nova_kernel_0_param_8];\n\tld.param.u64 \t%rd25, [nova_kernel_0_param_6];\n\tld.param.u64 \t%rd24, [nova_kernel_0_param_4];\n\tld.param.u64 \t%rd22, [nova_kernel_0_param_0];\n\tld.param.u64 \t%rd27, [nova_kernel_0_param_7];\n\tcvta.to.global.u64 \t%rd1, %rd27;\n\tld.param.u64 \t%rd28, [nova_kernel_0_param_5];\n\tcvta.to.global.u64 \t%rd2, %rd28;\n\tld.param.u64 \t%rd29, [nova_kernel_0_param_2];\n\tld.param.u64 \t%rd30, [nova_kernel_0_param_3];\n\tcvta.to.global.u64 \t%rd3, %rd30;\n\tcvta.to.global.u64 \t%rd4, %rd29;\n\tmov.u32 \t%r11, %ctaid.x;\n\tmov.u32 \t%r12, %ntid.x;\n\tmov.u32 \t%r13, %tid.x;\n\tcvt.u64.u32 \t%rd31, %r13;\n\tmov.u32 \t%r14, %nctaid.x;\n\tmul.wide.u32 \t%rd32, %r11, %r12;\n\tadd.s64 \t%rd54, %rd32, %rd31;\n\tmul.wide.u32 \t%rd6, %r14, %r12;\n\tand.b64  \t%rd33, %rd25, %rd24;\n\tand.b64  \t%rd34, %rd33, %rd26;\n\tsetp.eq.s64 \t%p1, %rd34, 0;\n\t@%p1 bra \t$L__BB0_8;\n\tsetp.ge.s64 \t%p2, %rd54, %rd22;\n\t@%p2 bra \t$L__BB0_22;\n\tshl.b64 \t%rd51, %rd54, 3;\n\tshl.b64 \t%rd8, %rd6, 3;\n\tbra.uni \t$L__BB0_3;\n$L__BB0_12:\n\tmul.rn.f64 \t%fd81, %fd8, %fd8;\n\tfma.rn.f64 \t%fd82, %fd81, 0dBEF0BC46E2F5E964, 0d3F14359F420AFC3D;\n\tfma.rn.f64 \t%fd83, %fd82, %fd81, 0dBF2DF9F0728C5D84;\n\tfma.rn.f64 \t%fd84, %fd83, %fd81, 0d3F4337D1CEC4F033;\n\tfma.rn.f64 \t%fd85, %fd84, %fd81, 0dBF57D6E9674335B3;\n\tfma.rn.f64 \t%fd86, %fd85, %fd81, 0d3F6D6D000D7AAD3D;\n\tfma.rn.f64 \t%fd87, %fd86, %fd81, 0dBF8226E1F3CF1EF5;\n\tfma.rn.f64 \t%fd88, %fd87, %fd81, 0d3F9664F47EC0C8CF;\n\tfma.rn.f64 \t%fd89, %fd88, %fd81, 0dBFABA1BA1B80AB40;\n\tfma.rn.f64 \t%fd90, %fd89, %fd81, 0d3FC111111110FA4A;\n\tfma.rn.f64 \t%fd91, %fd90, %fd81, 0dBFD5555555555550;\n\tfma.rn.f64 \t%fd92, %fd91, %fd81, 0d0000000000000000;\n\tfma.rn.f64 \t%fd172, %fd92, %fd8, %fd8;\n$L__BB0_13:\n\tmul.rn.f64 \t%fd93, %fd7, %fd172;\n\tmul.rn.f64 \t%fd94, %fd26, %fd1;\n\tsub.rn.f64 \t%fd95, %fd93, %fd94;\n\tadd.rn.f64 \t%fd96, %fd27, %fd95;\n\tmax.f64 \t%fd97, %fd96, 0d0000000000000000;\n\tmul.rn.f64 \t%fd98, %fd28, %fd97;\n\tadd.rn.f64 \t%fd99, %fd8, %fd98;\n\tadd.s64 \t%rd38, %rd4, %rd51;\n\tst.global.f64 \t[%rd38], %fd99;\n\tadd.s64 \t%rd54, %rd54, %rd6;\n\tadd.s64 \t%rd51, %rd51, %rd8;\n\tsetp.lt.s64 \t%p8, %rd54, %rd22;\n\t@%p8 bra \t$L__BB0_3;\n\tbra.uni \t$L__BB0_22;\n$L__BB0_3:\n\tadd.s64 \t%rd35, %rd3, %rd51;\n\tld.global.f64 \t%fd1, [%rd35];\n\tmul.rn.f64 \t%fd29, %fd25, %fd1;\n\tadd.s64 \t%rd36, %rd2, %rd51;\n\tld.global.f64 \t%fd30, [%rd36];\n\tadd.rn.f64 \t%fd2, %fd29, %fd30;\n\tneg.f64 \t%fd31, %fd2;\n\tfma.rn.f64 \t%fd32, %fd2, 0dBFF71547652B82FE, 0d4338000000000000;\n\t{\n\t.reg .b32 %temp; \n\tmov.b64 \t{%r1, %temp}, %fd32;\n\t}\n\tmov.f64 \t%fd33, 0dC338000000000000;\n\tadd.rn.f64 \t%fd34, %fd32, %fd33;\n\tfma.rn.f64 \t%fd35, %fd34, 0dBFE62E42FEFA39EF, %fd31;\n\tfma.rn.f64 \t%fd36, %fd34, 0dBC7ABC9E3B39803F, %fd35;\n\tfma.rn.f64 \t%fd37, %fd36, 0d3E5ADE1569CE2BDF, 0d3E928AF3FCA213EA;\n\tfma.rn.f64 \t%fd38, %fd37, %fd36, 0d3EC71DEE62401315;\n\tfma.rn.f64 \t%fd39, %fd38, %fd36, 0d3EFA01997C89EB71;\n\tfma.rn.f64 \t%fd40, %fd39, %fd36, 0d3F2A01A014761F65;\n\tfma.rn.f64 \t%fd41, %fd40, %fd36, 0d3F56C16C1852B7AF;\n\tfma.rn.f64 \t%fd42, %fd41, %fd36, 0d3F81111111122322;\n\tfma.rn.f64 \t%fd43, %fd42, %fd36, 0d3FA55555555502A1;\n\tfma.rn.f64 \t%fd44, %fd43, %fd36, 0d3FC5555555555511;\n\tfma.rn.f64 \t%fd45, %fd44, %fd36, 0d3FE000000000000B;\n\tfma.rn.f64 \t%fd46, %fd45, %fd36, 0d3FF0000000000000;\n\tfma.rn.f64 \t%fd47, %fd46, %fd36, 0d3FF0000000000000;\n\t{\n\t.reg .b32 %temp; \n\tmov.b64 \t{%r2, %temp}, %fd47;\n\t}\n\t{\n\t.reg .b32 %temp; \n\tmov.b64 \t{%temp, %r3}, %fd47;\n\t}\n\tshl.b32 \t%r15, %r1, 20;\n\tadd.s32 \t%r16, %r3, %r15;\n\tmov.b64 \t%fd171, {%r2, %r16};\n\t{\n\t.reg .b32 %temp; \n\tmov.b64 \t{%temp, %r17}, %fd31;\n\t}\n\tmov.b32 \t%f3, %r17;\n\tabs.f32 \t%f1, %f3;\n\tsetp.lt.f32 \t%p3, %f1, 0f4086232B;\n\t@%p3 bra \t$L__BB0_6;\n\tsetp.gt.f64 \t%p4, %fd2, 0d0000000000000000;\n\tmov.f64 \t%fd48, 0d7FF0000000000000;\n\tsub.rn.f64 \t%fd49, %fd48, %fd2;\n\tselp.f64 \t%fd171, 0d0000000000000000, %fd49, %p4;\n\tsetp.geu.f32 \t%p5, %f1, 0f40874800;\n\t@%p5 bra \t$L__BB0_6;\n\tshr.u32 \t%r18, %r1, 31;\n\tadd.s32 \t%r19, %r1, %r18;\n\tshr.s32 \t%r20, %r19, 1;\n\tshl.b32 \t%r21, %r20, 20;\n\tadd.s32 \t%r22, %r3, %r21;\n\tmov.b64 \t%fd50, {%r2, %r22};\n\tsub.s32 \t%r23, %r1, %r20;\n\tshl.b32 \t%r24, %r23, 20;\n\tadd.s32 \t%r25, %r24, 1072693248;\n\tmov.b32 \t%r26, 0;\n\tmov.b64 \t%fd51, {%r26, %r25};\n\tmul.rn.f64 \t%fd171, %fd51, %fd50;\n$L__BB0_6:\n\tadd.rn.f64 \t%fd52, %fd171, 0d3FF0000000000000;\n\trcp.rn.f64 \t%fd7, %fd52;\n\tadd.s64 \t%rd37, %rd1, %rd51;\n\tld.global.f64 \t%fd8, [%rd37];\n\t{\n\t.reg .b32 %temp; \n\tmov.b64 \t{%temp, %r4}, %fd8;\n\t}\n\tand.b32  \t%r5, %r4, 2147483647;\n\t{\n\t.reg .b32 %temp; \n\tmov.b64 \t{%r27, %temp}, %fd8;\n\t}\n\tmov.b64 \t%fd9, {%r27, %r5};\n\tsetp.ltu.f64 \t%p6, %fd9, 0d3FE4F92224DD2F1A;\n\t@%p6 bra \t$L__BB0_12;\n\tadd.rn.f64 \t%fd53, %fd9, %fd9;\n\tcvt.rn.f32.f64 \t%f4, %fd53;\n\tmul.rn.f32 \t%f5, %f4, 0f3FB8AA3B;\n\tcvt.rni.f32.f32 \t%f6, %f5;\n\tcvt.f64.f32 \t%fd54, %f6;\n\tfma.rn.f64 \t%fd55, %fd54, 0dBFE62E42FEFA39EF, %fd53;\n\tfma.rn.f64 \t%fd56, %fd55, 0d3E5AE904A4741B81, 0d3E928A27F89B6999;\n\tfma.rn.f64 \t%fd57, %fd56, %fd55, 0d3EC71DE715FF7E07;\n\tfma.rn.f64 \t%fd58, %fd57, %fd55, 0d3EFA019A6B0AC45A;\n\tfma.rn.f64 \t%fd59, %fd58, %fd55, 0d3F2A01A017EED94F;\n\tfma.rn.f64 \t%fd60, %fd59, %fd55, 0d3F56C16C17F2A71B;\n\tfma.rn.f64 \t%fd61, %fd60, %fd55, 0d3F811111111173C4;\n\tfma.rn.f64 \t%fd62, %fd61, %fd55, 0d3FA555555555211A;\n\tfma.rn.f64 \t%fd63, %fd62, %fd55, 0d3FC5555555555540;\n\tfma.rn.f64 \t%fd64, %fd63, %fd55, 0d3FE0000000000005;\n\tmul.rn.f64 \t%fd65, %fd55, %fd64;\n\tfma.rn.f64 \t%fd66, %fd65, %fd55, %fd55;\n\tex2.approx.ftz.f32 \t%f7, %f6;\n\tcvt.f64.f32 \t%fd67, %f7;\n\tmov.f64 \t%fd68, 0d3FF0000000000000;\n\tsub.rn.f64 \t%fd69, %fd68, %fd67;\n\tneg.f64 \t%fd70, %fd66;\n\tfma.rn.f64 \t%fd71, %fd70, %fd67, %fd69;\n\tmov.f64 \t%fd72, 0d4000000000000000;\n\tsub.rn.f64 \t%fd73, %fd72, %fd71;\n\trcp.approx.ftz.f64 \t%fd74, %fd73;\n\tneg.f64 \t%fd75, %fd73;\n\tfma.rn.f64 \t%fd76, %fd75, %fd74, 0d3FF0000000000000;\n\tfma.rn.f64 \t%fd77, %fd76, %fd76, %fd76;\n\tfma.rn.f64 \t%fd78, %fd77, %fd74, %fd74;\n\tfma.rn.f64 \t%fd79, %fd78, 0dC000000000000000, 0d3FF0000000000000;\n\tsetp.gt.u32 \t%p7, %r5, 1077088193;\n\tselp.f64 \t%fd80, 0d3FF0000000000000, %fd79, %p7;\n\t{\n\t.reg .b32 %temp; \n\tmov.b64 \t{%r28, %temp}, %fd80;\n\t}\n\t{\n\t.reg .b32 %temp; \n\tmov.b64 \t{%temp, %r29}, %fd80;\n\t}\n\tand.b32  \t%r30, %r4, -2147483648;\n\tor.b32  \t%r31, %r29, %r30;\n\tmov.b64 \t%fd172, {%r28, %r31};\n\tbra.uni \t$L__BB0_13;\n$L__BB0_8:\n\tsetp.ge.s64 \t%p9, %rd54, %rd22;\n\t@%p9 bra \t$L__BB0_22;\n\tld.param.u64 \t%rd23, [nova_kernel_0_param_1];\n\tshl.b64 \t%rd39, %rd54, 3;\n\tadd.s64 \t%rd53, %rd4, %rd39;\n\tshl.b64 \t%rd10, %rd6, 3;\n\tcvt.u32.u64 \t%r32, %rd23;\n\tsetp.eq.s64 \t%p11, %rd25, 0;\n\tsetp.eq.s64 \t%p12, %rd24, 0;\n\tsetp.eq.s64 \t%p16, %rd26, 0;\n\tbra.uni \t$L__BB0_10;\n$L__BB0_20:\n\tmul.rn.f64 \t%fd152, %fd20, %fd20;\n\tfma.rn.f64 \t%fd153, %fd152, 0dBEF0BC46E2F5E964, 0d3F14359F420AFC3D;\n\tfma.rn.f64 \t%fd154, %fd153, %fd152, 0dBF2DF9F0728C5D84;\n\tfma.rn.f64 \t%fd155, %fd154, %fd152, 0d3F4337D1CEC4F033;\n\tfma.rn.f64 \t%fd156, %fd155, %fd152, 0dBF57D6E9674335B3;\n\tfma.rn.f64 \t%fd157, %fd156, %fd152, 0d3F6D6D000D7AAD3D;\n\tfma.rn.f64 \t%fd158, %fd157, %fd152, 0dBF8226E1F3CF1EF5;\n\tfma.rn.f64 \t%fd159, %fd158, %fd152, 0d3F9664F47EC0C8CF;\n\tfma.rn.f64 \t%fd160, %fd159, %fd152, 0dBFABA1BA1B80AB40;\n\tfma.rn.f64 \t%fd161, %fd160, %fd152, 0d3FC111111110FA4A;\n\tfma.rn.f64 \t%fd162, %fd161, %fd152, 0dBFD5555555555550;\n\tfma.rn.f64 \t%fd163, %fd162, %fd152, 0d0000000000000000;\n\tfma.rn.f64 \t%fd174, %fd163, %fd20, %fd20;\n$L__BB0_21:\n\tmul.rn.f64 \t%fd164, %fd19, %fd174;\n\tmul.rn.f64 \t%fd165, %fd26, %fd13;\n\tsub.rn.f64 \t%fd166, %fd164, %fd165;\n\tadd.rn.f64 \t%fd167, %fd27, %fd166;\n\tmax.f64 \t%fd168, %fd167, 0d0000000000000000;\n\tmul.rn.f64 \t%fd169, %fd28, %fd168;\n\tadd.rn.f64 \t%fd170, %fd20, %fd169;\n\tst.global.f64 \t[%rd53], %fd170;\n\tadd.s64 \t%rd54, %rd54, %rd6;\n\tadd.s64 \t%rd53, %rd53, %rd10;\n\tsetp.lt.s64 \t%p19, %rd54, %rd22;\n\t@%p19 bra \t$L__BB0_10;\n\tbra.uni \t$L__BB0_22;\n$L__BB0_10:\n\tor.b64  \t%rd40, %rd54, %rd23;\n\tand.b64  \t%rd41, %rd40, -4294967296;\n\tsetp.ne.s64 \t%p10, %rd41, 0;\n\t@%p10 bra \t$L__BB0_14;\n\tbra.uni \t$L__BB0_11;\n$L__BB0_14:\n\trem.u64 \t%rd55, %rd54, %rd23;\n\tbra.uni \t$L__BB0_15;\n$L__BB0_11:\n\tcvt.u32.u64 \t%r33, %rd54;\n\trem.u32 \t%r34, %r33, %r32;\n\tcvt.u64.u32 \t%rd55, %r34;\n$L__BB0_15:\n\tselp.b64 \t%rd42, %rd55, %rd54, %p12;\n\tshl.b64 \t%rd43, %rd42, 3;\n\tadd.s64 \t%rd44, %rd3, %rd43;\n\tld.global.f64 \t%fd13, [%rd44];\n\tmul.rn.f64 \t%fd100, %fd25, %fd13;\n\tselp.b64 \t%rd45, %rd55, %rd54, %p11;\n\tshl.b64 \t%rd46, %rd45, 3;\n\tadd.s64 \t%rd47, %rd2, %rd46;\n\tld.global.f64 \t%fd101, [%rd47];\n\tadd.rn.f64 \t%fd14, %fd100, %fd101;\n\tneg.f64 \t%fd102, %fd14;\n\tfma.rn.f64 \t%fd103, %fd14, 0dBFF71547652B82FE, 0d4338000000000000;\n\t{\n\t.reg .b32 %temp; \n\tmov.b64 \t{%r6, %temp}, %fd103;\n\t}\n\tmov.f64 \t%fd104, 0dC338000000000000;\n\tadd.rn.f64 \t%fd105, %fd103, %fd104;\n\tfma.rn.f64 \t%fd106, %fd105, 0dBFE62E42FEFA39EF, %fd102;\n\tfma.rn.f64 \t%fd107, %fd105, 0dBC7ABC9E3B39803F, %fd106;\n\tfma.rn.f64 \t%fd108, %fd107, 0d3E5ADE1569CE2BDF, 0d3E928AF3FCA213EA;\n\tfma.rn.f64 \t%fd109, %fd108, %fd107, 0d3EC71DEE62401315;\n\tfma.rn.f64 \t%fd110, %fd109, %fd107, 0d3EFA01997C89EB71;\n\tfma.rn.f64 \t%fd111, %fd110, %fd107, 0d3F2A01A014761F65;\n\tfma.rn.f64 \t%fd112, %fd111, %fd107, 0d3F56C16C1852B7AF;\n\tfma.rn.f64 \t%fd113, %fd112, %fd107, 0d3F81111111122322;\n\tfma.rn.f64 \t%fd114, %fd113, %fd107, 0d3FA55555555502A1;\n\tfma.rn.f64 \t%fd115, %fd114, %fd107, 0d3FC5555555555511;\n\tfma.rn.f64 \t%fd116, %fd115, %fd107, 0d3FE000000000000B;\n\tfma.rn.f64 \t%fd117, %fd116, %fd107, 0d3FF0000000000000;\n\tfma.rn.f64 \t%fd118, %fd117, %fd107, 0d3FF0000000000000;\n\t{\n\t.reg .b32 %temp; \n\tmov.b64 \t{%r7, %temp}, %fd118;\n\t}\n\t{\n\t.reg .b32 %temp; \n\tmov.b64 \t{%temp, %r8}, %fd118;\n\t}\n\tshl.b32 \t%r35, %r6, 20;\n\tadd.s32 \t%r36, %r8, %r35;\n\tmov.b64 \t%fd173, {%r7, %r36};\n\t{\n\t.reg .b32 %temp; \n\tmov.b64 \t{%temp, %r37}, %fd102;\n\t}\n\tmov.b32 \t%f8, %r37;\n\tabs.f32 \t%f2, %f8;\n\tsetp.lt.f32 \t%p13, %f2, 0f4086232B;\n\t@%p13 bra \t$L__BB0_18;\n\tsetp.gt.f64 \t%p14, %fd14, 0d0000000000000000;\n\tmov.f64 \t%fd119, 0d7FF0000000000000;\n\tsub.rn.f64 \t%fd120, %fd119, %fd14;\n\tselp.f64 \t%fd173, 0d0000000000000000, %fd120, %p14;\n\tsetp.geu.f32 \t%p15, %f2, 0f40874800;\n\t@%p15 bra \t$L__BB0_18;\n\tshr.u32 \t%r38, %r6, 31;\n\tadd.s32 \t%r39, %r6, %r38;\n\tshr.s32 \t%r40, %r39, 1;\n\tshl.b32 \t%r41, %r40, 20;\n\tadd.s32 \t%r42, %r8, %r41;\n\tmov.b64 \t%fd121, {%r7, %r42};\n\tsub.s32 \t%r43, %r6, %r40;\n\tshl.b32 \t%r44, %r43, 20;\n\tadd.s32 \t%r45, %r44, 1072693248;\n\tmov.b32 \t%r46, 0;\n\tmov.b64 \t%fd122, {%r46, %r45};\n\tmul.rn.f64 \t%fd173, %fd122, %fd121;\n$L__BB0_18:\n\tadd.rn.f64 \t%fd123, %fd173, 0d3FF0000000000000;\n\trcp.rn.f64 \t%fd19, %fd123;\n\tselp.b64 \t%rd48, %rd55, %rd54, %p16;\n\tshl.b64 \t%rd49, %rd48, 3;\n\tadd.s64 \t%rd50, %rd1, %rd49;\n\tld.global.f64 \t%fd20, [%rd50];\n\t{\n\t.reg .b32 %temp; \n\tmov.b64 \t{%temp, %r9}, %fd20;\n\t}\n\tand.b32  \t%r10, %r9, 2147483647;\n\t{\n\t.reg .b32 %temp; \n\tmov.b64 \t{%r47, %temp}, %fd20;\n\t}\n\tmov.b64 \t%fd21, {%r47, %r10};\n\tsetp.ltu.f64 \t%p17, %fd21, 0d3FE4F92224DD2F1A;\n\t@%p17 bra \t$L__BB0_20;\n\tadd.rn.f64 \t%fd124, %fd21, %fd21;\n\tcvt.rn.f32.f64 \t%f9, %fd124;\n\tmul.rn.f32 \t%f10, %f9, 0f3FB8AA3B;\n\tcvt.rni.f32.f32 \t%f11, %f10;\n\tcvt.f64.f32 \t%fd125, %f11;\n\tfma.rn.f64 \t%fd126, %fd125, 0dBFE62E42FEFA39EF, %fd124;\n\tfma.rn.f64 \t%fd127, %fd126, 0d3E5AE904A4741B81, 0d3E928A27F89B6999;\n\tfma.rn.f64 \t%fd128, %fd127, %fd126, 0d3EC71DE715FF7E07;\n\tfma.rn.f64 \t%fd129, %fd128, %fd126, 0d3EFA019A6B0AC45A;\n\tfma.rn.f64 \t%fd130, %fd129, %fd126, 0d3F2A01A017EED94F;\n\tfma.rn.f64 \t%fd131, %fd130, %fd126, 0d3F56C16C17F2A71B;\n\tfma.rn.f64 \t%fd132, %fd131, %fd126, 0d3F811111111173C4;\n\tfma.rn.f64 \t%fd133, %fd132, %fd126, 0d3FA555555555211A;\n\tfma.rn.f64 \t%fd134, %fd133, %fd126, 0d3FC5555555555540;\n\tfma.rn.f64 \t%fd135, %fd134, %fd126, 0d3FE0000000000005;\n\tmul.rn.f64 \t%fd136, %fd126, %fd135;\n\tfma.rn.f64 \t%fd137, %fd136, %fd126, %fd126;\n\tex2.approx.ftz.f32 \t%f12, %f11;\n\tcvt.f64.f32 \t%fd138, %f12;\n\tmov.f64 \t%fd139, 0d3FF0000000000000;\n\tsub.rn.f64 \t%fd140, %fd139, %fd138;\n\tneg.f64 \t%fd141, %fd137;\n\tfma.rn.f64 \t%fd142, %fd141, %fd138, %fd140;\n\tmov.f64 \t%fd143, 0d4000000000000000;\n\tsub.rn.f64 \t%fd144, %fd143, %fd142;\n\trcp.approx.ftz.f64 \t%fd145, %fd144;\n\tneg.f64 \t%fd146, %fd144;\n\tfma.rn.f64 \t%fd147, %fd146, %fd145, 0d3FF0000000000000;\n\tfma.rn.f64 \t%fd148, %fd147, %fd147, %fd147;\n\tfma.rn.f64 \t%fd149, %fd148, %fd145, %fd145;\n\tfma.rn.f64 \t%fd150, %fd149, 0dC000000000000000, 0d3FF0000000000000;\n\tsetp.gt.u32 \t%p18, %r10, 1077088193;\n\tselp.f64 \t%fd151, 0d3FF0000000000000, %fd150, %p18;\n\t{\n\t.reg .b32 %temp; \n\tmov.b64 \t{%r48, %temp}, %fd151;\n\t}\n\t{\n\t.reg .b32 %temp; \n\tmov.b64 \t{%temp, %r49}, %fd151;\n\t}\n\tand.b32  \t%r50, %r9, -2147483648;\n\tor.b32  \t%r51, %r49, %r50;\n\tmov.b64 \t%fd174, {%r48, %r51};\n\tbra.uni \t$L__BB0_21;\n$L__BB0_22:\n\tret;\n\n}\n"
	.size	nova_kernels_ptx, 13420

	.type	nova_source_file_name,@object   # @nova_source_file_name
nova_source_file_name:
	.asciz	"chain.nova"
	.size	nova_source_file_name, 11

	.section	".note.GNU-stack","",@progbits
