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
	pushq	%r13
	.cfi_def_cfa_offset 32
	pushq	%r12
	.cfi_def_cfa_offset 40
	pushq	%rbx
	.cfi_def_cfa_offset 48
	.cfi_offset %rbx, -48
	.cfi_offset %r12, -40
	.cfi_offset %r13, -32
	.cfi_offset %r14, -24
	.cfi_offset %r15, -16
	movq	%rdx, %r15
	movq	%rsi, %rbx
	movq	%rdi, %r14
	movsd	.LCPI0_0(%rip), %xmm0           # xmm0 = [1.5E+0,0.0E+0]
	movl	$4, %edi
	movq	%r14, %rsi
	callq	nova_scale@PLT
	movq	%rax, %r12
	movl	$4, %edi
	movq	%rax, %rsi
	movq	%r15, %rdx
	callq	nova_add@PLT
	movq	%rax, %r15
	movq	%r12, %rdi
	callq	nova_release@PLT
	movl	$4, %edi
	movq	%r15, %rsi
	callq	nova_sigmoid@PLT
	movq	%rax, %r12
	movq	%r15, %rdi
	callq	nova_release@PLT
	movl	$5, %edi
	movq	%rbx, %rsi
	callq	nova_tanh@PLT
	movq	%rax, %r15
	movl	$5, %edi
	movq	%r12, %rsi
	movq	%rax, %rdx
	callq	nova_mul@PLT
	movq	%rax, %r13
	movq	%r15, %rdi
	callq	nova_release@PLT
	movq	%r12, %rdi
	callq	nova_release@PLT
	movsd	.LCPI0_1(%rip), %xmm0           # xmm0 = [1.0000000149011612E-1,0.0E+0]
	movl	$5, %edi
	movq	%r14, %rsi
	callq	nova_scale@PLT
	movq	%rax, %r14
	movl	$5, %edi
	movq	%r13, %rsi
	movq	%rax, %rdx
	callq	nova_sub@PLT
	movq	%rax, %r15
	movq	%r14, %rdi
	callq	nova_release@PLT
	movq	%r13, %rdi
	callq	nova_release@PLT
	movsd	.LCPI0_2(%rip), %xmm0           # xmm0 = [2.5E-1,0.0E+0]
	movl	$6, %edi
	movq	%r15, %rsi
	callq	nova_add_scalar@PLT
	movq	%rax, %r14
	movq	%r15, %rdi
	callq	nova_release@PLT
	movl	$6, %edi
	movq	%r14, %rsi
	callq	nova_relu@PLT
	movq	%rax, %r15
	movq	%r14, %rdi
	callq	nova_release@PLT
	movsd	.LCPI0_3(%rip), %xmm0           # xmm0 = [8.9999997615814208E-1,0.0E+0]
	movl	$6, %edi
	movq	%r15, %rsi
	callq	nova_scale@PLT
	movq	%rax, %r14
	movq	%r15, %rdi
	callq	nova_release@PLT
	movl	$6, %edi
	movq	%r14, %rsi
	movq	%rbx, %rdx
	callq	nova_add@PLT
	movq	%rax, %rbx
	movq	%r14, %rdi
	callq	nova_release@PLT
	movq	%rbx, %rax
	popq	%rbx
	.cfi_def_cfa_offset 40
	popq	%r12
	.cfi_def_cfa_offset 32
	popq	%r13
	.cfi_def_cfa_offset 24
	popq	%r14
	.cfi_def_cfa_offset 16
	popq	%r15
	.cfi_def_cfa_offset 8
	retq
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
	.type	nova_text_0,@object             # @nova_text_0
	.section	.rodata,"a",@progbits
nova_text_0:
	.asciz	"step"
	.size	nova_text_0, 5

	.type	nova_source_file_name,@object   # @nova_source_file_name
nova_source_file_name:
	.asciz	"chain.nova"
	.size	nova_source_file_name, 11

	.section	".note.GNU-stack","",@progbits
