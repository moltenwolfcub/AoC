section .text
mov rax,2
mov rdi,f
xor rsi,rsi
syscall
mov rdi,rax
xor rax,rax
lea rsi,[b]
mov rdx,8192
syscall
lea r13,[b+rax]
lea rsi,[b]
xor edx,edx
g
movzx rax,byte[rsi]
inc rsi
cmp rax,10
jne h
inc byte[c+rdx]
xor edx,edx
jmp g
h
imul rdx,10
sub rax,'0'
add rdx,rax
cmp rsi,r13
jl g
xor r14d,r14d
i
movzx rax,byte[c+r14]
mov r8,r14
movzx rbx,word[t+2]
cmp rax,rbx
jle l
movzx rbx,word[t+6]
cmp rax,rbx
jle k
movzx rbx,word[t+10]
cmp rax,rbx
jle j
movzx rbx,word[t+8]
movzx rcx,word[t+10]
mov word[t+8],r8w
mov word[t+10],ax
mov r8,rbx
mov rax,rcx
j
movzx rbx,word[t+4]
movzx rcx,word[t+6]
mov word[t+4],r8w
mov word[t+6],ax
mov r8,rbx
mov rax,rcx
k
mov word[t],r8w
mov word[t+2],ax
l
inc r14
cmp r14,1000
jl i
mov rax,1
movzx rbx,word[t+8]
imul rax,rbx
movzx rbx,word[t+4]
imul rax,rbx
movzx rbx,word[t]
imul rax,rbx
mov r8,rax
xor rbx,rbx
mov rcx,10
m
test rax,rax
jz n
inc rbx
xor rdx,rdx
div rcx
jmp m
n
test rbx,rbx
jle o
dec rbx
mov rcx,[e+rbx*8]
mov rax,r8
xor rdx,rdx
div rcx
mov rcx,10
xor rdx,rdx
div rcx
add rdx,'0'
push rdx
mov rax,1
mov rdi,1
mov rsi,rsp
mov rdx,1
syscall
pop rdx
jmp n
o
mov rax,60
xor edi,edi
syscall
section .bss
b resb 8192
c resb 1000
t resw 6
section .data
e dq 1,10,100,1000,10000,100000,1000000,10000000
f db "./input.txt"
