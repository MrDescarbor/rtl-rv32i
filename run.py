from pathlib import Path
import os
import subprocess
import sys

os.chdir(Path(__file__).resolve().parent)
suite = Path("work/oss-cad-suite").resolve()
os.environ["PATH"] = str(suite / "bin") + os.pathsep + str(suite / "lib") + os.pathsep + os.environ["PATH"]
os.environ["VERILATOR_ROOT"] = "work/oss-cad-suite/share/verilator"
Path("build").mkdir(exist_ok=True)


def run(*args):
    subprocess.run(args, check=True)


def check(top, *rtl):
    if selected and top not in selected:
        return
    print("Checking", top, flush=True)
    run("verilator_bin", "--quiet", "--lint-only", "--top-module", top, *rtl)
    run("yosys", "-q", "-l", f"build/{top}.log", "-p",
        f"read_verilog -sv {' '.join(rtl)}; synth -noabc -top {top}; check -assert; stat")
    if "--xc7" in sys.argv:
        run("yosys", "-q", "-l", f"build/{top}_xc7.log", "-p",
            f"read_verilog -sv {' '.join(rtl)}; synth_xilinx -family xc7 -top {top}; check -assert; stat")
    cpu = top in ("single", "pipeline")
    bench = "cpu" if cpu else top
    flags = ["-DPIPELINE"] if top == "pipeline" else []
    flags.append(f'-DWAVEFILE="build/{top}.vcd"')
    run("iverilog", *flags, f"-DCORE={top}", r"-Bwork\oss-cad-suite\lib\ivl", "-g2012", "-s", "tb", "-o", f"build/{top}", *rtl,
        str(Path(rtl[-1]).with_name(bench + "_tb.sv")))
    if cpu:
        images = sorted(Path("build/images").glob("*.hex"))
        assert len(images) == 42
        for image in images:
            wave = ["+wave"] if "--wave" in sys.argv and image.stem == "hazards" else []
            run("vvp", f"build/{top}", f"+image={image.as_posix()}", *wave)
    else:
        run("vvp", f"build/{top}", *(["+wave"] if "--wave" in sys.argv else []))


selected = {arg for arg in sys.argv[1:] if not arg.startswith("--")}
if selected - {'single', 'pipeline'}:
    sys.exit("Unknown design")
if "--reuse" not in sys.argv:
    run(sys.executable, "images.py")
check("single", "execute.sv", "lanes.sv", "single.sv")
check("pipeline", "execute.sv", "lanes.sv", "pipeline.sv")
