# VAULT SECURITY SYSTEM (MIPS)
# GROUP MEMBERS:
#  AZHAD
#  AJMAL
#  HAFIY
#  SABREENA

.data
codes:      .space 40           # 10 integers * 4 bytes

pIn:        .asciiz "Enter code (1..9999): "
pBad:       .asciiz "Invalid. Try again.\n"

# UPDATED MENU: Features are 4-7, Exit is 8
pMenu: .asciiz "\n--- Vault Menu ---\n1) Highest\n2) Even/Odd\n3) Search\n4) Display Odd Codes\n5) Sort Descending\n6) Reverse List\n7) Find 2nd Highest\n8) Exit\nChoose: "

mHigh:      .asciiz "Highest = "
mEven:      .asciiz "Even = "
mOdd:       .asciiz "Odd = "
pSearch:    .asciiz "Search code: "
mFound:     .asciiz "Found at index = "
mNot:       .asciiz "Not found.\n"

mOddList:   .asciiz "Odd codes:\n"
nl:         .asciiz "\n"

mSorted:    .asciiz "Sorted in descending order:\n"
mReversed:  .asciiz "List has been reversed:\n"
mSecHigh:   .asciiz "Second Highest = "

.text
.globl main

j main                

# Helpers
printS:
    li  $v0, 4
    syscall
    jr  $ra

readI:
    li  $v0, 5
    syscall
    jr  $ra

printI:
    li  $v0, 1
    syscall
    jr  $ra

main:
    la  $s0, codes          # $s0 = base address of array

# INPUT 10 CODES (validate)
    li  $t0, 0              # i = 0

IN_LOOP:
    beq $t0, 10, MENU       # if i == 10 -> menu

ASK:
    la  $a0, pIn
    jal printS
    jal readI
    move $t1, $v0           # input

    blt $t1, 1, BAD
    bgt $t1, 9999, BAD

    # store codes[i] = input
    sll $t2, $t0, 2         # offset = i*4
    add $t2, $s0, $t2       # addr = base + offset
    sw  $t1, 0($t2)

    addi $t0, $t0, 1
    j IN_LOOP

BAD:
    la  $a0, pBad
    jal printS
    j ASK

# MENU LOOP
MENU:
    la  $a0, pMenu
    jal printS
    jal readI
    move $t9, $v0           # choice

    # --- UPDATED JUMP TABLE ---
    li  $t8, 1
    beq $t9, $t8, OPT_HIGH
    li  $t8, 2
    beq $t9, $t8, OPT_EO
    li  $t8, 3
    beq $t9, $t8, OPT_SEARCH
    
    # INDIVIDUAL FEATURES (Now 4, 5, 6, 7)
    li  $t8, 4
    beq $t9, $t8, OPT_ODDONLY   # Sabreena
    li  $t8, 5
    beq $t9, $t8, OPT_SORTDESC  # Hafiy
    li  $t8, 6
    beq $t9, $t8, OPT_REVERSE   # Ajmal
    li  $t8, 7
    beq $t9, $t8, OPT_SECHIGH   # Azhad
    
    # EXIT IS NOW OPTION 8
    li  $t8, 8
    beq $t9, $t8, EXIT

    j MENU                  # invalid -> show menu again

# OPTION 1: HIGHEST
OPT_HIGH:
    lw  $t5, 0($s0)         # max = codes[0]
    li  $t0, 1              # i = 1

H_LOOP:
    beq $t0, 10, H_DONE

    sll $t2, $t0, 2
    add $t2, $s0, $t2
    lw  $t1, 0($t2)

    ble $t1, $t5, H_NEXT
    move $t5, $t1           # max = t1

H_NEXT:
    addi $t0, $t0, 1
    j H_LOOP

H_DONE:
    la  $a0, mHigh
    jal printS
    move $a0, $t5
    jal printI
    la  $a0, nl
    jal printS
    j MENU

# OPTION 2: COUNT EVEN/ODD
OPT_EO:
    li  $t6, 0              # even
    li  $t7, 0              # odd
    li  $t0, 0              # i = 0

EO_LOOP:
    beq $t0, 10, EO_DONE

    sll $t2, $t0, 2
    add $t2, $s0, $t2
    lw  $t1, 0($t2)

    andi $t3, $t1, 1
    beq  $t3, $zero, ADD_E
    addi $t7, $t7, 1        # odd++
    j    EO_NEXT

ADD_E:
    addi $t6, $t6, 1        # even++

