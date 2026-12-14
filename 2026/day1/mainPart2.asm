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
	

	lea rsi, [rel fileBuffer]			; initialise buffer pointer
	mov rdx, 0							; current number
	.idListLoop:
		cmp rsi, r13
		jge .idListEnd

		movzx rax, byte [rsi]
		inc rsi

		cmp rax, 10						; test for newline
		jne .notNewline
			; mov [rel rdi], dx			; save number to idList (dx is lowest 2 bytes of rdx)
			; add rdi, 2;word=2bytes
			inc byte [rel countsList + rdx]

			mov rdx, 0					; reset current number
			jmp .idListLoop
		
		.notNewline:
		imul rdx, 10
		sub rax, '0'
		add rdx, rax
	jmp .idListLoop
	.idListEnd:

	ret

_start:
	call parse_input

	mov word [rel bestThree+2], 2000
	mov word [rel bestThree+6], 2000
	mov word [rel bestThree+10], 2000

	mov r14, 0
	.countingLoop:
		cmp r14, 1000
		jge .countingLoopEnd

		movzx rax, byte [rel countsList+r14]
		;r14 contains key, rax contains value
		push r14

		test rax, rax
		jz .worseThanThird
		
		movzx rbx, word [rel bestThree+2]	;load 3rd best value
		cmp rax, rbx
		jge .worseThanThird

		movzx rbx, word [rel bestThree+6]	;load 2nd best value
		cmp rax, rbx
		jge .thirdBest
		
		movzx rbx, word [rel bestThree+10]	;load best value
		cmp rax, rbx
		jge .secondBest
		;firstBest:
			movzx rbx, word [rel bestThree+8]	;previous 1st key
			movzx rcx, word [rel bestThree+10]	;previous 1st value
			mov word [rel bestThree+8], r14w
			mov word [rel bestThree+10], ax
			mov r14, rbx
			mov rax, rcx
		
		.secondBest:
			movzx rbx, word [rel bestThree+4]	;previous 2nd key
			movzx rcx, word [rel bestThree+6]	;previous 2nd value
			mov word [rel bestThree+4], r14w
			mov word [rel bestThree+6], ax
			mov r14, rbx
			mov rax, rcx
		.thirdBest:
			mov word [rel bestThree+0], r14w	;store key
			mov word [rel bestThree+2], ax	;store value
		.worseThanThird:

		pop r14
		inc r14
	jmp .countingLoop
	.countingLoopEnd:

	movzx rdi, word [rel bestThree+8]
	call print_int
	mov rdi, ','
	call print_character
	movzx rdi, word [rel bestThree+10]
	call print_int
	mov rdi, 10
	call print_character

	movzx rdi, word [rel bestThree+4]
	call print_int
	mov rdi, ','
	call print_character
	movzx rdi, word [rel bestThree+6]
	call print_int
	mov rdi, 10
	call print_character

	movzx rdi, word [rel bestThree]
	call print_int
	mov rdi, ','
	call print_character
	movzx rdi, word [rel bestThree+2]
	call print_int
	mov rdi, 10
	call print_character



	mov rax, 1
	movzx rbx, word [rel bestThree+8]
	imul rax, rbx
	movzx rbx, word [rel bestThree+4]
	imul rax, rbx
	movzx rbx, word [rel bestThree]
	imul rax, rbx

	mov rdi, rax
	call print_int



	mov rdi, 10					;new line
	call print_character

	mov rax, 60
	mov rdi, 0
	syscall

section .bss
	fileBuffer resb 8192
	countsList resb 1000
	bestThree  resw 6		;key,val pairs

section .rodata
	filename: db "./input.txt", 0
