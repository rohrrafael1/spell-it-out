#!/usr/bin/env python3
"""
gen_alu_tests.py
Generates <testname>_exp.csv files for the ALU testbench.
CSV columns (header): A,B,ALU_OP,Shift_Amt,ExpRes,ExpNE,ExpLT,ExpOVF
All numeric values are decimal (the testbench uses %d to parse).
"""
import csv

MASK32 = (1 << 32) - 1
MAX_INT32 = (1 << 31) - 1
MIN_INT32 = -(1 << 31)

def to_u32(x):
    """Return 32-bit unsigned integer representation (0..2^32-1)."""
    return x & MASK32

def signed32(x):
    """Interpret x as signed 32-bit integer (Python int to signed)."""
    x = x & MASK32
    if x & (1 << 31):
        return x - (1 << 32)
    return x

def signed_add_overflow(a, b, res):
    """Detect signed overflow for add: if a and b same sign and res different sign."""
    sa = signed32(a)
    sb = signed32(b)
    sr = signed32(res)
    return int(((sa >= 0 and sb >= 0 and sr < 0) or (sa < 0 and sb < 0 and sr >= 0)))

def signed_sub_overflow(a, b, res):
    """Detect signed overflow for subtract a - b: if a and (-b) cause overflow."""
    sa = signed32(a)
    sb = signed32(b)
    sr = signed32(res)
    # Overflow if signs of a and b differ and sign of result differs from sign of a
    return int(((sa >= 0 and sb < 0 and sr < 0) or (sa < 0 and sb >= 0 and sr >= 0)))

def make_rows_for_op(opcode, vectors, op_name, use_ne_lt=False, is_shift=False):
    rows = []
    for (A, B, shift) in vectors:
        # compute result depending on opcode
        if opcode == 0:  # ADD
            res_raw = to_u32(signed32(A) + signed32(B))
            ovf = signed_add_overflow(A, B, res_raw)
            ne = int(signed32(A) != signed32(B))
            lt = int(signed32(A) < signed32(B))
        elif opcode == 1:  # SUB
            res_raw = to_u32(signed32(A) - signed32(B))
            ovf = signed_sub_overflow(A, B, res_raw)
            ne = int(signed32(A) != signed32(B))
            lt = int(signed32(A) < signed32(B))
        elif opcode == 2:  # AND
            res_raw = to_u32(A & B)
            ovf = 0
            ne = 0
            lt = 0
        elif opcode == 3:  # OR
            res_raw = to_u32(A | B)
            ovf = 0
            ne = 0
            lt = 0
        elif opcode == 4:  # SLL
            sh = shift & 0x1f
            res_raw = to_u32((A << sh))
            ovf = 0
            ne = 0
            lt = 0
        elif opcode == 5:  # SRA (arithmetic right)
            sh = shift & 0x1f
            sa = signed32(A)
            sr = sa >> sh
            res_raw = to_u32(sr)
            ovf = 0
            ne = 0
            lt = 0
        else:
            res_raw = 0
            ovf = 0
            ne = 0
            lt = 0

        # For tests that check NE/LT via subtract, we may set use_ne_lt True (ALU_OP = SUBTRACT)
        if use_ne_lt:
            # A - B semantics used above (we should have set opcode=1 when generating these files)
            pass

        # Fill shift amount field only for shift ops; else 0
        shift_amt = shift if is_shift else 0

        rows.append({
            "A": to_u32(A),
            "B": to_u32(B),
            "ALU_OP": opcode,
            "Shift_Amt": shift_amt,
            "ExpRes": res_raw,
            "ExpNE": ne,
            "ExpLT": lt,
            "ExpOVF": ovf
        })
    return rows

# Test vectors: tuples of (A, B, shift)
# Use decimal constants; B is ignored for shifts sometimes.
basic_vectors = [
    (0, 0, 0),
    (5, 3, 0),
    (3, 5, 0),
    (10, -2 & MASK32, 0),       # -2 represented as unsigned 32-bit decimal
    (MAX_INT32, 1, 0),         # signed overflow candidate
    (MIN_INT32, -1 & MASK32, 0),# another overflow edge (MIN - 1)
    (0xFFFFFFFF, 0x0, 0),      # all ones
    (0x80000000, 0x80000000, 0), # large negative numbers
    (123456789, 987654321, 0)
]

# Shift-specific vectors: (A, B(not used), shift)
shift_vectors = [
    (1, 0, 0),
    (1, 0, 1),
    (1, 0, 31),
    (0x80000000, 0, 1),  # shifting sign bit
    (0x7FFFFFFF, 0, 4),
    (0xFFFFFFFF, 0, 16)
]

# Create rows for each op
ops = [
    ("subtract", 1, basic_vectors, False, False),
    ("and", 2, basic_vectors, False, False),
    ("or", 3, basic_vectors, False, False),
    ("sll", 4, shift_vectors, False, True),
    ("sra", 5, shift_vectors, False, True),
    # isNotEqual and isLessThan should be validated via SUBTRACT op (ALU_OP = 1)
    ("isnotequal", 1, basic_vectors, True, False),
    ("islessthan", 1, basic_vectors, True, False)
]

for (name, opcode, vecs, use_ne_lt, is_shift) in ops:
    rows = make_rows_for_op(opcode, vecs, name, use_ne_lt=use_ne_lt, is_shift=is_shift)
    fname = f"{name}_exp.csv"
    with open(fname, "w", newline='') as f:
        writer = csv.DictWriter(f, fieldnames=["A","B","ALU_OP","Shift_Amt","ExpRes","ExpNE","ExpLT","ExpOVF"])
        writer.writeheader()
        for r in rows:
            # write decimal numbers (Python ints), so CSV will be decimal
            writer.writerow(r)
    print("Wrote", fname)
