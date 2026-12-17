section .text
global _start

exp: ; sets rax to rdi^rsi
	mov rax, 1
	.expLoop:
		test rsi, rsi
		jle .expLoopExit

		imul rax, rdi
		dec rsi

		jmp .expLoop
	.expLoopExit:
	ret

;touches rax, rdx, rsi, r11
print_character: ; prints the character code in rdi
	push rdi		;mov character to top of stack

	mov rax, 1		;write
	mov rdi, 1		;stdout
	mov rsi, rsp	;top of stack
	mov rdx, 1		;1byte
	syscall
	pop rdi			;clean stack

	ret

print_digit: ; prints the decimal digit in rdi
	add rdi, '0'
	call print_character
	ret

;touches rax, rbx, rcx, rdx, rsi, r11
print_int: ; prints the integer in rdi
	xor rbx, rbx ; length
	mov rax, rdi ; integer
	.lengthLoop:
		test rax, rax
		jz .lengthLoopExit

		inc rbx				;add to length

		xor rdx, rdx
		mov rcx, 10
		div rcx				;number still in rax

		jmp .lengthLoop
	.lengthLoopExit:

	test rbx, rbx		;if length is 0
	jg .printLoop
	inc rbx				; make length 1 so it draws a 0

	.printLoop:
		test rbx, rbx
		jle .printLoopExit
		
		dec rbx

		;getDigit(rdi, rbx)
		mov r8, rdi		;store rdi in r8

		mov rdi, 10
		mov rsi, rbx
		call exp			;rax now stores 10^length

		mov rdi, r8			;restore rdi
		
		mov rcx, rax 		;divisor comes from exp
		mov rax, rdi 		;dividend
		xor rdx, rdx
		div rcx				;rax stores integer/(10^length)

		mov rcx, 10
		xor rdx, rdx
		div rcx				;rdx stores the digit

		;printDigit
		mov r8, rdi 		;store rdi in r8

		mov rdi, rdx
		call print_digit

		mov rdi, r8			;restore rdi
	
		jmp .printLoop
	.printLoopExit:
	
	ret

parse_input:
	mov rax, 2 					;open file
	mov rdi, filename
	mov rsi, 0					;read only
	syscall
	mov r12, rax				;file descriptor in r12

	mov rax, 0					;read file
	mov rdi, r12				;file descriptor
	lea rsi, [rel fileBuffer]	;character buffer
	mov rdx, 8192
	syscall
	lea r13, [rel fileBuffer]	;address of EOF in buffer
	add r13, rax				;# bytes read in r13

	test rax, rax				;if bytes read negative
	jns .postReadError
	mov rax, 60					;exit
	mov rdi, 1
	syscall
	.postReadError:

	ret

_start:
	call parse_input

	lea rsi, [fileBuffer]
	mov rcx, 1;previous value
	mov r14, 0;running count

	;sort into rvbgyo order then run algorithm
	;r=114
	;v=118
	;b=98
	;g=103
	;y=121
	;o=111

	; or count #r #v #b etc and then subtract 1 from each count and multiply by 6. then work out the boundary moves between groups and solved

	.processLoop:
		cmp r13, rsi
		jle .processLoopEnd

		movzx rax, byte [rsi] ;rax contains byte
		inc rsi

		cmp rax, 'r'
		jnz .o
		inc byte [counts]
		jmp .processLoop

		.o:
		cmp rax, 'o'
		jnz .y
		inc byte [counts+1]
		jmp .processLoop

		.y:
		cmp rax, 'y'
		jnz .g
		inc byte [counts+2]
		jmp .processLoop

		.g:
		cmp rax, 'g'
		jnz .b
		inc byte [counts+3]
		jmp .processLoop

		.b:
		cmp rax, 'b'
		jnz .v
		inc byte [counts+4]
		jmp .processLoop

		.v:
		cmp rax, 'v'
		jnz .processLoopEnd
		inc byte [counts+5]
		jmp .processLoop
	.processLoopEnd:
	
	mov r14, 0;running count
	mov r15, 6;distance from previous

	movzx rax, byte [rel counts];load red count
	cmp rax, 1
	jl .redNotExists
	add r14, r15 ;add distance to start of block
	sub rax, 1
	imul rax, 6
	add r14, rax ;add all jumps in block
	.redNotExists:
	mov r15, 5	;on both branches because we must start with red

	movzx rax, byte [rel counts+5];load violet count
	cmp rax, 1
	jl .violetNotExists
	add r14, r15 ;add distance to start of block
	sub rax, 1
	imul rax, 6
	add r14, rax ;add all jumps in block
	mov r15, 5
	jmp .endViolet
	.violetNotExists:
	dec r15
	.endViolet:

	movzx rax, byte [rel counts+4];load blue count
	cmp rax, 1
	jl .blueNotExists
	add r14, r15 ;add distance to start of block
	sub rax, 1
	imul rax, 6
	add r14, rax ;add all jumps in block
	mov r15, 5
	jmp .endBlue
	.blueNotExists:
	dec r15
	.endBlue:

	movzx rax, byte [rel counts+3];load green count
	cmp rax, 1
	jl .greenNotExists
	add r14, r15 ;add distance to start of block
	sub rax, 1
	imul rax, 6
	add r14, rax ;add all jumps in block
	mov r15, 5
	jmp .endGreen
	.greenNotExists:
	dec r15
	.endGreen:

	movzx rax, byte [rel counts+2];load yellow count
	cmp rax, 1
	jl .yellowNotExists
	add r14, r15 ;add distance to start of block
	sub rax, 1
	imul rax, 6
	add r14, rax ;add all jumps in block
	mov r15, 5
	jmp .endYellow
	.yellowNotExists:
	dec r15
	.endYellow:
		
	movzx rax, byte [rel counts+1];load orange count
	cmp rax, 1
	jl .orangeNotExists
	add r14, r15 ;add distance to start of block
	sub rax, 1
	imul rax, 6
	add r14, rax ;add all jumps in block
	mov r15, 5
	jmp .endOrange
	.orangeNotExists:
	dec r15
	.endOrange:


	mov rdi, r14
	call print_int
	mov rdi, 10
	call print_character

	mov rax, 60
	mov rdi, 0
	syscall

section .bss
	fileBuffer resb 8192
	counts resb 6
section .rodata
	filename: db "./input.txt", 0