EO_NEXT:
    addi $t0, $t0, 1
    j EO_LOOP

EO_DONE:
    la  $a0, mEven
    jal printS
    move $a0, $t6
    jal printI
    la  $a0, nl
    jal printS

    la  $a0, mOdd
    jal printS
    move $a0, $t7
    jal printI
    la  $a0, nl
    jal printS
    j MENU

# OPTION 3: SEARCH
OPT_SEARCH:
    la  $a0, pSearch
    jal printS
    jal readI
    move $t5, $v0           # target

    li  $t0, 0              # i = 0

S_LOOP:
    beq $t0, 10, S_NOT

    sll $t2, $t0, 2
    add $t2, $s0, $t2
    lw  $t1, 0($t2)

    beq $t1, $t5, S_FOUND

    addi $t0, $t0, 1
    j S_LOOP

S_FOUND:
    la  $a0, mFound
    jal printS
    move $a0, $t0
    jal printI
    la  $a0, nl
    jal printS
    j MENU

S_NOT:
    la  $a0, mNot
    jal printS
    j MENU

# ---------------------------------------------------------
# INDIVIDUAL FEATURE (OPTION 4): DISPLAY ONLY ODD CODES
# DEVELOPED BY: SABREENA
# ---------------------------------------------------------

OPT_ODDONLY:
    la  $a0, mOddList       # Load address of title string
    jal printS              # Print "Odd codes:"

    li  $t0, 0              # Initialize loop counter i = 0

ODD_LOOP:
    beq $t0, 10, ODD_DONE   # Loop Limit: Exit if i == 10

    # --- Calculate Address & Load Data ---
    sll $t2, $t0, 2         # Calculate offset (i * 4 bytes)
    add $t2, $s0, $t2       # Add offset to base address ($s0)
    lw  $t1, 0($t2)         # Load codes[i] into register $t1

    # --- Check for Odd/Even ---
    andi $t3, $t1, 1        # Bitwise AND with 1. Result is 1 if Odd, 0 if Even.
    beq  $t3, $zero, ODD_NEXT # If Result ($t3) is 0, branch to next (Skip printing)

    # --- Print Odd Number ---
    move $a0, $t1           # Move the odd number to $a0 for printing
    jal  printI             # System call to print integer
    la   $a0, nl            # Print newline for formatting
    jal  printS

ODD_NEXT:
    addi $t0, $t0, 1        # Increment counter i++
    j ODD_LOOP              # Jump back to start of loop

ODD_DONE:
    j MENU                  # Return to main menu

# ---------------------------------------------------------
# INDIVIDUAL FEATURE (OPTION 5): SORT DESCENDING
# DEVELOPED BY: HAFIY
# ---------------------------------------------------------

OPT_SORTDESC:
    li  $t0, 0              # Initialize Outer Loop counter (i = 0)

SORT_I:
    beq $t0, 9, SORT_DONE   # Outer loop runs 9 times (n-1 passes)
    li  $t1, 0              # Initialize Inner Loop counter (j = 0)

SORT_J:
    # --- Calculate Inner Loop Limit (n - 1 - i) ---
    li  $t7, 9              
    sub $t7, $t7, $t0       # $t7 = 8 - i
    beq $t1, $t7, SORT_NEXT_I # If j reaches limit, go to next outer iteration

    # --- Load Adjacent Elements ---
    sll $t2, $t1, 2         # Offset for codes[j]
    add $t2, $s0, $t2       # Address of codes[j]
    lw  $t4, 0($t2)         # $t4 = value of codes[j]

    addi $t3, $t1, 1        # Calculate index j+1
    sll $t3, $t3, 2         # Offset for codes[j+1]
    add $t3, $s0, $t3       # Address of codes[j+1]
    lw  $t5, 0($t3)         # $t5 = value of codes[j+1]

    # --- Compare & Swap (Descending) ---
    slt $t6, $t4, $t5       # Set $t6 = 1 if codes[j] < codes[j+1]
    beq $t6, $zero, SORT_J_NEXT # If codes[j] >= codes[j+1], no swap needed

    # Perform Swap
    sw  $t5, 0($t2)         # Store larger value at index j
    sw  $t4, 0($t3)         # Store smaller value at index j+1

SORT_J_NEXT:
    addi $t1, $t1, 1        # Increment inner counter j++
    j SORT_J

SORT_NEXT_I:
    addi $t0, $t0, 1        # Increment outer counter i++
    j SORT_I

