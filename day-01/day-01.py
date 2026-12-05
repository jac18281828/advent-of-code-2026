from collections import Counter
import sys

def load_input(filename: str) -> list[int]:
    with open(filename, encoding="utf-8") as f:
        list_out = []
        for line in f:
            line = line.rstrip("\n")  # strip the trailing newline
            list_out.append(int(line))
        return list_out

if __name__ == '__main__':
    filename = sys.argv[1] if len(sys.argv) > 1 else 'day-01/input.txt'  
    input = load_input(filename)
    counted = Counter(input)
    most_common = counted.most_common(3)
    product = 1
    for k, _ in most_common:
        product *= k
    if filename.endswith("sample.txt"):
        assert product == 186276, f"Expected product to be 186276, but got {product}"
    print(f"Product of the three most common numbers: {product}")
