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
	beq $t0, 26, reduce_linked_list
	lb $t1, counts($t0)
	sb $zero, counts($t0)
	
	addi $t0, $t0, 97
	
	# jal DEBUG_print_consumed_counts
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
	
reduce_linked_list:
	move $t0, $s7   # Address of first node
	lw $t1, 8($s7)  # Address of second node
	
	beqz $t1, show_tree  # If only 1 node, then finish
	lw $s7, 8($t1)  # Move HEAD to third node (if exists, else 0)

	jal create_composite_linked_list_node
	
	# If not second node then just make new node head
	beqz $s7, _set_new_node_to_head
	
	lb $t0, 0($s0)  # Frequency of new node
	lb $t2, 0($s7)  # Frequency of HEAD
	move $t1, $s7  # Node Iterator
	
	# If new node is least frequent: make it HEAD, else go to loop
	blt $t2, $t0, _slot_in_iter
	sw $s7, 8($s0)  # Store HEAD as tail of new node
	move $s7, $s0   # Set HEAD to new node
	j reduce_linked_list
	
	_set_new_node_to_head:
		move $s7, $s0
		j reduce_linked_list
	
	_slot_in_iter:
		lw $t2, 8($t1)  # Get address of next node
		beqz $t2, _append_new_node  # If node has largest freq, set to end
		lb $t3, 0($t2)  # Get frequency of next node
		
		bge $t3, $t0, _insert_new_node
		
		move $t1, $t2   # Make 'next node' the current node
		j _slot_in_iter # and loop
		
	_insert_new_node:
		sw $s0, 8($t1)  # Link prevnode -> newnode
		sw $t2, 8($s0)  # Link newnode -> nextnode
		j reduce_linked_list
	
	_append_new_node:
		sw $s0, 8($t1)  # Link prevnode -> newnode
		j reduce_linked_list
		
	
create_composite_linked_list_node:
	# Takes in:
	# $t0: First LinkedListNode
	# $t1: Second LinkedListNode
	# Returns:
	# $s0: Address of new LinkedListNode (With no next pointer)

	# Create new composite TreeNode
	lw $t2, 4($t0)  # Address of first TreeNode
	lw $t3, 4($t1)  # Address of second TreeNode
	
	sub $sp, $sp, 12
	
	sb $zero, 0($sp)
	sw $t2, 4($sp)
	sw $t3, 8($sp)
	
	move $t8, $sp  # Save address of new TreeNode in t8
	
	# Create new LinkedListNode
	sub $sp, $sp, 12
	
	lb $t2, 0($t0)  # Frequency of first node
	lb $t3, 0($t1)  # Frequency of second node
	add $t9, $t2, $t3  # Sum frequencies into t9
	
	sb $t9, 0($sp)  # Store summed freq in new node
	sw $t8, 4($sp)  # Store new TreeNode in new node
	
	move $s0, $sp  # Return new LinkedListNode
	jr $ra
	
show_tree:
	
end:
	jal DEBUG_print_linked_list_addresses

	li $v0, 10
	syscall
