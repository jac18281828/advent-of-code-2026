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
    least_common = counted.most_common()[:-4:-1]
    product = 1
    for k, _ in least_common:
        product *= k
    if filename.endswith("sample.txt"):
        assert product == 193050, f"Expected product to be 193050, but got {product}"
    print(f"Product of the three least common numbers: {product}")
