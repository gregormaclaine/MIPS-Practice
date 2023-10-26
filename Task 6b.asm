.data

string: .asciiz "abracadabra\n"
counts: .byte 5, 2, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0

space: .word ' '
newline: .word  '\n'

.text

highest_reducer:
	li $t0, 26  # Highest count
	li $t1, 0  # Current count
	
	_reducer_loop:
		beq $t1, 26, consume_count
		
		lb $t2, counts($t0)
		lb $t3, counts($t1)
	    
		addi $t1, $t1, 1
		bge $t2, $t3, _reducer_loop
		
		subu $t0, $t1, 1
		j _reducer_loop


consume_count:
	beq $t0, 26, end
	lb $t1, counts($t0)
	
	li $v0, 11
	add $a0, $t0, 97
	syscall
	
	li $v0, 4
	la $a0, space
	syscall
	
	li $v0, 1
	move $a0, $t1
	syscall
	
	li $v0, 4
	la $a0, newline
	syscall
	
	sb $zero, counts($t0)
	j highest_reducer
	
	
end:
	li $v0, 10
	syscall