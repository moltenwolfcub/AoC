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
	.processLoop:
		cmp r13, rsi
		jle .processLoopEnd

		movzx rax, byte [rsi] ;rax contains byte
		inc rsi

		;obbvb
		;25565
		;13615
		;current-previous
		;if <= 0 add 6

		cmp rax, 'r'
		jnz .o
		mov rbx, 1
		jmp .exitSwitch
		.o:
		cmp rax, 'o'
		jnz .y
		mov rbx, 2
		jmp .exitSwitch
		.y:
		cmp rax, 'y'
		jnz .g
		mov rbx, 3
		jmp .exitSwitch
		.g:
		cmp rax, 'g'
		jnz .b
		mov rbx, 4
		jmp .exitSwitch
		.b:
		cmp rax, 'b'
		jnz .v
		mov rbx, 5
		jmp .exitSwitch
		.v:
		cmp rax, 'v'
		jnz .notLetter
		mov rbx, 6
		jmp .exitSwitch
		.notLetter:
			jmp .processLoopEnd
		.exitSwitch:

		;rbx contains current
		;rcx contains previous
		mov rdx, rbx
		sub rdx, rcx
		jg .postOffset
		add rdx, 6
		.postOffset:

		mov rcx, rbx	;current to previous
		
		add r14, rdx
	jmp .processLoop
	.processLoopEnd:

	mov rdi, r14
	call print_int
	mov rdi, 10
	call print_character

	mov rax, 60
	mov rdi, 0
	syscall

section .bss
	fileBuffer resb 8192
section .rodata
	filename: db "./input.txt", 0