SORT_DONE:
    # --- ADDED: PRINTING THE SORTED LIST ---
    la  $a0, mSorted
    jal printS

    li  $t0, 0              # Reset counter for print loop
SORT_PRINT_LOOP:
    beq $t0, 10, SORT_RET   # Exit print loop if done
    
    sll $t2, $t0, 2
    add $t2, $s0, $t2
    lw  $a0, 0($t2)         # Load value
    jal printI              # Print integer
    
    la  $a0, nl
    jal printS              # Print newline
    
    addi $t0, $t0, 1
    j SORT_PRINT_LOOP

SORT_RET:
    j MENU

# ---------------------------------------------------------
# INDIVIDUAL FEATURE (OPTION 6): REVERSE LIST
# DEVELOPED BY: AJMAL
# ---------------------------------------------------------

OPT_REVERSE:
    li  $t0, 0              # Initialize Head Pointer (Left Index) = 0
    li  $t1, 9              # Initialize Tail Pointer (Right Index) = 9

REV_LOOP:
    bge $t0, $t1, REV_DONE  # Exit Condition: If Head >= Tail, list is reversed

    # --- Load Head Element ---
    sll $t2, $t0, 2         # Calculate offset for Left Index
    add $t2, $s0, $t2       # Address of codes[Left]
    lw  $t4, 0($t2)         # Load value into $t4

    # --- Load Tail Element ---
    sll $t3, $t1, 2         # Calculate offset for Right Index
    add $t3, $s0, $t3       # Address of codes[Right]
    lw  $t5, 0($t3)         # Load value into $t5

    # --- Swap Elements ---
    sw  $t5, 0($t2)         # Store old Tail value at Head address
    sw  $t4, 0($t3)         # Store old Head value at Tail address

    # --- Update Pointers ---
    addi $t0, $t0, 1        # Move Head pointer right (Increment)
    subi $t1, $t1, 1        # Move Tail pointer left (Decrement)
    j REV_LOOP

REV_DONE:
    # --- ADDED: PRINTING THE REVERSED LIST ---
    la  $a0, mReversed
    jal printS

    li  $t0, 0              # Reset counter for print loop
REV_PRINT_LOOP:
    beq $t0, 10, REV_RET
    
    sll $t2, $t0, 2
    add $t2, $s0, $t2
    lw  $a0, 0($t2)
    jal printI
    
    la  $a0, nl
    jal printS
    
    addi $t0, $t0, 1
    j REV_PRINT_LOOP

REV_RET:
    j MENU
 
# ---------------------------------------------------------
# INDIVIDUAL FEATURE (OPTION 7): FIND SECOND HIGHEST
# DEVELOPED BY: AZHAD
# ---------------------------------------------------------

OPT_SECHIGH:
    li  $t4, -1             # $t4 = Current Maximum (Init to -1)
    li  $t5, -1             # $t5 = Second Maximum (Init to -1)
    li  $t0, 0              # Loop counter i = 0

SEC_LOOP:
    beq $t0, 10, SEC_DONE   # Loop Limit: Exit if i == 10

    # --- Load Current Value ---
    sll $t2, $t0, 2         # Offset i * 4
    add $t2, $s0, $t2       # Address of codes[i]
    lw  $t1, 0($t2)         # $t1 = Current Value

    # --- Check against Maximum ---
    ble $t1, $t4, CHECK_SEC # If Current <= Max, jump to check Second Max logic
    
    # Case 1: New Maximum Found
    move $t5, $t4           # The old Max becomes the new Second Max
    move $t4, $t1           # Update Max with the new highest value
    j SEC_NEXT

CHECK_SEC:
    # --- Check against Second Maximum ---
    ble $t1, $t5, SEC_NEXT  # If Current <= Second Max, ignore
    beq $t1, $t4, SEC_NEXT  # If Current == Max, ignore (avoid duplicates)
    
    # Case 2: New Second Maximum Found
    move $t5, $t1           # Update Second Max with Current Value

SEC_NEXT:
    addi $t0, $t0, 1        # Increment i++
    j SEC_LOOP

SEC_DONE:
    # --- ADDED: PRINT THE RESULT ---
    la  $a0, mSecHigh
    jal printS
    
    move $a0, $t5           # Move result ($t5) to argument register
    jal  printI             # Print the number
    
    la  $a0, nl
    jal printS
    j MENU
    
# EXIT PROGRAM (OPTION 8)
EXIT:
    li  $v0, 10
    syscall