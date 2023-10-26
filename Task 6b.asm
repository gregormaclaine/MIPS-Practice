.data

string: .asciiz "abracadabra\n"
counts: .byte 5, 2, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0

space: .word ' '
newline: .word  '\n'

.text

li $s7, 0 # Set HEAD to 0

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
	sb $zero, counts($t0)
	
	addi $t0, $t0, 97
	
	jal DEBUG_print_consumed_counts
	jal create_unit_linked_list_node
	
	j highest_reducer
	
DEBUG_print_consumed_counts:
	li $v0, 11
	move $a0, $t0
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
	
	jr $ra
	
create_unit_linked_list_node:
	# Takes in:
	# $t0: Character
	# $t1: Frequency
	# Uses:
	# $s7: LinkedList HEAD
	
	# Store new TreeNode
	sub $sp, $sp, 12
	sb $t0, 0($sp)
	sw $zero, 4($sp)
	sw $zero, 8($sp)
	
	move $t9, $sp  # Store address of TreeNode in t9
	
	# Store new LinkedListNode
	sub $sp, $sp, 12
	sb $t1, 0($sp)
	sw $t9, 4($sp)
	sw $s7, 8($sp)  # Set previous HEAD to tail of new node
	
	move $s7, $sp  # Set new HEAD to new node
	jr $ra
	
DEBUG_print_linked_list_addresses:
	move $t3, $s7
	_print_iter:
		li $v0, 34  # Print hex
		move $a0, $t3
		syscall
		
		li $v0, 4
		la $a0, space
		syscall
		
		li $v0, 11
		li $a0, '-'
		syscall
		
		li $v0, 11
		li $a0, '>'
		syscall
		
		li $v0, 4
		la $a0, space
		syscall
		
		lw $t3, 8($t3)
		bnez $t3, _print_iter
		
	li $v0, 34
	li $a0, 0
	syscall
	
	li $v0, 4
	la $a0, newline
	syscall
	
	jr $ra

end:
	jal DEBUG_print_linked_list_addresses

	li $v0, 10
	syscall
