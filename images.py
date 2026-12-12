from pathlib import Path
from struct import unpack_from
from subprocess import run

isa = Path("work/tests/isa")
zig = "work/compiler/ziglang/zig.exe"
out = Path("build/images")
out.mkdir(parents=True, exist_ok=True)

for src in sorted((isa / "rv32ui").glob("*.S")) + list(Path("rv32i").glob("*.S")):
    if src.stem in ("fence_i", "ma_data"):
        continue
    target = out / (src.stem + ".hex")
    run([zig, "cc", "-target", "riscv32-freestanding-none", "-mcpu=generic_rv32",
         "-nostdlib", "-Wl,-T,rv32i/link.ld", "-Irv32i", "-Iwork/tests/isa/macros/scalar",
         str(src), "-o", "build/test.elf"], check=True)
    elf = Path("build/test.elf").read_bytes()
    assert elf[:5] == b"\x7fELF\x01" and unpack_from("<I", elf, 24)[0] == 0
    offset = unpack_from("<I", elf, 28)[0]
    size, count = unpack_from("<HH", elf, 42)
    words = {}
    for i in range(count):
        kind, pos, addr, _, length = unpack_from("<5I", elf, offset+i*size)
        if kind != 1:
            continue
        assert addr % 4 == 0 and addr + length <= 65536
        data = elf[pos:pos+length]
        for j in range(0, length, 4):
            words[(addr+j)//4] = int.from_bytes(data[j:j+4], "little")
    assert 0 in words
    target.write_text("".join(f"@{a:x} {v:08x}\n" for a,v in sorted(words.items())))
    print(src.stem, flush=True)
